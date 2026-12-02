// Nombres abreviados del alumnado y nombres de archivo para imprimir.
// La lista de clase guarda «Apellidos, Nombre». Fuera de la tabla del grupo se muestra
// solo el nombre con las iniciales de los apellidos: «Calvo González, Iker» → «Iker C. G.»

const PARTICULAS = new Set(['de', 'del', 'la', 'las', 'los', 'y', 'e']);

function partes(nombre: string): { pila: string; apellidos: string[] } {
  const limpio = nombre.trim().replace(/\s+/g, ' ');
  const coma = limpio.indexOf(',');
  if (coma >= 0) {
    return {
      pila: limpio.slice(coma + 1).trim(),
      apellidos: limpio.slice(0, coma).trim().split(' ').filter(Boolean),
    };
  }
  // Sin coma no sabemos qué es nombre y qué apellidos: primera palabra = nombre
  const [pila = '', ...resto] = limpio.split(' ');
  return { pila, apellidos: resto };
}

/** Letras de las iniciales de los apellidos, sin partículas: «de la Fuente Ruiz» → ['F', 'R'] */
export function inicialesApellidos(nombre: string): string[] {
  const { apellidos } = partes(nombre);
  return apellidos
    .filter(a => !PARTICULAS.has(a.toLowerCase()))
    .map(a => a.charAt(0).toLocaleUpperCase('es'));
}

/** «Calvo González, Iker» → «Iker C. G.» */
export function nombreCorto(nombre: string): string {
  const { pila } = partes(nombre);
  const ini = inicialesApellidos(nombre);
  return [pila, ini.map(i => `${i}.`).join(' ')].filter(Boolean).join(' ') || nombre.trim();
}

/** Letras para el avatar: inicial del nombre + del primer apellido («IC») */
export function iniciales(nombre: string): string {
  const { pila } = partes(nombre);
  return (pila.charAt(0) + (inicialesApellidos(nombre)[0] ?? '')).toLocaleUpperCase('es');
}

/** Trozo seguro para un nombre de archivo: sin tildes ni símbolos, espacios como guiones. */
export function trozoArchivo(texto: string): string {
  return texto
    .normalize('NFD').replace(/[̀-ͯ]/g, '')
    .replace(/[º°ª]/g, '')
    .replace(/[^A-Za-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

/** Nombre de archivo al imprimir: partes no vacías unidas por «_». */
export function nombreArchivo(...trozos: (string | undefined | null)[]): string {
  return trozos.map(t => trozoArchivo(t ?? '')).filter(Boolean).join('_');
}

/** «Calvo González, Iker» → «Iker_CG» */
export function alumnoArchivo(nombre: string): string {
  const { pila } = partes(nombre);
  return nombreArchivo(pila) + (inicialesApellidos(nombre).length ? '_' + inicialesApellidos(nombre).join('') : '');
}

/** Fecha corta española: 02/12/2026 */
export const fechaCorta = (iso: string | Date) => new Date(iso).toLocaleDateString('es-ES', { day: '2-digit', month: '2-digit', year: 'numeric' });
/** Hora: 09:05 */
export const hora = (iso: string | Date) => new Date(iso).toLocaleTimeString('es-ES', { hour: '2-digit', minute: '2-digit' });
/** Fecha para archivos: 2026-12-02 (hora local) */
export function fechaArchivo(iso: string | Date): string {
  const d = new Date(iso);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}
