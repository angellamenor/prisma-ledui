<script lang="ts">
  // Avatar del alumno en la prueba en directo, al estilo de los personajes de #Inclusiónerestú:
  // una figura geométrica con cara. Forma y color salen del número de lista (cada alumno, el suyo).
  //   sin empezar → gris y dormido · respondiendo → amarillo, concentrado, con su progreso · terminado → verde, feliz, con un corazón
  //   retrato → con su propio color y sonriente (para ilustrar, sin estado)
  let { num, estado, progreso = 0, retrato = false }: { num: number; estado: 'espera' | 'curso' | 'fin'; progreso?: number; retrato?: boolean } = $props();

  const COLORES = ['#C145A9', '#7FCD43', '#5CCAE4', '#E36C33', '#4683BD'];
  const color = $derived(COLORES[num % 5]!);
  const forma = $derived((num * 3 + 1) % 5);
  const hex = [0, 1, 2, 3, 4, 5].map(i => {
    const a = (-90 + 60 * i) * Math.PI / 180;
    return `${(32 + 25 * Math.cos(a)).toFixed(1)},${(35 + 25 * Math.sin(a)).toFixed(1)}`;
  }).join(' ');
  // Dónde van la cara y el corazón en cada forma (el rectángulo ancho lleva el corazón a un lado, como los "inclus")
  const ANCLAS = [
    { fx: 32, fy: 21, hx: 32, hy: 42 },  // rectángulo alto
    { fx: 19, fy: 33, hx: 44, hy: 39 },  // rectángulo ancho
    { fx: 32, fy: 29, hx: 32, hy: 48 },  // triángulo
    { fx: 32, fy: 22, hx: 32, hy: 46 },  // hexágono
    { fx: 32, fy: 23, hx: 32, hy: 45 },  // cuadrado
  ];
  const k = $derived(ANCLAS[forma]!);
  const ESTADO = { espera: '#DADDE8', curso: '#F7CF47', fin: '#6CC46F' };
  const relleno = $derived(retrato ? color : ESTADO[estado]);
</script>

<svg viewBox="-4 -6 72 74" aria-hidden="true" class:espera={estado === 'espera'} class:fin={estado === 'fin'}>
  <g class="cuerpo" stroke-linejoin="round">
    {#if forma === 0}<rect x="19" y="6" width="26" height="52" rx="6" fill={relleno} />
    {:else if forma === 1}<rect x="7" y="18" width="50" height="36" rx="7" fill={relleno} />
    {:else if forma === 2}<path d="M32 5 C35 5 37 7 38.5 10 L57 50 C59 55 56 58 51 58 H13 C8 58 5 55 7 50 L25.5 10 C27 7 29 5 32 5 Z" fill={relleno} />
    {:else if forma === 3}<polygon points={hex} fill={relleno} />
    {:else}<rect x="11" y="12" width="42" height="44" rx="7" fill={relleno} />{/if}
  </g>

  <g class="cara" fill="none" stroke="#1C2A50" stroke-width="2.2" stroke-linecap="round" transform={`translate(${k.fx} ${k.fy})`}>
    {#if estado === 'espera'}
      <path d="M-8 -1 q3 2.5 6 0 M2 -1 q3 2.5 6 0" />
      <path d="M-3 6 h6" />
    {:else}
      <circle cx="-4.5" cy="-1" r="1.9" fill="#1C2A50" stroke="none" />
      <circle cx="4.5" cy="-1" r="1.9" fill="#1C2A50" stroke="none" />
      {#if estado === 'curso' && !retrato}
        <path d="M-3.5 6 q3.5 2 7 0" />
      {:else}
        <path d="M-6.5 4 q6.5 6.5 13 0" />
      {/if}
    {/if}
  </g>
  {#if estado === 'espera'}
    <text x="50" y="8" class="z" fill="#8A90A8">z</text>
    <text x="57" y="1" class="z z2" fill="#8A90A8">z</text>
  {/if}

  {#if estado === 'fin'}
    <!-- Abraza un corazón -->
    <g transform={`translate(${k.hx} ${k.hy})`}>
      <path d="M0 7 C-10 0 -9 -8 -4 -8 C-1.8 -8 0 -6.3 0 -4.5 C0 -6.3 1.8 -8 4 -8 C9 -8 10 0 0 7 Z" fill="#FFFFFF" fill-opacity=".6" stroke="#1C2A50" stroke-width="1.6" stroke-linejoin="round" />
      <path d="M-11 -7 q-2 8 5 10 M11 -7 q2 8 -5 10" fill="none" stroke="#1C2A50" stroke-width="2" stroke-linecap="round" />
    </g>
  {/if}

  {#if estado === 'curso' && !retrato}
    <!-- Progreso: una barra bajo la figura -->
    <rect x="10" y="63" width="44" height="5" rx="2.5" fill="#E2E5EF" />
    <rect x="10" y="63" width={Math.max(4, 44 * progreso)} height="5" rx="2.5" fill="#1C2A50" class="barra" />
  {/if}
</svg>

<style>
  svg { width: 100%; height: 100%; display: block; overflow: visible; }
  .cuerpo > * { stroke: #1C2A50; stroke-width: 2.4; paint-order: stroke; filter: drop-shadow(0 0 0 #FFF); transition: fill .4s; }
  .z { font: 700 11px/1 Roboto, sans-serif; animation: flota 2.4s ease-in-out infinite; }
  .z2 { font-size: 8px; animation-delay: .6s; }
  .fin .cuerpo { animation: salto .6s cubic-bezier(.3,1.6,.5,1) both; transform-origin: 32px 58px; }
  .barra { transition: width .4s; }
  @keyframes flota { 0%, 100% { opacity: .2; transform: translateY(2px); } 50% { opacity: 1; transform: translateY(-2px); } }
  @keyframes salto { from { transform: scale(.85); } to { transform: scale(1); } }
  @media (prefers-reduced-motion: reduce) { .z, .fin .cuerpo { animation: none; } .barra, .cuerpo > * { transition: none; } }
</style>
