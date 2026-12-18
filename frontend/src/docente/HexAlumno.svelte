<script lang="ts">
  // El alumno en la ficha del aula: un hexágono con cara.
  //   sin tu observación → gris y dormido
  //   con tu observación → despierto, con los colores de sus seis dimensiones; las que conviene atender (nivel 3–4) resaltan
  //   durante la voz del alumnado: esperando (mira a los lados) · respondiendo (habla) · terminado (sonríe)
  import { colorDim } from './colores';

  let { niveles = null, voz = null, progreso = 0 }: {
    niveles?: Record<number, number> | null;
    voz?: 'espera' | 'habla' | null;
    progreso?: number;
  } = $props();

  const despierto = $derived(!!niveles);
  const OP = [0, 0.3, 0.55, 0.9, 1];
  // Como en el perfil: el nivel 1 (LEdui base) llena el interior y cada nivel más hace crecer el sector
  const RADIO = [0, 21, 25, 29, 31];
  const pt = (i: number, r: number) => { const a = (-90 + 60 * i) * Math.PI / 180; return [32 + r * Math.cos(a), 32 + r * Math.sin(a)] as const; };
  const sector = (i: number, r: number) => { const [x1, y1] = pt(i, r); const [x2, y2] = pt(i + 1, r); return `32,32 ${x1.toFixed(1)},${y1.toFixed(1)} ${x2.toFixed(1)},${y2.toFixed(1)}`; };
  const interior = [0, 1, 2, 3, 4, 5].map(i => pt(i, 14).map(n => n.toFixed(1)).join(',')).join(' ');
  const borde = [0, 1, 2, 3, 4, 5].map(i => pt(i, 29).map(n => n.toFixed(1)).join(',')).join(' ');
  const nivel = (i: number) => niveles?.[i + 1] ?? 1;
</script>

<svg viewBox="-2 -6 68 76" aria-hidden="true" class:dormido={!despierto} class:espera={voz === 'espera'} class:habla={voz === 'habla'}>
  <g class="sectores">
    {#each [0, 1, 2, 3, 4, 5] as i (i)}
      {@const alto = despierto && nivel(i) >= 3}
      <polygon points={sector(i, despierto ? RADIO[nivel(i)]! : 29)} class:alto
        fill={despierto ? colorDim(i + 1) : '#DADDE8'} fill-opacity={despierto ? OP[nivel(i)] : 1}
        stroke="#FFF" stroke-width="1.4" stroke-linejoin="round" />
    {/each}
    <polygon points={borde} fill="none" stroke="#1C2A50" stroke-opacity={despierto ? 0.25 : 0.18} stroke-width="1.2" stroke-linejoin="round" />
  </g>
  <polygon points={interior} fill="#FFF" stroke="#1C2A50" stroke-width="1.6" stroke-linejoin="round" />

  <g class="cara" fill="none" stroke="#1C2A50" stroke-width="1.8" stroke-linecap="round">
    {#if !despierto && !voz}
      <path d="M24.5 30.5 q2.2 1.8 4.4 0 M35.1 30.5 q2.2 1.8 4.4 0" />
      <path d="M30 37 h4" />
    {:else}
      <g class="ojos"><circle cx="27.6" cy="30" r="1.6" fill="#1C2A50" stroke="none" /><circle cx="36.4" cy="30" r="1.6" fill="#1C2A50" stroke="none" /></g>
      {#if voz === 'habla'}
        <ellipse class="boca" cx="32" cy="36.6" rx="2.6" ry="1.8" fill="#1C2A50" stroke="none" />
      {:else if voz === 'espera'}
        <path d="M29.5 36.5 h5" />
      {:else}
        <path d="M28 35 q4 3.6 8 0" />
      {/if}
    {/if}
  </g>

  {#if !despierto && !voz}
    <text x="50" y="6" class="z" fill="#8A90A8">z</text>
    <text x="57" y="-1" class="z z2" fill="#8A90A8">z</text>
  {/if}
  {#if voz === 'espera'}
    <g class="puntos" fill="#8A90A8"><circle cx="48" cy="4" r="2" /><circle cx="54" cy="4" r="2" /><circle cx="60" cy="4" r="2" /></g>
  {/if}
  {#if voz === 'habla'}
    <g class="ondas" fill="none" stroke="var(--naranja, #E36C33)" stroke-width="2" stroke-linecap="round"><path d="M52 6 q3 4 0 8" /><path d="M57 3 q5 7 0 14" /></g>
    <rect x="10" y="66" width="44" height="4.5" rx="2.25" fill="#E2E5EF" />
    <rect x="10" y="66" width={Math.max(4, 44 * progreso)} height="4.5" rx="2.25" fill="#1C2A50" class="barra" />
  {/if}
</svg>

<style>
  svg { width: 100%; height: 100%; display: block; overflow: visible; }
  .sectores polygon { transition: fill .6s, fill-opacity .6s; }
  .alto { filter: drop-shadow(0 1px 2px rgba(28,42,80,.35)); }
  .dormido .sectores { opacity: .9; }
  .z { font: 700 10px/1 Roboto, sans-serif; animation: flota 2.4s ease-in-out infinite; }
  .z2 { font-size: 7px; animation-delay: .6s; }
  .puntos circle { animation: punto 1.4s ease-in-out infinite; }
  .puntos circle:nth-child(2) { animation-delay: .2s; }
  .puntos circle:nth-child(3) { animation-delay: .4s; }
  .espera .ojos { animation: mira 3s ease-in-out infinite; }
  .boca { animation: habla .32s ease-in-out infinite alternate; transform-box: fill-box; transform-origin: center; }
  .ondas path { animation: onda 1s ease-out infinite; }
  .ondas path:nth-child(2) { animation-delay: .25s; }
  .habla .sectores { animation: rebote .64s ease-in-out infinite alternate; transform-origin: 32px 40px; }
  .barra { transition: width .4s; }
  @keyframes flota { 0%, 100% { opacity: .2; transform: translateY(2px); } 50% { opacity: 1; transform: translateY(-2px); } }
  @keyframes punto { 0%, 100% { opacity: .25; } 50% { opacity: 1; } }
  @keyframes mira { 0%, 40%, 100% { transform: translateX(0); } 50%, 65% { transform: translateX(-2px); } 75%, 90% { transform: translateX(2px); } }
  @keyframes habla { from { transform: scaleY(.35); } to { transform: scaleY(1.25); } }
  @keyframes onda { from { opacity: 1; } to { opacity: 0; } }
  @keyframes rebote { from { transform: scale(1); } to { transform: scale(1.03); } }
  @media (prefers-reduced-motion: reduce) { .z, .puntos circle, .ojos, .boca, .ondas path, .sectores { animation: none !important; } }
</style>
