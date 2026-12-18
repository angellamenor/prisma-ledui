"""Relé del test: reenvía en directo las respuestas del alumnado al tutor.

NO guarda nada en disco ni en la base de datos. Las salas viven en memoria mientras
el tutor tiene la sesión abierta.

Mensajes (JSON):
  tutor → servidor   {"type":"hello","pubkey":<JWK>,"version":"0.1","stage":"primaria"}
  servidor → alumno  {"type":"room","pubkey":<JWK>,"version":"0.1","stage":"primaria"}
                     (al conectar, o en cuanto el tutor abre la sesión)
  alumno → servidor  {"type":"progress","num":4,"done":11,"total":18}   (sin nombres)
  alumno → servidor  {"type":"result","id":"<uuid>","payload":"<cifrado>"}
  servidor → tutor   los dos anteriores, tal cual
  tutor → servidor   {"type":"ack","id":"<uuid>"}
  servidor → alumno  {"type":"ack","id":"<uuid>"}
  servidor → alumno  {"type":"teacher_offline"}  si no hay tutor
  alumno → servidor  {"type":"quien","id":"<uuid>","num":4,"pubkey":<JWK del alumno>}
  servidor → tutor   lo mismo, tal cual
  tutor → servidor   {"type":"soy","id":"<uuid>","payload":"<cifrado>"}
  servidor → alumno  lo mismo (solo a quien preguntó)
     Para que el alumno confirme «¿Eres Ana P. U.?». El nombre corto va cifrado con la clave
     del alumno: el servidor no lo ve ni lo guarda.
El servidor nunca interpreta «payload»: va cifrado con la clave pública del tutor.
"""
import re

from fastapi import APIRouter, WebSocket, WebSocketDisconnect

router = APIRouter()

ROOM_RE = re.compile(r"^[A-Z0-9]{8}$")
MAX_PAYLOAD = 64_000
MAX_JWK = 2_000


class Room:
    def __init__(self) -> None:
        self.teacher: WebSocket | None = None
        self.meta: dict | None = None          # clave pública, versión y etapa (no son datos personales)
        self.students: set[WebSocket] = set()


rooms: dict[str, Room] = {}
pending: dict[str, WebSocket] = {}  # id de mensaje → alumno que espera confirmación


def _room(code: str) -> Room:
    return rooms.setdefault(code, Room())


def _cleanup(code: str) -> None:
    r = rooms.get(code)
    if r and not r.teacher and not r.students:
        del rooms[code]


async def _safe_send(ws: WebSocket, msg: dict) -> None:
    try:
        await ws.send_json(msg)
    except Exception:
        pass


@router.websocket("/ws/{room}/{role}")
async def relay(ws: WebSocket, room: str, role: str):
    if not ROOM_RE.match(room) or role not in ("teacher", "student"):
        await ws.close(code=4400)
        return
    await ws.accept()
    r = _room(room)

    if role == "teacher":
        if r.teacher:
            await r.teacher.close(code=4409)  # la sesión se ha abierto en otro equipo
        r.teacher = ws
        try:
            while True:
                msg = await ws.receive_json()
                t = msg.get("type")
                if t == "hello":
                    pub = msg.get("pubkey")
                    if not isinstance(pub, dict) or len(str(pub)) > MAX_JWK:
                        await ws.send_json({"type": "error", "reason": "invalid"})
                        continue
                    r.meta = {"pubkey": pub, "version": str(msg.get("version", ""))[:10],
                              "stage": str(msg.get("stage", ""))[:12]}
                    for s in list(r.students):
                        await _safe_send(s, {"type": "room", **r.meta})
                elif t == "ack":
                    student = pending.pop(str(msg.get("id")), None)
                    if student:
                        await _safe_send(student, {"type": "ack", "id": msg["id"]})
                elif t == "soy":
                    student = pending.pop(str(msg.get("id")), None)
                    payload = str(msg.get("payload", ""))
                    if student and len(payload) <= 4_000:
                        await _safe_send(student, {"type": "soy", "id": msg["id"], "payload": payload})
        except WebSocketDisconnect:
            pass
        finally:
            if r.teacher is ws:
                r.teacher = None
                r.meta = None
            _cleanup(room)
        return

    # alumno
    r.students.add(ws)
    my_ids: set[str] = set()
    try:
        if r.teacher and r.meta:
            await ws.send_json({"type": "room", **r.meta})
        else:
            await ws.send_json({"type": "teacher_offline"})
        while True:
            msg = await ws.receive_json()
            t = msg.get("type")
            teacher = r.teacher
            if t == "progress":
                if teacher:
                    try:
                        num, done, total = int(msg["num"]), int(msg["done"]), int(msg["total"])
                    except (KeyError, TypeError, ValueError):
                        continue
                    await _safe_send(teacher, {"type": "progress", "num": num, "done": done, "total": total})
                continue
            if t == "quien":
                pub = msg.get("pubkey")
                try:
                    num = int(msg["num"])
                except (KeyError, TypeError, ValueError):
                    continue
                if not teacher or not isinstance(pub, dict) or len(str(pub)) > MAX_JWK:
                    await _safe_send(ws, {"type": "teacher_offline", "id": msg.get("id")})
                    continue
                mid = str(msg.get("id", ""))[:64]
                pending[mid] = ws
                my_ids.add(mid)
                await _safe_send(teacher, {"type": "quien", "id": mid, "num": num, "pubkey": pub})
                continue
            if t != "result" or len(str(msg.get("payload", ""))) > MAX_PAYLOAD:
                await ws.send_json({"type": "error", "reason": "invalid"})
                continue
            if not teacher:
                await ws.send_json({"type": "teacher_offline", "id": msg.get("id")})
                continue
            mid = str(msg["id"])
            pending[mid] = ws
            my_ids.add(mid)
            await _safe_send(teacher, {"type": "result", "id": mid, "payload": msg["payload"]})
    except WebSocketDisconnect:
        pass
    finally:
        r.students.discard(ws)
        for mid in my_ids:
            if pending.get(mid) is ws:
                del pending[mid]
        _cleanup(room)
