// Lector de listas de clase pegadas (D15).
// Acepta el Excel del listado oficial (filas completas con cabecera), la columna de nombres sola
// o listas a mano. Solo se queda con "Apellidos, Nombre": el resto se descarta sin guardarse.

export interface ParsedName { nombre: string; aviso: '' | 'sin_coma' | 'repetido' }
export interface ParseResult { names: ParsedName[]; discardedColumns: number }

const MINOR = ['de', 'del', 'la', 'las', 'los', 'y', 'e', 'i'];

export function titleCase(t: string): string {
  return t.toLowerCase().split(/\s+/).filter(Boolean)
    .map((w, i) => (i > 0 && MINOR.includes(w)) ? w
      : w.split('-').map(x => x.charAt(0).toUpperCase() + x.slice(1)).join('-'))
    .join(' ');
}

const isName = (c: string) => /^[^\d,]+,\s*[^\d,]+$/.test(c);
const isNumber = (c: string) => /^\d+([.,]\d+)?[.)º]?$/.test(c);

export function parseClassList(text: string): ParseResult {
  const names: ParsedName[] = [];
  let col = -1;
  let discardedColumns = 0;

  for (const line of text.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const cells = line.split('\t').map(c => c.trim());

    const header = cells.findIndex(c => /apellidos/i.test(c));
    if (header >= 0) { col = header; discardedColumns = cells.length - 1; continue; }

    let txt: string;
    if (cells.length > 1) {
      const i = col >= 0 ? col : cells.findIndex(isName);
      if (i >= 0) {
        txt = cells[i] ?? '';
        discardedColumns = Math.max(discardedColumns, cells.length - 1);
      } else {
        const texts = cells.filter(c => c && !isNumber(c));
        txt = texts.length === 2 ? `${texts[0]}, ${texts[1]}` : texts.join(' ');
      }
    } else {
      txt = cells[0] ?? '';
    }
    txt = txt.replace(/^\d+([.,]\d+)?[.)º]?\s+/, '').trim();
    if (!txt) continue;

    if (txt.includes(',')) {
      const i = txt.indexOf(',');
      names.push({ nombre: `${titleCase(txt.slice(0, i))}, ${titleCase(txt.slice(i + 1))}`, aviso: '' });
    } else {
      names.push({ nombre: titleCase(txt), aviso: 'sin_coma' });
    }
  }

  const seen = new Set<string>();
  for (const n of names) {
    const k = n.nombre.toLocaleLowerCase('es');
    if (seen.has(k)) n.aviso = 'repetido';
    seen.add(k);
  }
  return { names, discardedColumns };
}
