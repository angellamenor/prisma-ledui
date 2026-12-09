<script lang="ts" module>
  export interface Sector {
    label: string;
    kind: 'support' | 'enhancer';
    /** Alumno: nivel 1–4 */
    level?: number;
    /** Grupo: proporción de la clase con nivel ≥ 2 (0–1) */
    ratio?: number;
    provisional?: boolean;
  }
</script>

<script lang="ts">
  // Hexágono por sectores. Cada dimensión es un sector: cuanto más relleno e intenso, más apoyo.
  // El sector vacío = nada específico que atender. Desde el contenido 0.7 las seis dimensiones son de apoyo;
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
  const OPACIDAD = [0, 0, 0.4, 0.75, 1];
  const REACH = ['', '', '#F6C98B', '#E08600', '#E08600'];
  const levelText = ['', 'Sin apoyo específico', 'Apoyo puntual', 'Apoyo sistemático', 'Con orientación'];
  const reachText = ['', 'Sin reto adicional', 'Reto: más profundidad', 'Reto: profundidad y autonomía', ''];

  const view = $derived(sectors.map((s, i) => {
    let f = 0, fill = 'none', op = 1, status = '';
    const color = colorDim(i + 1);
    if (mode === 'alumno') {
      const l = s.level ?? 1;
      f = l <= 1 ? 0 : l / 4;
      fill = s.kind === 'enhancer' ? REACH[l]! : color;
      op = s.kind === 'enhancer' ? 1 : OPACIDAD[l]!;
      status = (s.kind === 'enhancer' ? reachText[l] : levelText[l]) + (s.provisional ? ' · provisional' : '');
    } else {
      const r = s.ratio ?? 0;
      f = r === 0 ? 0 : Math.max(r, 0.06);
      fill = s.kind === 'enhancer' ? '#E08600' : color;
      op = s.kind === 'enhancer' ? 1 : r >= 0.4 ? 1 : r >= 0.2 ? 0.65 : 0.35;
      status = s.kind === 'enhancer' ? `Reto: ${Math.round(r * 100)} %` : `${Math.round(r * 100)} % de la clase`;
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
  {#each [0.25, 0.5, 0.75] as f (f)}
    <polygon points={[0, 1, 2, 3, 4, 5].map(i => pt(vtx(i, f))).join(' ')} fill="none" stroke="#E7E9F1" stroke-dasharray="3 4" />
  {/each}
  {#each view as v, i (v.s.label)}
    {#if v.f > 0}
      <polygon points={tri(i, v.f)} fill={v.fill} fill-opacity={v.op} stroke={v.s.provisional ? '#B85F00' : '#FFFFFF'} stroke-width={v.s.provisional ? 2.5 : 1.5}
        stroke-dasharray={v.s.provisional ? '6 4' : 'none'} stroke-linejoin="round" />
    {/if}
  {/each}
  <polygon points={[0, 1, 2, 3, 4, 5].map(i => pt(vtx(i))).join(' ')} fill="none" stroke="#C9CEE0" stroke-width="1.5" />
  {#each view as v (v.s.label)}
    <text x={v.lx} y={v.ly} text-anchor={v.anchor as 'start' | 'middle' | 'end'} font-family="Roboto, sans-serif">
      <tspan font-size="13" font-weight="700" fill={v.enh ? '#8A4700' : v.color}>●</tspan><tspan font-size="13" font-weight="500" fill={v.enh ? '#8A4700' : '#1A1F33'}> {v.s.label}</tspan>
      <tspan x={v.lx} dy="15" font-size="11.5" fill={v.enh ? '#8A4700' : '#5A6075'}>{v.status}</tspan>
    </text>
  {/each}
</svg>

<div class="leyenda" aria-hidden="true">
  {#if mode === 'alumno'}
    <span><i style="background:#F6F7FC;border:1px solid #E0E3EE"></i>Sin apoyo específico</span>
    <span><i style="background:#1C2A50;opacity:.4"></i>Apoyo puntual</span>
    <span><i style="background:#1C2A50;opacity:.75"></i>Apoyo sistemático</span>
    <span><i style="background:#1C2A50"></i>Con orientación</span>
    <span class="nota">Cada dimensión, con su color</span>
    {#if hayReto}<span><i style="background:#E08600"></i>Reto (pensamiento crítico)</span>{/if}
    <span><i style="background:#FFF;border:2px dashed #B85F00"></i>Provisional</span>
  {:else}
    <span><i style="background:#1C2A50"></i>40 % o más: prioridad alta</span>
    <span><i style="background:#1C2A50;opacity:.65"></i>20–39 %: media</span>
    <span><i style="background:#1C2A50;opacity:.35"></i>Menos del 20 %</span>
    <span class="nota">Cada dimensión, con su color</span>
    {#if hayReto}<span><i style="background:#E08600"></i>Reto</span>{/if}
  {/if}
</div>
<p class="muted" style="margin:0;font-size:13px">
  {mode === 'alumno' ? 'Cuanto más relleno e intenso es un sector, más apoyo necesita en esa dimensión. Un sector vacío no requiere nada específico.'
    : 'Cada sector muestra qué parte de la clase necesita apoyo en esa dimensión. Cuanto más relleno, más útil es una medida para toda la clase.'}
</p>

<style>
  .leyenda { display: flex; flex-wrap: wrap; gap: 6px 14px; font-size: 12px; color: var(--gris); }
  .leyenda span { display: flex; align-items: center; gap: 6px; }
  .leyenda .nota { font-style: italic; }
  .leyenda i { width: 14px; height: 14px; border-radius: 3px; display: inline-block; box-sizing: border-box; }
</style>
