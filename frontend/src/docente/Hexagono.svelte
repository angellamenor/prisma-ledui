<script lang="ts">
  // Hexágono del perfil: nivel medido (discontinuo) y nivel ajustado (relleno). Pensamiento crítico en ámbar.
  let { measured, adjusted, labels }: { measured: number[]; adjusted: number[]; labels: string[] } = $props();
  const C = (i: number, l: number, R = 110) => {
    const a = (-90 + 60 * i) * Math.PI / 180, r = R * l / 4;
    return [180 + r * Math.cos(a), 150 + r * Math.sin(a)] as const;
  };
  const poly = (arr: number[]) => arr.map((l, i) => C(i, Math.max(l, 0.5)).map(v => v.toFixed(1)).join(',')).join(' ');
  const ring = (l: number) => [0, 1, 2, 3, 4, 5].map(i => C(i, l).map(v => v.toFixed(1)).join(',')).join(' ');
  const crit = $derived(C(5, adjusted[5] ?? 1));
  const lbl = $derived(labels.map((t, i) => {
    const p = C(i, 4, 134);
    return { t: `${t} · ${adjusted[i]}`, x: p[0], y: p[1] + 4, a: Math.abs(p[0] - 180) < 5 ? 'middle' : p[0] > 180 ? 'start' : 'end' };
  }));
  const desc = $derived(labels.map((t, i) => `${t} ${adjusted[i]}`).join(', '));
</script>

<svg viewBox="-60 0 480 300" width="100%" role="img" aria-label={`Hexágono del perfil: ${desc}`}>
  <polygon points={ring(4)} fill="#F6F7FC" stroke="#D5D9E8" stroke-width="1.5" />
  {#each [1, 2, 3] as r (r)}<polygon points={ring(r)} fill="none" stroke="#E3E5EC" />{/each}
  <polygon points={poly(measured)} fill="none" stroke="#5A6075" stroke-width="2" stroke-dasharray="5 4" />
  <polygon points={poly(adjusted)} fill="#3D5AD6" fill-opacity="0.24" stroke="#3D5AD6" stroke-width="2.5" stroke-linejoin="round" />
  <circle cx={crit[0]} cy={crit[1]} r="7" fill="#B85F00" />
  {#each lbl as l (l.t)}<text x={l.x} y={l.y} text-anchor={l.a as 'start' | 'middle' | 'end'} font-size="13" fill="#1A1F33" font-family="Roboto, sans-serif">{l.t}</text>{/each}
</svg>
