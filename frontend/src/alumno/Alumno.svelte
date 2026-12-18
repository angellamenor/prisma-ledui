<script lang="ts">
  // Modo alumnado: solo el código de clase y el test. No guarda nombres ni resultados;
  // únicamente el envío cifrado pendiente (outbox) hasta que llega al buzón del servidor.
  // Las respuestas van cifradas con la clave del docente y solo llevan el número de lista y,
  // por posición, la respuesta de cada pregunta. Llegan aunque no se esté en la misma red.
  import { db, type ItemTelemetry } from '../lib/db';
  import { encryptFor, decrypt, teacherKeyPair } from '../lib/crypto';
  import { studentLink } from '../lib/relay';
  import { verSala, enviarRespuesta, type Compacto } from '../lib/buzon';
  import { packVersion, studentItems, type UITestItem } from '../lib/content';
  import type { StageCode, StudentAnswers } from '../engine';
  import Pregunta from './Pregunta.svelte';
  import { barajarTest } from './barajar';
  import { colorDim } from '../docente/colores';
  import Prisma from '../lib/Prisma.svelte';
  import Beta from '../lib/Beta.svelte';
  import Creditos from '../lib/Creditos.svelte';

  type Fase = 'entrar' | 'cargando' | 'quien' | 'test' | 'confirmar' | 'enviando' | 'fin' | 'error';
  let fase = $state<Fase>('entrar');
  let codeInput = $state('');
  let numInput = $state('');
  let message = $state('');
  let online = $state(false);

  let room = '';
  let num = $state(0);
  let meta: { pubkey: JsonWebKey; version: string; stage: StageCode } | null = null;
  let link: ReturnType<typeof studentLink> | null = null;

  let items = $state<UITestItem[]>([]);
  let idx = $state(0);
  let answers = $state<StudentAnswers>({});
  const telemetry: Record<string, ItemTelemetry> = {};

  const cleanCode = (s: string) => s.toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8);
  // Mismo formato que ve el docente: ABCD · 2345
  const formatCode = (s: string) => { const c = cleanCode(s); return c.length > 4 ? `${c.slice(0, 4)} · ${c.slice(4)}` : c; };
  function onCode(e: Event) { const el = e.currentTarget as HTMLInputElement; codeInput = formatCode(el.value); el.value = codeInput; }

  // Llegada desde el QR (#/unirse). Los QR antiguos traían el código (#/unirse/CÓDIGO): se respeta.
  if (location.hash.startsWith('#/unirse')) { codeInput = formatCode(location.hash.slice(9)); history.replaceState(null, '', location.pathname); }
  const canStart = $derived(cleanCode(codeInput).length === 8 && /^\d{1,2}$/.test(numInput.trim()) && Number(numInput) > 0);

  // ¿Quedó un envío pendiente? Se reintenta solo.
  db.outbox().then(o => { if (o) { room = o.room; num = o.num; fase = 'enviando'; void enviar(); } });

  // El relé en directo sirve para preguntar «¿quién soy?» al equipo del docente y para que vea el progreso.
  // Si falla, el test sigue igual: las respuestas van por el buzón.
  let soy = $state<string | null>(null);
  let claveAlumno: { privateKey: CryptoKey; publicJwk: JsonWebKey } | null = null;
  let esperaQuien: ReturnType<typeof setTimeout> | undefined;
  const idQuien = crypto.randomUUID();
  function connect() {
    link?.close();
    link = studentLink(room, async (m) => {
      if (m.type === 'soy' && m.id === idQuien && claveAlumno && fase === 'cargando') {
        try { soy = (await decrypt<{ n: string }>(claveAlumno.privateKey, String(m.payload))).n; } catch { soy = null; }
        clearTimeout(esperaQuien); fase = 'quien';
      }
    }, () => {
      if (fase === 'cargando' && claveAlumno) link?.send({ type: 'quien', id: idQuien, num, pubkey: claveAlumno.publicJwk });
      else sendProgress();
    }, (o) => (online = o));
  }
  function noSoyYo() { link?.close(); link = null; soy = null; numInput = ''; fase = 'entrar'; }
  function siSoyYo() { fase = 'test'; sendProgress(); }

  let reintento: ReturnType<typeof setTimeout> | undefined;
  async function enviar() {
    const o = await db.outbox();
    if (!o) return;
    clearTimeout(reintento);
    try {
      await enviarRespuesta(o.room, o.id, o.payload);
      await db.clearOutbox();
      sendProgress(true);
      fase = 'fin';
      link?.close();
    } catch (e) {
      online = false;
      if ((e as { status?: number }).status === 404) { await db.clearOutbox(); fase = 'error'; message = 'La sesión de tu profe ya ha caducado. Avísale.'; return; }
      reintento = setTimeout(enviar, 5000); // sin conexión: se reintenta solo
    }
  }

  async function start() {
    room = cleanCode(codeInput); num = Number(numInput);
    fase = 'cargando';
    try {
      meta = await verSala(room);
    } catch (e) {
      fase = 'error';
      message = (e as { status?: number }).status === 404 ? 'Ese código no existe. Revisa el código de la pizarra.' : 'No hay conexión. Comprueba la wifi o los datos e inténtalo otra vez.';
      return;
    }
    try {
      const p = await packVersion(meta.version);
      items = barajarTest(studentItems(p, meta.stage), `${room}-${num}`);
      idx = 0; answers = {};
    } catch { fase = 'error'; message = 'No se ha podido cargar el test. Avisa a tu profe.'; return; }
    // ¿Eres…? El equipo del docente responde con el nombre corto, cifrado para este dispositivo.
    // Si no responde en unos segundos, se confirma solo con el número de lista.
    soy = null;
    claveAlumno = await teacherKeyPair();
    connect();
    clearTimeout(esperaQuien);
    esperaQuien = setTimeout(() => { if (fase === 'cargando') fase = 'quien'; }, 4000);
  }

  function sendProgress(fin = false) { link?.send({ type: 'progress', num, done: fin ? items.length : idx, total: items.length }); }

  function onAnswer(key: string, sort: number) { answers[key] = sort; }
  function onTelemetry(key: string, t: ItemTelemetry) {
    const prev = telemetry[key] ?? { ms: 0, listens: 0, changes: 0, pauses: 0 };
    telemetry[key] = { ms: prev.ms + t.ms, listens: prev.listens + t.listens, changes: prev.changes + t.changes, pauses: prev.pauses + t.pauses };
  }

  async function next() {
    if (idx < items.length - 1) { idx++; sendProgress(); return; }
    fase = 'confirmar';   // última respondida: pantalla aparte para enviar, sin tener que bajar
  }
  async function enviarRespuestas() {
    // Fin: cifrar lo mínimo (número de lista y respuesta por posición) y dejarlo en el buzón
    fase = 'enviando';
    const t = (k: string): [number, number, number, number] => { const x = telemetry[k]; return x ? [Math.round(x.ms), x.listens, x.changes, x.pauses] : [0, 0, 0, 0]; };
    const datos: Compacto = { n: num, v: meta!.version, a: items.map(it => answers[it.key] ?? null), t: items.map(it => t(it.key)) };
    const payload = await encryptFor(meta!.pubkey, datos);
    await db.saveOutbox({ room, id: crypto.randomUUID(), num, payload, done: items.length, total: items.length });
    await enviar();
  }
  function prev() { if (idx > 0) idx--; }
</script>

<div class="alumno" style:--dim={fase === 'test' && items[idx] ? colorDim(items[idx]!.dimension_num) : null}>
  {#if fase === 'test' && items[idx]}
    {#key idx}
      <Pregunta item={items[idx]!} {num} index={idx} total={items.length}
        selected={answers[items[idx]!.key] ?? null}
        onanswer={onAnswer} ontelemetry={onTelemetry} onnext={next} onprev={prev} />
    {/key}
  {:else}
    <div class="centro">
      <span class="logo-alumno"><Prisma size={64} /><Beta /></span>

      {#if fase === 'entrar'}
        <h1>¡Hola! Vamos a empezar</h1>
        <ol class="pasos-alumno">
          <li class="hecho"><span class="n" aria-hidden="true">✓</span><span>Has abierto la prueba</span></li>
          <li><label class="grande"><span class="titulo"><span class="n">2</span>Escribe el código de la pizarra</span>
            <input class="mono" autocomplete="off" autocapitalize="characters" maxlength="11" value={codeInput} oninput={onCode} placeholder="ABCD · 2345"></label></li>
          <li><label class="grande"><span class="titulo"><span class="n">3</span>Escribe tu número de lista</span>
            <input inputmode="numeric" maxlength="2" bind:value={numInput} placeholder="?"></label></li>
        </ol>
        <button type="button" class="btn fuerte" disabled={!canStart} onclick={start}>Empezar</button>

      {:else if fase === 'cargando'}
        <h1>Conectando…</h1>

      {:else if fase === 'quien'}
        <div class="quien">
          <h1>{soy ? `¿Eres ${soy}?` : `¿Eres el número ${num} de la lista?`}</h1>
          {#if soy}<p class="texto">Número de lista {num}</p>{/if}
          <div class="si-no">
            <button type="button" class="btn grande-si" onclick={siSoyYo}>Sí</button>
            <button type="button" class="btn grande-no" onclick={noSoyYo}>No</button>
          </div>
        </div>

      {:else if fase === 'confirmar'}
        <div class="listo-enviar">
          <svg width="88" height="88" viewBox="0 0 24 24" fill="none" stroke="#2E8A4E" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M7 12.5l3.2 3.2L17 9"/></svg>
          <h1>Has respondido todas las preguntas</h1>
          <p class="texto">¿Enviar respuestas?</p>
          <button type="button" class="btn terminar" onclick={enviarRespuestas}>Terminar</button>
          <button type="button" class="volver" onclick={() => (fase = 'test')}>← Volver a la última pregunta</button>
        </div>

      {:else if fase === 'enviando'}
        <h1>Enviando tus respuestas…</h1>
        <p class="texto">Si no hay conexión, tus respuestas quedan guardadas y se enviarán solas. No cierres esta página.</p>

      {:else if fase === 'fin'}
        <svg width="96" height="96" viewBox="0 0 24 24" fill="none" stroke="#2E8A4E" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M7 12.5l3.2 3.2L17 9"/></svg>
        <h1>¡Terminado! Muchas gracias</h1>
        <p class="texto">Tus respuestas han llegado a tu profe. Ya puedes avisarle.</p>
        <button type="button" class="btn secundario" onclick={() => { fase = 'entrar'; codeInput = ''; numInput = ''; }}>Volver al inicio</button>

      {:else}
        <h1>Algo no ha ido bien</h1>
        <p class="texto">{message}</p>
        <button type="button" class="btn secundario" onclick={() => (fase = 'entrar')}>Volver</button>
      {/if}
    </div>
    {#if fase === 'entrar'}<Creditos />{/if}
  {/if}
</div>

<style>
  /* Cada dimensión tiñe el fondo con su color, muy suave, mientras se responde */
  .alumno { background-color: color-mix(in srgb, var(--dim, transparent) 9%, var(--fondo, #F4F6FC)); transition: background-color .8s ease; }
  @media (prefers-reduced-motion: reduce) { .alumno { transition: none; } }
  .centro { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 24px; padding: 32px 20px; text-align: center; }
  .pasos-alumno { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 20px; width: 100%; max-width: 420px; }
  .pasos-alumno .hecho { display: flex; align-items: center; gap: 12px; font-size: 20px; color: var(--hoja-osc); font-weight: 700; }
  .n { width: 40px; height: 40px; border-radius: 50%; background: var(--azul); color: #FFF; display: inline-flex; align-items: center; justify-content: center; flex-shrink: 0; font-size: 20px; }
  .hecho .n { background: var(--hoja); }
  .titulo { display: flex; align-items: center; gap: 12px; }
  .grande { display: flex; flex-direction: column; gap: 8px; font-size: 22px; font-weight: 700; width: 100%; max-width: 420px; text-align: left; }
  .grande input { font-size: 32px; padding: 14px 18px; border: 3px solid #C9CEEB; border-radius: 14px; text-align: center; letter-spacing: .06em; }
  .texto { font-size: 22px; max-width: 640px; margin: 0; }
  .listo-enviar { display: flex; flex-direction: column; align-items: center; gap: 14px; text-align: center; }
  .terminar { min-height: 84px; min-width: min(440px, 88vw); font-size: 32px; font-weight: 700; border-radius: 999px; background: #2E8A4E; color: #FFF; border: 0; box-shadow: 0 10px 28px rgba(28,42,80,.22); }
  .terminar:hover { background: #26773F; }
  .volver { font: inherit; font-size: 17px; background: none; border: 0; color: var(--gris); text-decoration: underline; cursor: pointer; margin-top: 6px; }
  .logo-alumno { display: inline-flex; align-items: center; gap: 10px; }
  .quien { display: flex; flex-direction: column; align-items: center; gap: 14px; }
  .si-no { display: flex; gap: 18px; margin-top: 8px; }
  .grande-si, .grande-no { min-width: 150px; min-height: 72px; font-size: 28px; font-weight: 700; border-radius: 999px; border: 0; }
  .grande-si { background: #2E8A4E; color: #FFF; }
  .grande-no { background: #FFF; color: var(--marino); border: 3px solid #C9CEEB; }
</style>
