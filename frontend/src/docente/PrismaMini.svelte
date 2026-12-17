<script lang="ts">
  // Prisma en pequeño para la ficha del alumno: cada sector es una dimensión con su color;
  // cuanto más intenso, más apoyo (nivel 1 apenas se ve; 3 y 4 resaltan).
  import { colorDim } from './colores';
  let { niveles, size = 34 }: { niveles: Record<number, number>; size?: number } = $props();
  const OP = [0, 0.07, 0.35, 0.8, 1];
  const v = (i: number) => { const a = (-90 + 60 * i) * Math.PI / 180; return `${(20 + 18 * Math.cos(a)).toFixed(2)},${(20 + 18 * Math.sin(a)).toFixed(2)}`; };
</script>

<svg viewBox="0 0 40 40" width={size} height={size} aria-hidden="true">
  {#each [0, 1, 2, 3, 4, 5] as i (i)}
    <polygon points={`20,20 ${v(i)} ${v(i + 1)}`} fill={colorDim(i + 1)} fill-opacity={OP[niveles[i + 1] ?? 1]} stroke="#FFF" stroke-width="1" />
  {/each}
  <polygon points={[0, 1, 2, 3, 4, 5].map(v).join(' ')} fill="none" stroke="#C9CEEB" stroke-width="1" />
</svg>
