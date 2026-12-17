"""Buzón del test del alumnado (HTTP).

El test ya no depende de que el docente esté conectado en ese momento ni de la red:
  docente  POST   /salas                         {code, pubkey, version, stage}  → {token}
  alumno   GET    /salas/{code}                  → {pubkey, version, stage}
  alumno   POST   /salas/{code}/respuestas       {id, payload}   (payload cifrado con la clave del docente)
  docente  GET    /salas/{code}/respuestas       Authorization: Bearer <token>  → [{id, payload}]
  docente  DELETE /salas/{code}/respuestas/{id}  Authorization: Bearer <token>  (confirma y se borra)

El servidor no puede abrir el payload. Dentro solo van el número de lista y, por posición,
la respuesta a cada pregunta. Nada de nombres. Todo caduca a los 30 días.
"""
import hashlib
import json
import re
import secrets
import uuid

from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel, Field

from . import db

router = APIRouter()
CODE_RE = re.compile(r"^[A-Z0-9]{8}$")
MAX_POR_SALA = 300


def _hash(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def _code(code: str) -> str:
    if not CODE_RE.match(code):
        raise HTTPException(404, "Sala no encontrada")
    return code


class SalaNueva(BaseModel):
    code: str = Field(pattern=r"^[A-Z0-9]{8}$")
    pubkey: dict
    version: str = Field(max_length=10)
    stage: str = Field(pattern=r"^(infantil|primaria|secundaria|bachillerato|fp|otros)$")


class Respuesta(BaseModel):
    id: uuid.UUID
    payload: str = Field(min_length=10, max_length=64000)


async def _autoriza(c, code: str, authorization: str | None) -> None:
    token = (authorization or "").removeprefix("Bearer ").strip()
    ok = await c.fetchval("SELECT 1 FROM sala WHERE code=$1 AND token_hash=$2 AND expires_at > now()", code, _hash(token))
    if not ok:
        raise HTTPException(403, "No autorizado")


@router.post("/salas", status_code=201)
async def crear_sala(s: SalaNueva):
    if len(json.dumps(s.pubkey)) > 2000:
        raise HTTPException(422, "Clave no válida")
    token = secrets.token_urlsafe(32)
    async with db.pool.acquire() as c:
        await c.execute("DELETE FROM sala WHERE expires_at < now()")
        done = await c.execute(
            """INSERT INTO sala (code, pubkey, version, stage, token_hash) VALUES ($1, $2::jsonb, $3, $4, $5)
               ON CONFLICT (code) DO NOTHING""",
            s.code, json.dumps(s.pubkey), s.version, s.stage, _hash(token))
    if done.endswith(" 0"):
        raise HTTPException(409, "Ese código ya existe")
    return {"token": token}


@router.get("/salas/{code}")
async def ver_sala(code: str):
    async with db.pool.acquire() as c:
        r = await c.fetchrow("SELECT pubkey, version, stage FROM sala WHERE code=$1 AND expires_at > now()", _code(code))
    if not r:
        raise HTTPException(404, "Sala no encontrada")
    return {"pubkey": json.loads(r["pubkey"]), "version": r["version"], "stage": r["stage"]}


@router.post("/salas/{code}/respuestas", status_code=201)
async def enviar(code: str, r: Respuesta):
    async with db.pool.acquire() as c:
        if not await c.fetchval("SELECT 1 FROM sala WHERE code=$1 AND expires_at > now()", _code(code)):
            raise HTTPException(404, "Sala no encontrada")
        n = await c.fetchval("SELECT count(*) FROM sala_respuesta WHERE sala=$1", code)
        if n >= MAX_POR_SALA:
            raise HTTPException(429, "Buzón lleno")
        await c.execute("INSERT INTO sala_respuesta (id, sala, payload) VALUES ($1, $2, $3) ON CONFLICT (id) DO NOTHING",
                        r.id, code, r.payload)
    return {"ok": True}


@router.get("/salas/{code}/respuestas")
async def recoger(code: str, authorization: str | None = Header(default=None)):
    async with db.pool.acquire() as c:
        await _autoriza(c, _code(code), authorization)
        rows = await c.fetch("SELECT id, payload FROM sala_respuesta WHERE sala=$1 ORDER BY created_at", code)
    return [{"id": str(r["id"]), "payload": r["payload"]} for r in rows]


@router.delete("/salas/{code}/respuestas/{rid}")
async def confirmar(code: str, rid: uuid.UUID, authorization: str | None = Header(default=None)):
    async with db.pool.acquire() as c:
        await _autoriza(c, _code(code), authorization)
        await c.execute("DELETE FROM sala_respuesta WHERE sala=$1 AND id=$2", code, rid)
    return {"ok": True}
