"""Pruebas de la API contra un PostgreSQL real (DATABASE_URL), ya migrado."""
import datetime as dt

import pytest
from fastapi.testclient import TestClient

from app.main import app


@pytest.fixture(scope="module")
def client():
    with TestClient(app) as c:
        yield c


def test_health(client):
    assert client.get("/health").json() == {"ok": True}


def test_content_pack(client):
    v = client.get("/content/latest").json()["version"]
    pack = client.get(f"/content/{v}").json()
    assert len(pack["dimensions"]) == 6
    assert len(pack["rules"]) == 10
    assert [s["code"] for s in pack["stages"]] == ["infantil", "primaria", "secundaria", "bachillerato", "fp", "otros"]
    assert {i["key"] for i in pack["test_items"]} >= {"EST-01", "LIN-01"}
    # Umbral del plan para toda la clase (anexo B): configurable, 60 % por defecto
    assert pack["scoring"]["plan_min_ratio"] == 0.6
    # Regla «valorar con orientación»: nivel 3 en 2 dimensiones, en los dos momentos del curso
    assert pack["scoring"]["orient_min_level"] == 3 and pack["scoring"]["orient_min_dims"] == 2


def test_contenido_pruebas_implicacion(client):
    """Desde la 0.7, la sexta dimensión es Implicación: de apoyo y fuera de la regla de orientación."""
    v = client.get("/content/latest?locale=es-pruebas").json()["version"]
    pack = client.get(f"/content/{v}").json()
    d6 = next(d for d in pack["dimensions"] if d["num"] == 6)
    assert (d6["code"], d6["kind"], d6["in_orient_rule"]) == ("implicacion", "support", False)
    assert all(d["in_orient_rule"] for d in pack["dimensions"] if d["num"] != 6)
    assert {i["key"] for i in pack["test_items"] if i["dimension_num"] == 6} == {"IMP-01", "IMP-02", "IMP-03", "IMP-04"}
    assert not [p for p in pack["prompts"] if p["key"].startswith("P-CRI")]
    assert "C-REG-IMP" in {c["key"] for c in pack["coexistence"]}


def test_unknown_version(client):
    assert client.get("/content/9.9").status_code == 404


def test_usage_accumulates(client):
    today = dt.date.today().isoformat()
    row = {"day": today, "center_code": "13000001", "stage": "primaria",
           "version": "0.1", "event": "prompt_copied", "ref": "P-EST-PASOS", "count": 2}
    assert client.post("/usage", json={"counts": [row, row]}).status_code == 204
    assert client.post("/usage", json={"counts": [row | {"ref": "PP-LIN-3"}]}).status_code == 204


@pytest.mark.parametrize("change", [
    {"center_code": "Lucía"},              # nada que no sea un código de centro
    {"ref": "Lucía Fernández Gil"},        # ni texto libre en la referencia
    {"event": "evento_inventado"},
    {"day": "2020-01-01"},
    {"count": 9999},
])
def test_usage_rejects_bad_data(client, change):
    row = {"day": dt.date.today().isoformat(), "center_code": "13000001",
           "version": "0.1", "event": "test_received", "count": 1} | change
    assert client.post("/usage", json={"counts": [row]}).status_code == 422


KEY = {"kty": "EC", "crv": "P-256", "x": "abc", "y": "def"}


def test_relay_forwards_and_acks(client):
    with client.websocket_connect("/ws/PRZ5A7K0/teacher") as teacher:
        teacher.send_json({"type": "hello", "pubkey": KEY, "version": "0.0", "stage": "primaria"})
        with client.websocket_connect("/ws/PRZ5A7K0/student") as student:
            room = student.receive_json()
            assert room == {"type": "room", "pubkey": KEY, "version": "0.0", "stage": "primaria"}
            student.send_json({"type": "progress", "num": 4, "done": 3, "total": 18})
            assert teacher.receive_json() == {"type": "progress", "num": 4, "done": 3, "total": 18}
            student.send_json({"type": "result", "id": "m1", "payload": "cifrado..."})
            assert teacher.receive_json() == {"type": "result", "id": "m1", "payload": "cifrado..."}
            teacher.send_json({"type": "ack", "id": "m1"})
            assert student.receive_json() == {"type": "ack", "id": "m1"}
            # ¿Eres…? El tutor responde cifrado y solo a quien preguntó
            student.send_json({"type": "quien", "id": "q1", "num": 4, "pubkey": KEY})
            assert teacher.receive_json() == {"type": "quien", "id": "q1", "num": 4, "pubkey": KEY}
            teacher.send_json({"type": "soy", "id": "q1", "payload": "nombre-cifrado"})
            assert student.receive_json() == {"type": "soy", "id": "q1", "payload": "nombre-cifrado"}


def test_student_waits_for_teacher(client):
    with client.websocket_connect("/ws/ESPERA00/student") as student:
        assert student.receive_json()["type"] == "teacher_offline"
        with client.websocket_connect("/ws/ESPERA00/teacher") as teacher:
            teacher.send_json({"type": "hello", "pubkey": KEY, "version": "0.0", "stage": "fp"})
            assert student.receive_json()["type"] == "room"


def test_relay_teacher_offline(client):
    with client.websocket_connect("/ws/NADIE000/student") as student:
        assert student.receive_json()["type"] == "teacher_offline"
        student.send_json({"type": "result", "id": "m2", "payload": "x"})
        assert student.receive_json()["type"] == "teacher_offline"


def test_relay_stores_nothing(client):
    """El relé no debe dejar rastro en la base de datos."""
    import asyncio, asyncpg, os
    async def tables():
        c = await asyncpg.connect(os.environ["DATABASE_URL"])
        rows = await c.fetch("SELECT tablename FROM pg_tables WHERE schemaname='public'")
        await c.close()
        return {r["tablename"] for r in rows}
    names = asyncio.run(tables())
    assert not any(n in names for n in ("result", "results", "responses", "students", "alumnos"))


def test_clone_copies_plan_threshold():
    """clone_release copia el umbral del plan; se prueba en una transacción que se deshace."""
    import asyncio
    import os

    import asyncpg

    async def run():
        c = await asyncpg.connect(os.environ["DATABASE_URL"])
        try:
            tr = c.transaction()
            await tr.start()
            src = await c.fetchval("SELECT id FROM release WHERE status='published' AND locale='es'")
            dst = await c.fetchval("SELECT clone_release($1, '9.8')", src)
            await c.execute("UPDATE scoring_config SET plan_min_ratio = 0.5, orient_min_dims = 3 WHERE release_id = $1", dst)
            await c.execute("UPDATE dimension SET in_orient_rule = false WHERE release_id = $1 AND num = 6", dst)
            await c.execute("UPDATE release SET status = 'retired' WHERE id = $1", dst)  # solo cabe un borrador
            dst2 = await c.fetchval("SELECT clone_release($1, '9.7')", dst)
            assert await c.fetchval("SELECT plan_min_ratio FROM scoring_config WHERE release_id = $1", dst2) == 0.5
            assert await c.fetchval("SELECT orient_min_dims FROM scoring_config WHERE release_id = $1", dst2) == 3
            assert await c.fetchval("SELECT in_orient_rule FROM dimension WHERE release_id = $1 AND num = 6", dst2) is False
            await tr.rollback()
        finally:
            await c.close()

    asyncio.run(run())


def test_buzon_guarda_hasta_que_el_docente_recoge(client):
    """El alumno envía aunque el docente no esté conectado; solo el docente (con su token) lo recoge."""
    import secrets
    code = "".join(secrets.choice("ABCDEFGHJKMNPQRSTVWXYZ23456789") for _ in range(8))   # nuevo en cada ejecución
    sala = {"code": code, "pubkey": {"kty": "EC", "crv": "P-256", "x": "a", "y": "b"}, "version": "0.8", "stage": "primaria"}
    r = client.post("/salas", json=sala)
    assert r.status_code == 201
    token = r.json()["token"]
    assert client.post("/salas", json=sala).status_code == 409           # el código no se reutiliza
    meta = client.get(f"/salas/{code}").json()
    assert meta["version"] == "0.8" and meta["stage"] == "primaria"
    rid = "7b0c3f0e-6a1d-4a43-9a43-0e5f4d1f2a11"
    assert client.post(f"/salas/{code}/respuestas", json={"id": rid, "payload": "cifrado-1234567890"}).status_code == 201
    assert client.post(f"/salas/{code}/respuestas", json={"id": rid, "payload": "cifrado-1234567890"}).status_code == 201  # reintento: no duplica
    assert client.get(f"/salas/{code}/respuestas").status_code == 403    # sin token, nada
    assert client.get(f"/salas/{code}/respuestas", headers={"Authorization": "Bearer otro"}).status_code == 403
    h = {"Authorization": f"Bearer {token}"}
    assert client.get(f"/salas/{code}/respuestas", headers=h).json() == [{"id": rid, "payload": "cifrado-1234567890"}]
    assert client.delete(f"/salas/{code}/respuestas/{rid}", headers=h).status_code == 200
    assert client.get(f"/salas/{code}/respuestas", headers=h).json() == []
    assert client.get("/salas/NOEXISTE").status_code == 404
    assert client.post("/salas/NOEXISTE/respuestas", json={"id": rid, "payload": "x" * 20}).status_code == 404
