// Cifrado de extremo a extremo de las respuestas del test.
// El tutor genera un par de claves ECDH P-256; la privada no sale nunca de su equipo
// (no exportable, guardada en IndexedDB). El alumno cifra con una clave efímera
// derivada de la pública del tutor (ECDH → AES-GCM 256). El servidor solo ve texto ilegible.

const ALG = { name: 'ECDH', namedCurve: 'P-256' } as const;

const b64 = (buf: ArrayBuffer | Uint8Array) => {
  const bytes = buf instanceof Uint8Array ? buf : new Uint8Array(buf);
  let s = '';
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s);
};
const unb64 = (s: string) => Uint8Array.from(atob(s), c => c.charCodeAt(0));

export async function teacherKeyPair(): Promise<{ privateKey: CryptoKey; publicJwk: JsonWebKey }> {
  const kp = await crypto.subtle.generateKey(ALG, false, ['deriveKey']);
  const publicJwk = await crypto.subtle.exportKey('jwk', kp.publicKey);
  return { privateKey: kp.privateKey, publicJwk };
}

async function aesKey(privateKey: CryptoKey, publicKey: CryptoKey, usage: KeyUsage) {
  return crypto.subtle.deriveKey({ name: 'ECDH', public: publicKey }, privateKey,
    { name: 'AES-GCM', length: 256 }, false, [usage]);
}

/** Cifra un objeto para el tutor. Devuelve un texto que solo su equipo puede abrir. */
export async function encryptFor(teacherJwk: JsonWebKey, data: unknown): Promise<string> {
  const teacherPub = await crypto.subtle.importKey('jwk', teacherJwk, ALG, false, []);
  const eph = await crypto.subtle.generateKey(ALG, true, ['deriveKey']);
  const key = await aesKey(eph.privateKey, teacherPub, 'encrypt');
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const ct = await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, new TextEncoder().encode(JSON.stringify(data)));
  const epk = await crypto.subtle.exportKey('jwk', eph.publicKey);
  return JSON.stringify({ v: 1, epk: { kty: epk.kty, crv: epk.crv, x: epk.x, y: epk.y }, iv: b64(iv), ct: b64(ct) });
}

/** Descifra en el equipo del tutor. Lanza un error si el contenido no es válido. */
export async function decrypt<T = unknown>(privateKey: CryptoKey, payload: string): Promise<T> {
  const { epk, iv, ct } = JSON.parse(payload);
  const ephPub = await crypto.subtle.importKey('jwk', epk, ALG, false, []);
  const key = await aesKey(privateKey, ephPub, 'decrypt');
  const pt = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: unb64(iv) }, key, unb64(ct));
  return JSON.parse(new TextDecoder().decode(pt)) as T;
}

/** Código de sala de 8 caracteres sin letras confusas (sin 0/O, 1/I/L). */
export function roomCode(): string {
  const abc = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  const r = crypto.getRandomValues(new Uint8Array(8));
  return Array.from(r, x => abc[x % abc.length]).join('');
}
export const showCode = (c: string) => `${c.slice(0, 4)} · ${c.slice(4)}`;
