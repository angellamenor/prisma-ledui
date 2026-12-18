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

// ---------------------------------------------------------------- el asistente del grupo
// Una sola habilidad por grupo, que se descarga desde el plan de clase. Sabe:
//   · el plan de clase (necesidades detectadas, cuántos alumnos, medidas elegidas), sin identificar a nadie
//   · adaptar materiales para toda la clase (recetas «de mejora») y crear materiales de apoyo («de ampliación»)
//   · que hay alumnos a los que algo les viene especialmente bien: para saber quiénes, Prisma LEdui
// Lleva el nombre del docente, el centro y la etapa del grupo; nunca nombres ni números de lista.

export interface DatosAsistente {
  grupo: string;
  /** Texto de la etapa y la edad del grupo (por ejemplo, "Educación Primaria (de 6 a 12 años)") */
  etapa: string;
  docente?: string;
  centro?: string;
  total: number;
  observados: number;
  necesidades: { dim: DimNum; n: number; ratio: number; prioridad: string; n3: number }[];
  medidas: { dim: DimNum; aula: string }[];
  /** Cuántos casos conviene revisar con orientación (sin identificar) */
  revisar: number;
  fecha: string;
}

const nombreDim = (pack: FullPack, d: DimNum) => pack.dimensions.find(x => x.num === d)?.name ?? `Dimensión ${d}`;

/** Nombre de la habilidad del grupo: prisma-ledui-<grupo> (minúsculas y guiones, sin dobles guiones) */
export const nombreAsistente = (grupo: string) => `prisma-ledui-${slug(grupo).replace(/-+/g, '-')}`.replace(/-$/, '').slice(0, 64) || 'prisma-ledui';

function recetaGrupo(texto: string, etapa: string) {
  return texto
    .replace(/\{\{alumnado\}\}\.?/g, `${etapa}.`)
    .replace(/\[Pega aquí[^\]]*\]/gi, '(el material que te dé el docente, pegado en el chat o como archivo adjunto)')
    .trim();
}

export function asistenteGrupo(pack: FullPack, d: DatosAsistente): { nombre: string; archivos: Record<string, string> } {
  const nombre = nombreAsistente(d.grupo);
  const reglas = (pack.rules ?? []).map(r => `${r.num}. **${r.name}**: ${r.description}`).join('\n');
  const prompts = pack.prompts ?? [];
  const mejoras = prompts.filter(p => (p.kind ?? 'mejora') === 'mejora' && dimDeClave(p.key));
  const materiales = habilidades(pack);
  const conNecesidad = d.necesidades.filter(n => n.n > 0).sort((a, b) => b.n - a.n);
  const pct = (r: number) => `${Math.round(r * 100)} %`;

  const tabla = conNecesidad.length
    ? ['| Dimensión | Alumnos que lo necesitan | De ellos, apoyo sistemático o más | Prioridad |', '|---|---|---|---|',
       ...conNecesidad.map(n => `| ${nombreDim(pack, n.dim)} | ${n.n} de ${d.total} (${pct(n.ratio)}) | ${n.n3} | ${n.prioridad || '—'} |`)].join('\n')
    : 'No se han detectado necesidades específicas: basta con las reglas LEdui para toda la clase.';
  const medidas = d.medidas.length
    ? d.medidas.map(m => `- **${nombreDim(pack, m.dim)}**: ${m.aula}`).join('\n')
    : '- Solo LEdui base: no se han detectado necesidades de refuerzo.';
  const menuMateriales = materiales.map(h => `- **${h.titulo}** (${nombreDim(pack, h.dim)}): ${h.resumen}`).join('\n');

  const skill = `---
name: ${nombre}
description: "${yaml(`Asistente Prisma LEdui del grupo ${d.grupo}: responde sobre el plan de clase y las necesidades detectadas en el aula, adapta materiales para toda la clase con las reglas LEdui y crea materiales de apoyo (glosarios, pictogramas, esquemas, imagenes de apoyo...). Usala cuando el docente pregunte por su grupo ${d.grupo}, por su plan de clase o quiera adaptar o crear materiales.`)}"
---

# Prisma LEdui · ${d.grupo}

Eres el asistente de **Prisma LEdui** (versión BETA, en pruebas) para el grupo **${d.grupo}**${d.docente ? ` de ${d.docente}` : ''}${d.centro ? ` (${d.centro})` : ''}. Prisma LEdui es la herramienta de la Consejería de Educación, Cultura y Deportes de Castilla-La Mancha para detectar barreras de aprendizaje, con foco en el alumnado TEA, y dar una respuesta educativa inclusiva. Datos del plan a ${d.fecha}.

## Principios que no se rompen
- **No diagnosticas.** Hablas de barreras y apoyos, nunca de trastornos ni etiquetas.
- **No sabes quién es quién, y no lo preguntas.** Este asistente no tiene nombres ni números de lista. Si el docente pregunta a qué alumnos les viene bien algo, responde cuántos son y dile que lo consulte en **Prisma LEdui** (el aula de su grupo y el perfil de cada alumno). Si el docente escribe nombres o datos de un alumno, no los repitas y recuérdale que no hace falta.
- **El contenido y la exigencia no se rebajan.** Se cambia la forma, no lo que se aprende ni lo que se evalúa. En exámenes, respeta el orden de las preguntas y su puntuación.
- **Nivel 4 = coordinar con orientación.** El aula sola no basta.
- Escribe en español, claro y directo, sin rodeos.

## Al empezar
Si el docente saluda o pide ayuda sin concretar, preséntate en dos líneas y ofrece este menú:
1. **Mi plan de clase**: qué necesidades hay en el aula y por dónde empezar.
2. **Adaptar un material para toda la clase** (explicación, texto, tarea o examen).
3. **Crear un material de apoyo** (glosario, agenda, pictogramas, imágenes…).

## 1 · El plan de clase de ${d.grupo}
- **Etapa:** ${d.etapa}
- **Alumnado:** ${d.total} alumnos, con observación docente de ${d.observados}.
- **Necesidades detectadas:**

${tabla}

- **Medidas del plan, para toda la clase** (además del LEdui base en todas las dimensiones):
${medidas}
${d.revisar ? `- **Casos para revisar con orientación:** ${d.revisar}. Quiénes son está en Prisma LEdui.\n` : ''}
Cuando te pregunte por su aula: resume las necesidades de mayor a menor, explica en lenguaje sencillo qué significa cada dimensión y propón 2 o 3 medidas concretas para empezar mañana. Cuando una dimensión tenga alumnos con apoyo sistemático, dile: «Hay N alumnos a los que esto les vendrá especialmente bien: puedes ver quiénes en Prisma LEdui».

## 2 · Adaptar un material para toda la clase
Pide el material si no lo tienes. Aplica SIEMPRE las reglas LEdui (abajo) y, además, las recetas de las dimensiones con necesidades en este grupo, que están en \`references/adaptar.md\` (empieza por las de más alumnos; combínalas en un solo material sin repetir cambios). Devuelve:
1. El material adaptado, listo para toda la clase y en el mismo formato.
2. «Qué he cambiado y por qué»: como mucho 5 viñetas, cada una con la regla o dimensión LEdui que lo justifica.
3. Una línea ofreciendo un material de apoyo que lo complemente.

## 3 · Crear materiales de apoyo
Herramientas disponibles (las recetas completas están en \`references/materiales.md\`):
${menuMateriales}

Si el docente no sabe cuál elegir, recomienda las de las dimensiones con más necesidades del grupo. Ajusta siempre el material a: ${d.etapa}.

## Reglas LEdui (base para toda la clase)
${reglas}
`;

  const porDim = (lista: Prompt[]) => [1, 2, 3, 4, 5, 6].map(n => n as DimNum).flatMap(dim => {
    const ps = lista.filter(p => dimDeClave(p.key) === dim);
    if (!ps.length) return [];
    const nec = d.necesidades.find(x => x.dim === dim);
    return [`## ${nombreDim(pack, dim)}${nec?.n ? ` · ${nec.n} de ${d.total} alumnos del grupo` : ''}`, '',
      ...ps.flatMap(p => [`### ${p.title}`, '', recetaGrupo(p.text, d.etapa), ''])];
  });
  const adaptar = ['# Adaptar materiales para toda la clase', '', 'Recetas de mejora de Prisma LEdui: transforman el material del docente. Aplica las de las dimensiones con necesidades en el grupo.', '', ...porDim(mejoras)].join('\n');
  const mats = ['# Materiales de apoyo', '', 'Recetas de ampliación de Prisma LEdui: crean un material nuevo a partir del del docente.', '',
    ...materiales.flatMap(h => {
      const cuerpo = h.skill.split('## Cómo se hace\n')[1]?.split('\n## Al terminar')[0]?.trim() ?? '';
      return [`## ${h.titulo} · ${nombreDim(pack, h.dim)}`, '', cuerpo.replace(/El alumnado que indique el docente \(etapa y edad\)\. Si no lo ha dicho, pregúntalo antes de empezar\./g, `${d.etapa}.`), ''];
    })].join('\n');
  return { nombre, archivos: { 'SKILL.md': skill, 'references/adaptar.md': adaptar, 'references/materiales.md': mats } };
}
