<script lang="ts">
  // Logo de Prisma LEdui en vectorial: prisma hexagonal, haz de luz blanca y cinco rayos.
  // animated: la luz entra, el prisma se ilumina y se abre el arcoíris.
  // wide: versión de la bienvenida, con el haz cruzando desde el borde y el arcoíris abriéndose hacia fuera
  let { size = 40, animated = false, wide = false, title = 'Prisma LEdui' }: { size?: number; animated?: boolean; wide?: boolean; title?: string } = $props();

  const C = { x: 92, y: 90, r: 78 };
  const hex = (r: number, cx = C.x, cy = C.y) =>
    [0, 1, 2, 3, 4, 5].map(i => {
      const a = (-90 + 60 * i) * Math.PI / 180;
      return [cx + r * Math.cos(a), cy + r * Math.sin(a)] as [number, number];
    });
  const pts = (p: [number, number][]) => p.map(v => v.map(n => n.toFixed(1)).join(',')).join(' ');
  const outer = hex(C.r);
  const inner = hex(40);
  const back = hex(C.r, C.x - 16, C.y);
  const facetFill = ['#8EC3EA', '#5E9CCF', '#4A88C2', '#6FA9DA', '#A9D3F2', '#7DB6E3'];
  const facets = outer.map((o, i) => {
    const o2 = outer[(i + 1) % 6]!, i1 = inner[i]!, i2 = inner[(i + 1) % 6]!;
    return { p: pts([o, o2, i2, i1]), f: facetFill[i]! };
  });
  const RAYS = ['#F590AE', '#78C986', '#FFAB40', '#35C7D6', '#6199EE'];
  const rays = $derived(RAYS.map((c, i) => {
    const y0 = 76 + i * 7;
    if (!wide) { const y1 = 26 + i * 30; return { c, p: pts([[150, y0], [240, y1], [240, y1 + 20], [150, y0 + 5]]), d: i }; }
    const y1 = -150 + i * 92;
    return { c, p: pts([[150, y0], [620, y1], [620, y1 + 64], [150, y0 + 5]]), d: i };
  }));
  const view = $derived(wide ? '-436 -170 1056 520' : '0 0 240 180');
  const beam = $derived(wide ? '-436,80 92,86 92,96 -436,102' : '0,72 92,86 92,96 0,110');
</script>

<svg viewBox={view} width={wide ? size * 1056 / 520 : size * 4 / 3} height={size} role="img" aria-label={title} class:anim={animated}>
  <g class="rayos">
    {#each rays as r (r.c)}<polygon points={r.p} fill={r.c} style:--d={r.d} />{/each}
  </g>
  <polygon points={pts(back)} fill="#3D79B5" />
  <g class="prisma">
    {#each facets as f (f.p)}<polygon points={f.p} fill={f.f} />{/each}
    <polygon points={pts(inner)} fill="#C8E6FA" />
    <polygon points={pts(outer)} fill="none" stroke="#223B62" stroke-width="7" stroke-linejoin="round" />
    <polygon points={pts(inner)} fill="none" stroke="#223B62" stroke-width="4" stroke-linejoin="round" />
    {#each outer as o, i (i)}<line x1={o[0]} y1={o[1]} x2={inner[i]![0]} y2={inner[i]![1]} stroke="#223B62" stroke-width="4" />{/each}
  </g>
  <polygon class="haz" points={beam} fill="#FFFFFF" style:transform-origin={wide ? "-436px 90px" : "0 90px"} />
</svg>

<style>
  svg { display: block; overflow: visible; }
  .anim .haz { animation: haz .7s cubic-bezier(.3,.7,.3,1) both; }
  .anim .prisma { animation: brillo .9s ease-out .55s both; }
  .anim .rayos polygon { transform-origin: 150px 90px; animation: rayo .7s cubic-bezier(.2,.8,.3,1) calc(.95s + var(--d) * 90ms) both; }
  @keyframes haz { from { transform: scaleX(0); opacity: .6 } to { transform: scaleX(1); opacity: 1 } }
  @keyframes brillo { 0% { filter: brightness(1) } 40% { filter: brightness(1.45) drop-shadow(0 0 10px #FFFFFF) } 100% { filter: brightness(1) } }
  @keyframes rayo { from { transform: scaleX(0); opacity: 0 } to { transform: scaleX(1); opacity: 1 } }
  @media (prefers-reduced-motion: reduce) { .anim * { animation: none !important; } }
</style>
