// Las indicaciones «Con IA» llevan {{alumnado}}: al mostrarlas y copiarlas se cambia por la etapa
// del grupo y su edad, para que la IA ajuste el vocabulario, los ejemplos y la extensión.
import type { StageCode } from '../engine/types';

const ALUMNADO: Record<StageCode, string> = {
  infantil: 'Alumnado de Educación Infantil (de 3 a 6 años)',
  primaria: 'Alumnado de Educación Primaria (de 6 a 12 años)',
  secundaria: 'Alumnado de Educación Secundaria Obligatoria (de 12 a 16 años)',
  bachillerato: 'Alumnado de Bachillerato (de 16 a 18 años)',
  fp: 'Alumnado de Formación Profesional (de 15 años en adelante, también personas adultas)',
  otros: 'Alumnado joven y adulto de otras enseñanzas (EOI, educación de personas adultas…)',
};

export function textoAlumnado(stage: StageCode | null | undefined): string {
  return (stage && ALUMNADO[stage]) || 'Alumnado de [indica la etapa y la edad]';
}

export function personalizar(texto: string, stage: StageCode | null | undefined): string {
  return texto.replaceAll('{{alumnado}}', textoAlumnado(stage));
}
