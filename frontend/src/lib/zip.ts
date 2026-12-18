// ZIP mínimo (sin compresión) para empaquetar las habilidades de Copilot en el navegador.
// Copilot acepta un .zip con SKILL.md en la raíz y sus archivos de apoyo debajo.

const TABLA = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; }
  return t;
})();
export function crc32(b: Uint8Array): number {
  let c = 0xFFFFFFFF;
  for (let i = 0; i < b.length; i++) c = TABLA[(c ^ b[i]!) & 0xFF]! ^ (c >>> 8);
  return (c ^ 0xFFFFFFFF) >>> 0;
}

/** Devuelve los bytes de un .zip con los archivos dados (ruta → texto UTF-8) */
export function zipBytes(archivos: Record<string, string>): Uint8Array {
  const enc = new TextEncoder();
  const partes: Uint8Array[] = []; const central: Uint8Array[] = [];
  let desp = 0;
  const d = new Date();
  const hora = (d.getHours() << 11) | (d.getMinutes() << 5) | (d.getSeconds() >> 1);
  const fecha = ((d.getFullYear() - 1980) << 9) | ((d.getMonth() + 1) << 5) | d.getDate();
  for (const [ruta, texto] of Object.entries(archivos)) {
    const nombre = enc.encode(ruta); const datos = enc.encode(texto); const crc = crc32(datos);
    const loc = new Uint8Array(30 + nombre.length); const v = new DataView(loc.buffer);
    v.setUint32(0, 0x04034b50, true); v.setUint16(4, 20, true); v.setUint16(6, 0x0800, true); // UTF-8
    v.setUint16(8, 0, true); v.setUint16(10, hora, true); v.setUint16(12, fecha, true);
    v.setUint32(14, crc, true); v.setUint32(18, datos.length, true); v.setUint32(22, datos.length, true);
    v.setUint16(26, nombre.length, true); loc.set(nombre, 30);
    const cen = new Uint8Array(46 + nombre.length); const w = new DataView(cen.buffer);
    w.setUint32(0, 0x02014b50, true); w.setUint16(4, 20, true); w.setUint16(6, 20, true); w.setUint16(8, 0x0800, true);
    w.setUint16(12, hora, true); w.setUint16(14, fecha, true); w.setUint32(16, crc, true);
    w.setUint32(20, datos.length, true); w.setUint32(24, datos.length, true); w.setUint16(28, nombre.length, true);
    w.setUint32(42, desp, true); cen.set(nombre, 46);
    partes.push(loc, datos); central.push(cen); desp += loc.length + datos.length;
  }
  const tamCentral = central.reduce((n, c) => n + c.length, 0);
  const fin = new Uint8Array(22); const f = new DataView(fin.buffer);
  f.setUint32(0, 0x06054b50, true); f.setUint16(8, central.length, true); f.setUint16(10, central.length, true);
  f.setUint32(12, tamCentral, true); f.setUint32(16, desp, true);
  const todo = new Uint8Array(desp + tamCentral + 22); let o = 0;
  for (const p of [...partes, ...central, fin]) { todo.set(p, o); o += p.length; }
  return todo;
}

/** Descarga un archivo generado en el navegador */
export function descargar(nombre: string, datos: Uint8Array | string, tipo = 'application/zip') {
  const url = URL.createObjectURL(new Blob([datos as BlobPart], { type: tipo }));
  const a = Object.assign(document.createElement('a'), { href: url, download: nombre });
  document.body.append(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 2000);
}
