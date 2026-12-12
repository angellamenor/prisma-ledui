// Para que no se copien: cada alumno ve las preguntas y las opciones en otro orden.
// El orden sale del código de la sesión y del número de lista, así que es estable si recarga.
// Las respuestas se guardan por clave de pregunta y "sort" de opción: barajar no cambia nada al corregir.
import type { UITestItem, UIOption } from '../lib/content';

function generador(semilla: string): () => number {
  let h = 1779033703 ^ semilla.length;
  for (let i = 0; i < semilla.length; i++) { h = Math.imul(h ^ semilla.charCodeAt(i), 3432918353); h = (h << 13) | (h >>> 19); }
  let a = h >>> 0;
  return () => { a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}

function barajar<T>(lista: T[], azar: () => number): T[] {
  const r = [...lista];
  for (let i = r.length - 1; i > 0; i--) { const j = Math.floor(azar() * (i + 1)); [r[i], r[j]] = [r[j]!, r[i]!]; }
  return r;
}

const LETRA = /^(.*\S)\s+([A-Z])$/; // "Instrucción A", "Tarea B"…

function barajarOpciones(ops: UIOption[], azar: () => number): UIOption[] {
  // "No lo sé" y las opciones con etiqueta propia ("Con las dos") se quedan al final, en su orden.
  const fijas = ops.filter(o => o.sort === 9 || (o.label && !LETRA.test(o.label)));
  const movibles = barajar(ops.filter(o => !fijas.includes(o)), azar);
  let n = 0;
  const reetiquetadas = movibles.map(o => {
    const m = o.label?.match(LETRA);
    return m ? { ...o, label: `${m[1]} ${String.fromCharCode(65 + n++)}` } : o;
  });
  return [...reetiquetadas, ...fijas];
}

export function barajarTest(items: UITestItem[], semilla: string): UITestItem[] {
  const azar = generador(semilla);
  return barajar(items, azar).map(it => ({ ...it, options: barajarOpciones(it.options, azar) }));
}
