<script lang="ts">
  // Una pregunta del test: una por pantalla, estructura siempre igual, audio, pausa y "No lo sé".
  // Registra la conducta de respuesta (D14) sin mostrar nunca un cronómetro.
  import { onDestroy } from 'svelte';
  import AvatarAlumno from '../docente/AvatarAlumno.svelte';
  import type { UITestItem } from '../lib/content';
  import type { ItemTelemetry } from '../lib/db';

  let { item, num, index, total, selected, onanswer, ontelemetry, onnext, onprev }: {
    item: UITestItem; num: number; index: number; total: number; selected: number | null;
    onanswer: (key: string, sort: number) => void; ontelemetry: (key: string, t: ItemTelemetry) => void;
    onnext: () => void; onprev: () => void;
  } = $props();

  // svelte-ignore state_referenced_locally
  let pick = $state<number | null>(selected); // el componente se recrea en cada pregunta
  let paused = $state(false);
  let speaking = $state(false);

  const t: ItemTelemetry = { ms: 0, listens: 0, changes: 0, pauses: 0 };
  let since = performance.now();
  let ended = false;
  const stop = () => { if (!paused && !ended) t.ms += performance.now() - since; };

  const options = $derived(item.options.filter(o => o.sort !== 9));
  const dontKnow = $derived(item.options.find(o => o.sort === 9));

  // Al elegir, se pasa sola a la siguiente (se ve el ✓ un momento). En la última se pulsa "Terminar".
  let avance: ReturnType<typeof setTimeout> | undefined;
  const ultima = $derived(index === total - 1);
  function choose(sort: number) {
    if (pick !== null && pick !== sort) t.changes++;
    pick = sort; onanswer(item.key, sort);
    clearTimeout(avance);
    if (!ultima) avance = setTimeout(() => { if (!paused && !ended) finish('next'); }, 550);
  }
  function listen() {
    if (!('speechSynthesis' in window)) return;
    speechSynthesis.cancel();
    t.listens++;
    const parts = [item.audio_text ?? item.prompt, ...options.map((o, i) =>
      `${o.label ?? `Opción ${i + 1}`}. ${o.steps ? o.steps.map(s => s.text).join(' ') : o.text}`)];
    const u = new SpeechSynthesisUtterance(parts.join('. '));
    u.lang = 'es-ES'; u.rate = 0.9;
    u.onend = () => (speaking = false);
    speaking = true;
    speechSynthesis.speak(u);
  }
  function pause() { clearTimeout(avance); stop(); paused = true; t.pauses++; speechSynthesis?.cancel(); }
  function resume() { paused = false; since = performance.now(); }
  function finish(dir: 'next' | 'prev') {
    stop(); ended = true; // evita contar dos veces
    speechSynthesis?.cancel();
    ontelemetry(item.key, { ...t });
    if (dir === 'next') onnext(); else onprev();
  }
  onDestroy(() => { clearTimeout(avance); speechSynthesis?.cancel(); });

  // 2 opciones → 2 columnas · 3 → 3 · 4 → cuadrícula 2 × 2 (en pantallas estrechas, una columna)
  const cols = $derived(options.length === 3 ? 3 : 2);
</script>

<header class="cab">
  <span class="num"><span class="yo" aria-hidden="true"><AvatarAlumno {num} estado="curso" retrato /></span><strong>Nº {num}</strong></span>
  <div class="puntos" role="img" aria-label={`Pregunta ${index + 1} de ${total}`}>
    {#each Array(total) as _, i (i)}<span class:hecho={i < index} class:actual={i === index}></span>{/each}
    <span class="cuenta">{index + 1} de {total}</span>
  </div>
  <div class="acciones">
    <button type="button" class="btn primario" onclick={listen} aria-pressed={speaking}>
      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#FFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9h4l5-4v14l-5-4H4z"/><path d="M16.5 9.5a3.5 3.5 0 0 1 0 5M19 7a7 7 0 0 1 0 10"/></svg>Escuchar</button>
    <button type="button" class="btn secundario" style="color:var(--tinta);border-color:#C9CEEB" onclick={pause}>
      <svg width="20" height="20" viewBox="0 0 24 24" fill="#1A1F33" aria-hidden="true"><rect x="6" y="5" width="4" height="14" rx="1.5"/><rect x="14" y="5" width="4" height="14" rx="1.5"/></svg>Pausa</button>
  </div>
</header>

<main class="cuerpo">
  <span class="chip dim" style="font-size:15px;font-weight:700">{item.category_label}</span>
  <h1>{item.prompt}</h1>
  <div class="opciones" style:--cols={cols}>
    {#each options as o (o.sort)}
      <button type="button" class="opcion" data-orden={o.sort} aria-pressed={pick === o.sort} onclick={() => choose(o.sort)}>
        {#if o.label}<span style="font-size:17px;font-weight:700;color:var(--gris-2)">{o.label}</span>{/if}
        {#if o.steps}
          <span style="display:flex;flex-direction:column;gap:10px;font-size:22px">
            {#each o.steps as s, i (i)}<span class="paso"><b>{i + 1}</b>{s.text}</span>{/each}
          </span>
        {:else}
          <span style="font-size:22px;line-height:1.4">{o.text}</span>
        {/if}
        <span class="elijo">{pick === o.sort ? '✓ Elijo esta' : 'Elijo esta'}</span>
      </button>
    {/each}
  </div>
  {#if dontKnow}
    <button type="button" class="nolose" aria-pressed={pick === dontKnow.sort} onclick={() => choose(dontKnow.sort)}>No lo sé</button>
  {/if}
</main>

<footer class="pie">
  {#if index > 0}<button type="button" class="btn secundario" onclick={() => finish('prev')}>← Anterior</button>{:else}<span></span>{/if}
  {#if ultima}
    {#if pick === null}<span class="muted pista">Elige una respuesta para terminar</span>{:else}<span></span>{/if}
  {:else if pick !== null}
    <button type="button" class="btn secundario" onclick={() => { clearTimeout(avance); finish('next'); }}>Siguiente →</button>
  {:else}<span class="muted pista">Al elegir, pasa sola a la siguiente</span>{/if}
</footer>

{#if ultima && pick !== null && !paused}
  <!-- Última pregunta contestada: el botón de terminar se ve siempre, sin tener que bajar -->
  <div class="terminar-fijo">
    <button type="button" class="btn grande-fin" onclick={() => finish('next')}>
      <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="#FFF" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>Terminar</button>
  </div>
{/if}

{#if paused}
  <div class="pausa" role="dialog" aria-modal="true" aria-label="En pausa">
    <h1>En pausa</h1>
    <p style="font-size:22px;margin:0">Descansa un poco. Seguirás en la misma pregunta.</p>
    <button type="button" class="btn fuerte" onclick={resume}>Seguir</button>
  </div>
{/if}

<style>
  .cab { position: relative; min-height: 72px; background: #FFF; border-bottom: 6px solid transparent; border-image: linear-gradient(90deg, var(--magenta) 0 20%, var(--lima) 20% 40%, var(--cian) 40% 60%, var(--naranja) 60% 80%, var(--azul-jccm) 80%) 1; display: flex; align-items: center; gap: 16px; padding: 8px 20px; flex-wrap: wrap; }
  .num { font-size: 20px; display: inline-flex; align-items: center; gap: 8px; }
  .yo { width: 46px; height: 48px; display: inline-block; }
  .puntos { display: flex; align-items: center; gap: 4px; flex-wrap: wrap; }
  .puntos span:not(.cuenta) { width: 9px; height: 9px; border-radius: 50%; background: #D5D9E8; }
  .puntos .hecho { background: var(--lima) !important; }
  .puntos .actual { background: var(--azul) !important; outline: 3px solid #C9D1FA; }
  .cuenta { font-size: 16px; color: var(--gris); margin-left: 8px; }
  .acciones { margin-left: auto; display: flex; gap: 10px; }
  .acciones .btn { min-height: 52px; font-size: 18px; padding: 0 16px; }
  .cuerpo { flex: 1; display: flex; flex-direction: column; align-items: center; gap: 18px; padding: 22px 24px; }
  .opciones { display: grid; gap: 16px; width: 100%; max-width: 1080px; grid-template-columns: repeat(var(--cols), minmax(0, 1fr)); }
  @media (max-width: 700px) { .opciones { grid-template-columns: 1fr; } }
  .nolose { font: inherit; font-size: 20px; font-weight: 700; min-height: 56px; padding: 0 26px; border-radius: 999px; background: #FFF; border: 3px solid #D5D9E8; cursor: pointer; }
  .nolose[aria-pressed="true"] { border-color: var(--azul); }
  .dim { background: color-mix(in srgb, var(--dim, var(--azul)) 16%, #FFF); color: color-mix(in srgb, var(--dim, var(--azul)) 70%, #1A1F33); transition: background-color .8s, color .8s; }
  .opciones :global(.opcion[aria-pressed="true"]) { border-color: color-mix(in srgb, var(--dim, var(--azul)) 75%, #1C2A50); }
  .pista { align-self: center; font-size: 16px; }
  .pie { display: flex; justify-content: space-between; padding: 0 24px 20px; gap: 12px; }
  .terminar-fijo { position: fixed; left: 0; right: 0; bottom: 0; display: flex; justify-content: center; padding: 18px 24px 26px; background: linear-gradient(transparent, rgba(244,246,252,.96) 35%); z-index: 9; animation: sube .3s ease-out; }
  .grande-fin { min-height: 76px; min-width: min(420px, 90vw); font-size: 28px; gap: 12px; background: #2E8A4E; color: #FFF; border-radius: 999px; border: 0; box-shadow: 0 10px 28px rgba(28,42,80,.25); }
  @keyframes sube { from { transform: translateY(30px); } to { transform: none; } }
  .pausa { position: fixed; inset: 0; background: rgba(244,246,252,.97); display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 20px; z-index: 10; padding: 24px; text-align: center; }
</style>
