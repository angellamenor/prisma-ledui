<script lang="ts" module>
  // Icono hexagonal de un material de apoyo: una palabra grande y el color de su dimensión
  import type { DimNum } from '../engine';

  export interface Icono { t: string; dim: DimNum; s: string }
  /** El icono de cada receta de material de apoyo (y de las imágenes de apoyo) */
  export const ICONOS: Record<string, Icono> = {
    'P-LIN-GLOSARIO': { t: 'Glosario', dim: 1, s: 'Palabras clave explicadas' },
    'P-LIN-RECUERDA': { t: 'Aa', dim: 1, s: 'Frases cortas y claras' },
    'P-EST-AGENDA': { t: 'Agenda', dim: 2, s: 'Qué toca y qué viene' },
    'P-EST-QUE': { t: 'Agenda', dim: 2, s: 'Qué toca y qué viene' },
    'P-EST-EJEMPLO': { t: '1·2·3', dim: 2, s: 'Una tarea por paso' },
    'P-REG-ANTICIPAR': { t: 'Aviso', dim: 3, s: 'Aviso de tiempo y cambios' },
    'P-REG-CALMA': { t: 'Pausa', dim: 3, s: 'Un respiro si lo necesita' },
    'P-MUL-ESQUEMA': { t: 'Picto', dim: 4, s: 'Imagen o esquema' },
    'P-MUL-PICTOS': { t: 'Picto', dim: 4, s: 'Imagen o esquema' },
    'P-MUL-EVALUAR': { t: 'Audio', dim: 4, s: 'Otras formas de responder' },
    imagenes: { t: 'Picto', dim: 4, s: 'Imagen o esquema' },
    'P-SOC-ROLES': { t: 'Rol', dim: 5, s: 'Saber qué me toca' },
    'P-SOC-SITUACION': { t: 'Pareja', dim: 5, s: 'Un compañero de apoyo' },
    'P-IMP-CONEXION': { t: 'Reto', dim: 6, s: 'Conectado con su vida' },
    'P-IMP-PROYECTO': { t: 'Reto', dim: 6, s: 'Conectado con su vida' },
    'P-IMP-DILEMA': { t: 'Elegir', dim: 6, s: 'Elegir cómo responder' },
    'P-IMP-RETO': { t: 'Elegir', dim: 6, s: 'Elegir cómo responder' },
  };
</script>

<script lang="ts">
  import { colorDim } from './colores';
  let { clave, dim, size = 54 }: { clave: string | null; dim: DimNum; size?: number } = $props();
  const ic = $derived(ICONOS[clave ?? 'imagenes'] ?? { t: '★', dim, s: '' });
  const c = $derived(colorDim(ic.dim));
  const fs = $derived(ic.t.length <= 2 ? 22 : ic.t.length <= 5 ? 15 : 11.5);
</script>

<svg viewBox="0 0 60 66" width={size} height={size * 1.1} aria-hidden="true" class="icono-apoyo">
  <polygon points="30,2 57,17.5 57,48.5 30,64 3,48.5 3,17.5" fill={c} />
  <polygon points="30,7 52.5,20 52.5,46 30,59 7.5,46 7.5,20" fill="none" stroke="#FFF" stroke-opacity=".5" stroke-width="1.2" />
  <text x="30" y="33" text-anchor="middle" dominant-baseline="central" fill="#FFF" font-weight="700" font-size={fs} font-family="Roboto, sans-serif">{ic.t}</text>
</svg>

<style>
  .icono-apoyo { flex-shrink: 0; display: block; }
</style>
