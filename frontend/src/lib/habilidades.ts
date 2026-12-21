// Habilidades de Copilot (formato SKILL.md, estándar Agent Skills) para crear materiales de apoyo.
// Se generan a partir de las recetas «de ampliación» del contenido: cada una crea un material nuevo
// (glosario, agenda, pictogramas…) a partir del material del docente. Son asépticas: no llevan
// ningún dato del docente, del grupo ni del alumnado. Lo que transforma los textos para toda la
// clase (recetas «de mejora») va en el plan de clase, no aquí.
import type { FullPack, Prompt } from './content';
import type { DimNum } from '../engine';
import { zipBytes } from './zip';

export interface Habilidad {
  /** Nombre de la habilidad en Copilot (minúsculas y guiones) y del .zip */
  nombre: string;
  titulo: string;
  resumen: string;
  dim: DimNum;
  /** Clave de la receta de origen; las habilidades propias de la app no tienen */
  clave: string | null;
  skill: string;
}

const PREFIJO: Record<string, DimNum> = { LIN: 1, EST: 2, REG: 3, MUL: 4, SOC: 5, IMP: 6 };

const sinTildes = (t: string) => t.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
const slug = (t: string) => sinTildes(t).toLowerCase().replace(/[«»"']/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50);
// En la cabecera YAML, solo caracteres sencillos: es lo que mejor acepta el validador de Copilot
const yaml = (t: string) => sinTildes(t).replace(/[«»"]/g, "'").replace(/[^\x20-\x7E]/g, '');

export const dimDeClave = (clave: string): DimNum | null => PREFIJO[clave.split('-')[1] ?? ''] ?? null;

function receta(texto: string): string {
  return texto
    .replace(/\{\{alumnado\}\}\.?/g, 'El alumnado que indique el docente (etapa y edad). Si no lo ha dicho, pregúntalo antes de empezar.')
    .replace(/\[Pega aquí[^\]]*\]/gi, '(el material que te dé el docente, pegado en el chat o como archivo adjunto)')
    .trim();
}

function documento(titulo: string, nombre: string, descripcion: string, cuerpo: string, pack: FullPack): string {
  const reglas = (pack.rules ?? []).map(r => `${r.num}. ${r.name}: ${r.description}`).join('\n');
  return `---
name: ${nombre}
description: "${yaml(descripcion)}"
---

# ${titulo} · Prisma LEdui

Ayudas a un docente a crear un material de apoyo con el estándar LEdui de Prisma LEdui (Consejería de Educación, Cultura y Deportes de Castilla-La Mancha). El material sirve a cualquier alumno que lo necesite y es útil para toda la clase.

## Antes de empezar
- Necesitas el material del docente (una explicación, un texto, una tarea o un examen), pegado en el chat o adjunto. Si no lo tienes, pídelo.
- Necesitas la etapa y la edad del alumnado. Si no las ha dicho, pregúntalas en una sola frase. Cuanto menor sea el alumnado, más breve y más visual.

## Principios que no se rompen
- No diagnosticas ni etiquetas: hablas de apoyos, nunca de trastornos.
- Nunca pidas ni escribas nombres, números de lista ni datos de ningún alumno. Si el docente los escribe, no los repitas.
- No cambias el contenido ni rebajas la exigencia: el material acompaña, no sustituye.
${reglas ? `- Aplica siempre las reglas LEdui:\n${reglas.split('\n').map(l => `  ${l}`).join('\n')}\n` : ''}
## Cómo se hace
${cuerpo}

## Al terminar
Ofrece en una sola línea un ajuste útil (por ejemplo: más breve, más visual, para otra edad o en otro formato).
`;
}

/** La habilidad propia de imágenes de apoyo (no viene de una receta del contenido) */
function imagenes(pack: FullPack): Habilidad {
  const titulo = 'Imágenes de apoyo';
  const nombre = 'ledui-imagenes-de-apoyo';
  const cuerpo = `A partir del material del docente, crea imágenes de apoyo visual para que el alumnado entienda mejor los conceptos o los pasos. Complementan a los pictogramas cuando hace falta algo más concreto: un objeto real, un lugar, un proceso o una situación.

1. Lee el material y elige entre 3 y 6 ideas clave que se entienden mejor viéndolas. Enuméralas y explica en una frase por qué cada una.
2. Para cada idea, genera una imagen con estas condiciones:
   - Una sola idea por imagen, el elemento principal centrado y grande
   - Fondo blanco o liso, sin elementos de decoración ni distracciones
   - Estilo de ilustración plana, colores suaves y contornos claros
   - Sin texto dentro de la imagen (como mucho, una palabra si es imprescindible)
   - Sin personas reconocibles; si salen personas, diversas y en actitud tranquila
   - Nada que pueda asustar o sobreestimular (sin luces intensas, sin escenas caóticas)
3. Debajo de cada imagen escribe:
   - Un pie de 1 frase corta, en lenguaje claro, para ponerlo junto a la imagen
   - Un texto alternativo de 1 o 2 frases para lectores de pantalla
4. Si alguna idea se explica mejor con un esquema que con una imagen, dilo y propón el esquema.

PARA QUIÉN:
El alumnado que indique el docente (etapa y edad). Si no lo ha dicho, pregúntalo antes de empezar. Ajusta a esa edad el estilo de las imágenes y la longitud de los pies.

MATERIAL:
(el material que te dé el docente, pegado en el chat o como archivo adjunto)`;
  const descripcion = 'Crea imagenes de apoyo visual (una idea por imagen, fondo limpio, pie en lenguaje claro y texto alternativo) a partir del material del docente, con el estandar LEdui. Usala cuando el docente pida imagenes, ilustraciones o apoyo visual para su material.';
  return { nombre, titulo, resumen: 'Ilustraciones claras de los conceptos clave, con pie y texto alternativo.', dim: 4, clave: null, skill: documento(titulo, nombre, descripcion, cuerpo, pack) };
}

const RESUMEN: Record<string, string> = {
  'P-LIN-GLOSARIO': 'Las palabras clave del tema, con su significado y un ejemplo.',
  'P-LIN-RECUERDA': 'Lo más importante del tema en un cuadro breve.',
  'P-EST-AGENDA': 'Los momentos de la sesión, en orden y con su pictograma.',
  'P-EST-EJEMPLO': 'Un ejemplo resuelto paso a paso, antes de que lo hagan solos.',
  'P-EST-QUE': 'Qué vas a aprender y qué se espera de ti, en pocas líneas.',
  'P-REG-ANTICIPAR': 'Un texto breve para anticipar lo que va a pasar o un cambio.',
  'P-REG-CALMA': 'Una tarjeta con qué hacer si me agobio.',
  'P-MUL-ESQUEMA': 'El tema en un esquema visual.',
  'P-MUL-PICTOS': 'Los pasos de una tarea con pictogramas de ARASAAC.',
  'P-MUL-EVALUAR': 'Otras formas de demostrar lo aprendido.',
  'P-SOC-ROLES': 'Tarjetas de roles para organizar el trabajo en equipo.',
  'P-SOC-SITUACION': 'Una situación social explicada paso a paso.',
  'P-IMP-CONEXION': 'Para qué sirve lo que se aprende, en el mundo real.',
  'P-IMP-DILEMA': 'Un dilema breve para debatir en clase.',
  'P-IMP-PROYECTO': 'Un reto para profundizar en el tema.',
  'P-IMP-RETO': 'La misma tarea con tres caminos de distinto reto.',
};

function deReceta(p: Prompt, pack: FullPack): Habilidad | null {
  const dim = dimDeClave(p.key);
  if (!dim) return null;
  const nombre = `ledui-${slug(p.title)}`.slice(0, 64);
  const resumen = RESUMEN[p.key] ?? p.title;
  const descripcion = `Crea el material de apoyo '${p.title}' a partir del material del docente, con el estandar LEdui. ${resumen} Usala cuando el docente pida ${p.title.toLowerCase()}.`;
  return { nombre, titulo: p.title, resumen, dim, clave: p.key, skill: documento(p.title, nombre, descripcion, receta(p.text), pack) };
}

/** Todas las habilidades de materiales de apoyo, ordenadas por dimensión y con las claves primero */
export function habilidades(pack: FullPack): Habilidad[] {
  const deContenido = (pack.prompts ?? [])
    .filter(p => p.kind === 'ampliacion')
    .sort((a, b) => Number(!!b.featured) - Number(!!a.featured))
    .map(p => deReceta(p, pack))
    .filter((h): h is Habilidad => !!h);
  return [...deContenido, imagenes(pack)].sort((a, b) => a.dim - b.dim);
}

/** Habilidades que sirven de refuerzo para unas recetas concretas (las de una ficha individual) */
export function habilidadesPara(pack: FullPack, claves: string[], dim?: DimNum): Habilidad[] {
  return habilidades(pack).filter(h => (h.clave ? claves.includes(h.clave) : h.dim === dim));
}

/** El .zip que se sube a Copilot: SKILL.md en la raíz, sin carpeta por encima */
export const zipHabilidad = (h: Habilidad) => zipBytes({ 'SKILL.md': h.skill });

// ---------------------------------------------------------------- el plan para el agente de Copilot
// El agente "Prisma LEdui" vive en Copilot (uno para todos, compartido en la organización).
// El docente le sube este archivo al empezar y el agente se ajusta a su grupo.
// Lleva el plan de clase sin identificar a nadie: nunca nombres ni números de lista.

export interface DatosPlan {
  grupo: string;
  /** Texto de la etapa y la edad del grupo (por ejemplo, "Educación Primaria (de 6 a 12 años)") */
  etapa: string;
  docente?: string;
  centro?: string;
  total: number;
  observados: number;
  /** Por dimensión: cuántos alumnos hay en cada nivel (1 a 4) */
  niveles: { dim: DimNum; n: [number, number, number, number] }[];
  medidas: { dim: DimNum; nivel: number; aula: string }[];
  /** Cuántos casos conviene revisar con orientación (sin identificar) */
  revisar: number;
  fecha: string;
  /** Nivel final de cada alumno por dimensión, sin identificar y en cualquier orden: se agrupan por perfil */
  perfiles?: Partial<Record<DimNum, number>>[];
}

const NIVEL_ALUMNO = ['', '', 'apoyo puntual', 'apoyo sistemático', 'apoyo sistemático y orientación'];

/** Agrupa a los alumnos con el mismo perfil, de más a menos necesidad, sin identificar a nadie */
export function perfilesAgrupados(pack: FullPack, perfiles: Partial<Record<DimNum, number>>[]): string[] {
  const grupos = new Map<string, { n: number; max: number; suma: number; partes: string[] }>();
  for (const p of perfiles) {
    const dims = (Object.entries(p) as [string, number][]).map(([d, l]) => [Number(d) as DimNum, l] as const).filter(([, l]) => l >= 2).sort((a, b) => b[1] - a[1] || a[0] - b[0]);
    const porNivel = [4, 3, 2].flatMap(l => {
      const ds = dims.filter(([, x]) => x === l).map(([d]) => pack.dimensions.find(x => x.num === d)?.short_name || nombreDim(pack, d));
      if (!ds.length) return [];
      const lista = ds.length > 1 ? `${ds.slice(0, -1).join(', ')} y ${ds.at(-1)}` : ds[0];
      return [`${NIVEL_ALUMNO[l]} en ${lista}`];
    });
    const clave = porNivel.join('; ') || 'base';
    const g = grupos.get(clave) ?? { n: 0, max: dims[0]?.[1] ?? 1, suma: dims.reduce((t, [, l]) => t + l, 0), partes: porNivel };
    g.n++; grupos.set(clave, g);
  }
  return [...grupos.values()].sort((a, b) => b.max - a.max || b.suma - a.suma || b.n - a.n).map(g => {
    const quien = g.n === 1 ? '1 alumno' : `${g.n} alumnos`;
    return g.partes.length ? `- ${quien}: ${g.partes.join('; ')}.` : `- ${quien}: sin necesidad de refuerzo (les basta el LEdui base).`;
  });
}

const nombreDim = (pack: FullPack, d: DimNum) => pack.dimensions.find(x => x.num === d)?.name ?? `Dimensión ${d}`;
const NIVEL_PLAN = ['', 'LEdui base', 'Refuerzo puntual', 'Refuerzo sistemático', 'Refuerzo sistemático + orientación'];

/** Nombre del archivo del plan: Plan-Prisma-LEdui-<grupo>.txt */
export const archivoPlan = (grupo: string) => `Plan-Prisma-LEdui-${slug(grupo).replace(/-+/g, '-') || 'grupo'}.txt`;

export function planCopilot(pack: FullPack, d: DatosPlan): string {
  const filas = d.niveles.map(x => {
    const nivel = x.n[3] ? 4 : x.n[2] ? 3 : x.n[1] ? 2 : 1;
    return `| ${nombreDim(pack, x.dim)} | ${x.n[0]} | ${x.n[1]} | ${x.n[2]} | ${x.n[3]} | ${NIVEL_PLAN[nivel]} |`;
  });
  const medidas = d.medidas.length
    ? d.medidas.map(m => `- ${nombreDim(pack, m.dim)} (${NIVEL_PLAN[m.nivel]}): ${m.aula}`).join('\n')
    : '- Solo LEdui base: no se han detectado necesidades de refuerzo.';
  return `PLAN DE CLASE · PRISMA LEdui (BETA)
Archivo para el agente Prisma LEdui de Copilot. No contiene nombres ni números de lista del alumnado.

Grupo: ${d.grupo}
Etapa: ${d.etapa}
${d.docente ? `Docente: ${d.docente}\n` : ''}${d.centro ? `Centro: ${d.centro}\n` : ''}Alumnado: ${d.total} alumnos, con observación docente de ${d.observados}
Fecha del plan: ${d.fecha}

ALUMNOS POR NIVEL Y DIMENSIÓN
(1 LEdui base · 2 apoyo puntual · 3 apoyo sistemático · 4 con orientación)

| Dimensión | Nivel 1 | Nivel 2 | Nivel 3 | Nivel 4 | Plan |
|---|---|---|---|---|---|
${filas.join('\n')}

MEDIDAS DEL PLAN PARA TODA LA CLASE
(además del LEdui base en todas las dimensiones)
${medidas}
${d.perfiles?.length ? `
PERFILES DEL ALUMNADO (anónimos, agrupados de más a menos necesidad)
${perfilesAgrupados(pack, d.perfiles).join('\n')}
` : ''}${d.revisar ? `\nCasos para revisar con orientación: ${d.revisar}. Quiénes son está en Prisma LEdui.\n` : ''}
Para saber qué alumnos concretos necesitan cada apoyo, consulta Prisma LEdui.
`;
}
