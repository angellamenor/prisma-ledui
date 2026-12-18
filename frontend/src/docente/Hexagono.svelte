<script lang="ts" module>
  export interface Sector {
    label: string;
    kind: 'support' | 'enhancer';
    /** Alumno: nivel 1–4 */
    level?: number;
    /** Grupo: proporción de la clase con nivel ≥ 2 (0–1) y cuántos alumnos son */
    ratio?: number;
    count?: number;
    provisional?: boolean;
  }
</script>

<script lang="ts">
  // Hexágono por sectores. Cada dimensión es un sector: cuanto más relleno e intenso, más apoyo.
  // Todo alumno tiene como mínimo el nivel 1 (LEdui base), así que el hexágono nunca está vacío:
  // el nivel 1 llena la parte interior y cada nivel más hace crecer el sector.
  // En el grupo, el sector crece hasta el nivel más alto que tenga algún alumno. Desde el contenido 0.7 las seis dimensiones son de apoyo;
  // el ámbar ("reto") solo aparece con contenido anterior, que tenía Pensamiento crítico como potenciadora.
  import { colorDim } from './colores';
  let { sectors, mode = 'alumno' }: { sectors: Sector[]; mode?: 'alumno' | 'grupo' } = $props();

  const CX = 220, CY = 165, R = 112;
  const vtx = (i: number, f = 1) => {
    const a = (-90 + 60 * i) * Math.PI / 180;
    return [CX + R * f * Math.cos(a), CY + R * f * Math.sin(a)] as const;
  };
  const pt = (p: readonly [number, number]) => `${p[0].toFixed(1)},${p[1].toFixed(1)}`;
  const tri = (i: number, f: number) => `${CX},${CY} ${pt(vtx(i, f))} ${pt(vtx(i + 1, f))}`;

  // Cada sector lleva el color de su dimensión; la intensidad marca el nivel de apoyo
  const OPACIDAD = [0, 0.3, 0.55, 0.82, 1];
  const ALCANCE = [0, 0.42, 0.62, 0.82, 1];   // nivel 1 → interior; nivel 4 → hasta el borde
  const REACH = ['', '', '#F6C98B', '#E08600', '#E08600'];
  const levelText = ['', 'LEdui base', 'Apoyo puntual', 'Apoyo sistemático', 'Con orientación'];
  const reachText = ['', 'Sin reto adicional', 'Reto: más profundidad', 'Reto: profundidad y autonomía', ''];

  const view = $derived(sectors.map((s, i) => {
    let f = 0, fill = 'none', op = 1, status = '';
    const color = colorDim(i + 1);
    if (mode === 'alumno') {
      const l = s.level ?? 1;
      f = ALCANCE[Math.max(1, Math.min(4, l))]!;
      fill = s.kind === 'enhancer' ? REACH[l]! : color;
      op = s.kind === 'enhancer' ? 1 : OPACIDAD[l]!;
      status = (s.kind === 'enhancer' ? reachText[l] : levelText[l]) + (s.provisional ? ' · provisional' : '');
    } else {
      const l = Math.max(1, Math.min(4, s.level ?? 1));
      const n = s.count ?? 0;
      f = ALCANCE[l]!;
      fill = s.kind === 'enhancer' ? '#E08600' : color;
      op = s.kind === 'enhancer' ? 1 : OPACIDAD[l]!;
      status = n === 0 ? 'LEdui base' : levelText[l]!;
    }
    const a = (-60 + 60 * i) * Math.PI / 180;
    const lx = CX + (R + 24) * Math.cos(a), ly = CY + (R + 24) * Math.sin(a);
    const anchor = Math.abs(lx - CX) < 8 ? 'middle' : lx > CX ? 'start' : 'end';
    const dy = ly < CY - 40 ? -14 : ly > CY + 40 ? 6 : -4;
    return { s, f, fill, op, color, status, lx, ly: ly + dy, anchor, enh: s.kind === 'enhancer' };
  }));
  const hayReto = $derived(sectors.some(s => s.kind === 'enhancer'));
  const desc = $derived(view.map(v => `${v.s.label}: ${v.status}`).join('; '));
</script>

<svg viewBox="-80 0 600 330" width="100%" role="img" aria-label={`Hexágono de ${mode === 'alumno' ? 'necesidades del alumno' : 'necesidades del grupo'}. ${desc}`}>
  {#each [0, 1, 2, 3, 4, 5] as i (i)}
    <polygon points={tri(i, 1)} fill="#FFFFFF" stroke="#E0E3EE" stroke-width="1" />
    <polygon points={tri(i, 1)} fill={view[i]?.enh ? '#FFF8EE' : view[i]?.color} fill-opacity={view[i]?.enh ? 1 : 0.07} />
  {/each}
  {#each [0.42, 0.62, 0.82] as f (f)}
    <polygon points={[0, 1, 2, 3, 4, 5].map(i => pt(vtx(i, f))).join(' ')} fill="none" stroke="#E7E9F1" stroke-dasharray="3 4" />
  {/each}
  {#each view as v, i (v.s.label)}
    {#if v.f > 0}
      <polygon points={tri(i, v.f)} fill={v.fill} fill-opacity={v.op} stroke={v.s.provisional ? '#B85F00' : '#FFFFFF'} stroke-width={v.s.provisional ? 2.5 : 1.5}
        stroke-dasharray={v.s.provisional ? '6 4' : 'none'} stroke-linejoin="round" />
    {/if}
  {/each}
  <polygon points={[0, 1, 2, 3, 4, 5].map(i => pt(vtx(i))).join(' ')} fill="none" stroke="#C9CEE0" stroke-width="1.5" />
  <!-- Los anillos de nivel, numerados sobre el eje vertical: de un vistazo se ve en qué nivel está cada sector -->
  {#each [0.42, 0.62, 0.82] as f (f)}
    <polygon points={[0, 1, 2, 3, 4, 5].map(i => pt(vtx(i, f))).join(' ')} fill="none" stroke="#1C2A50" stroke-opacity=".22" stroke-width="1" />
  {/each}
  {#each [1, 2, 3, 4] as n (n)}
    {@const r = R * (ALCANCE[n - 1]! + ALCANCE[n]!) / 2}
    <g class="anillo">
      <circle cx={CX} cy={CY - r} r="7.5" fill="#FFFFFF" stroke="#1C2A50" stroke-opacity=".35" />
      <text x={CX} y={CY - r} text-anchor="middle" dominant-baseline="central" font-family="Roboto, sans-serif" font-size="9.5" font-weight="700" fill="#1C2A50">{n}</text>
    </g>
  {/each}
  {#each view as v (v.s.label)}
    <text x={v.lx} y={v.ly} text-anchor={v.anchor as 'start' | 'middle' | 'end'} font-family="Roboto, sans-serif">
      <tspan font-size="13" font-weight="700" fill={v.enh ? '#8A4700' : v.color}>●</tspan><tspan font-size="13" font-weight="500" fill={v.enh ? '#8A4700' : '#1A1F33'}> {v.s.label}</tspan>
      <tspan x={v.lx} dy="15" font-size="11.5" fill={v.enh ? '#8A4700' : '#5A6075'}>{v.status}</tspan>
    </text>
  {/each}
</svg>



<p class="niveles-leyenda"><span>1 · Base</span><span>2 · Puntual</span><span>3 · Sistemático</span><span>4 · Orientación</span></p>

<style>
  .niveles-leyenda { margin: 4px 0 0; display: flex; justify-content: center; gap: 14px; flex-wrap: wrap; font-size: 11.5px; color: var(--gris-2, #8A90A8); }
</style>
