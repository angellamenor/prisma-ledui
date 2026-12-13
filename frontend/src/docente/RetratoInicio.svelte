<script lang="ts">
  // Retrato ilustrado de los alumnos de ejemplo de la pantalla inicial (Pedro, Prado, José)
  type Pelo = 'corto' | 'largo' | 'rizado';
  let { piel, pelo, camiseta, tipo, gafas = false, size = 64 }:
    { piel: string; pelo: string; camiseta: string; tipo: Pelo; gafas?: boolean; size?: number } = $props();
  const RIZOS = [[42, 40], [52, 33], [64, 31], [76, 36], [82, 46], [38, 50]];
</script>

<svg viewBox="0 0 120 120" width={size} height={size} aria-hidden="true">
  <clipPath id="circulo-{tipo}-{camiseta}"><circle cx="60" cy="60" r="60" /></clipPath>
  <g clip-path="url(#circulo-{tipo}-{camiseta})">
    <circle cx="60" cy="60" r="60" fill="#B9C4F1" />
    {#if tipo === 'largo'}<path d="M30 58 Q30 24 60 24 Q90 24 90 58 L92 96 L28 96 Z" fill={pelo} />{/if}
    <path d="M22 120 Q22 88 60 88 Q98 88 98 120 Z" fill={camiseta} />
    <rect x="52" y="74" width="16" height="16" fill={piel} />
    <circle cx="60" cy="56" r="22" fill={piel} />
    {#if tipo === 'corto'}<path d="M37 52 Q36 30 60 30 Q84 30 83 52 Q74 40 60 41 Q46 40 37 52 Z" fill={pelo} />{/if}
    {#if tipo === 'rizado'}{#each RIZOS as [cx, cy] (`${cx}-${cy}`)}<circle {cx} {cy} r="9" fill={pelo} />{/each}{/if}
    {#if tipo === 'largo'}<path d="M38 50 Q42 32 60 32 Q78 32 82 50 Q70 42 60 42 Q50 42 38 50 Z" fill={pelo} />{/if}
    <circle cx="52" cy="56" r="2.6" fill="#2A2A2A" /><circle cx="68" cy="56" r="2.6" fill="#2A2A2A" />
    <path d="M53 66 Q60 71 67 66" fill="none" stroke="#2A2A2A" stroke-width="2.4" stroke-linecap="round" />
    {#if gafas}
      <circle cx="52" cy="56" r="7" fill="none" stroke="#2A2A2A" stroke-width="2" />
      <circle cx="68" cy="56" r="7" fill="none" stroke="#2A2A2A" stroke-width="2" />
      <line x1="59" y1="56" x2="61" y2="56" stroke="#2A2A2A" stroke-width="2" />
    {/if}
  </g>
</svg>
