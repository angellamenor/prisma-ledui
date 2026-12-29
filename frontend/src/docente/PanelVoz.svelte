<script lang="ts">
  // Dar voz al alumnado, dentro de la página del grupo: código, QR (también como enlace) y proyección.
  // Las respuestas llegan cifradas al buzón del servidor, aunque los dispositivos no estén en la misma red.
  // El progreso de cada alumno se ve en su ficha del aula (esperando → hablando → terminado).
  import type { Group } from '../lib/db';
  import { showCode } from '../lib/crypto';
  import { live, closeSession } from './session.svelte';
  import QRCode from 'qrcode';

  let { group, onclose }: { group: Group; onclose: () => void } = $props();
  let projecting = $state(false);

  const students = $derived(group.students);
  const nRecv = $derived(students.filter(s => live.received.includes(s.num)).length);
  const pct = (n: number) => (students.length ? (n / students.length) * 100 : 0);
  // El QR solo abre la aplicación en modo alumnado: el código de clase se escribe después (paso 2)
  // Dirección pública de la app (VITE_PUBLIC_URL) o la de esta página. Sin "#", para que el móvil la reconozca como enlace.
  // Dirección completa, corta y sin parámetros (https://servidor/unirse): así todos los lectores de QR
  // la reconocen como enlace y ofrecen abrirla. Se usa la dirección real de esta página.
  const publica = import.meta.env.VITE_PUBLIC_URL as string | undefined;
  const base = (publica && /^https?:\/\//i.test(publica) ? publica : location.origin).replace(/\/+$/, '');
  const joinUrl = $derived(live.session ? `${base}/unirse` : '');
  let qr = $state('');
  $effect(() => {
    if (joinUrl) QRCode.toString(joinUrl, { type: 'svg', margin: 4, errorCorrectionLevel: 'M', color: { dark: '#000000', light: '#FFFFFF' } }).then(s => (qr = s));
  });

  async function finish() {
    const pendientes = students.length - nRecv;
    if (pendientes && !confirm(`Faltan ${pendientes} tests por llegar. Lo que envíen después quedará guardado y llegará cuando vuelvas a este grupo (durante 30 días). ¿Cerrar?`)) return;
    await closeSession();
    onclose();
  }
</script>

{#if live.session}
  <section class="voz" aria-label="Dar voz al alumnado">
    <div class="cabecera">
      <h2>Dar voz al alumnado</h2>
      <span class="abierta" role="status"><i aria-hidden="true"></i>Sesión abierta</span>
      <span class="contador" role="status" aria-label={`${nRecv} de ${students.length} han terminado`}>
        <span class="mini-barra" aria-hidden="true"><span style:width={`${pct(nRecv)}%`}></span></span>
        <span><strong>{nRecv}</strong>/{students.length} han terminado</span>
      </span>
    </div>

    {#if live.lastError}<div class="aviso revisar">{live.lastError}</div>{/if}

    <div class="codigo">
      <ol class="tres-pasos">
        <li style:--c="var(--magenta)"><span class="n">1</span><span class="que">Escanea el QR</span>
          <a class="qr" href={joinUrl} target="_blank" rel="noopener" aria-label="Código QR para abrir el test (también es un enlace)">{@html qr}</a></li>
        <li style:--c="var(--cian)"><span class="n">2</span><span class="que">Escribe el código</span>
          <span class="mono grande" aria-label={showCode(live.session.room)}>{#each showCode(live.session.room).split(' · ') as parte (parte)}<span class="linea">{parte}</span>{/each}</span></li>
        <li style:--c="var(--lima)"><span class="n">3</span><span class="que">Escribe tu número de lista</span>
          <span class="lista" aria-hidden="true">?</span></li>
      </ol>
      <div class="pie">
        <button type="button" class="btn proyectar" onclick={() => (projecting = true)}>
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="12" rx="1.5"/><path d="M12 16v4M8 20h8"/></svg>
          Proyectar en el aula</button>
        <a class="papel" href={`#/papel/${group.id}`}>¿Sin dispositivos? Hazlo en papel</a>
        <button type="button" class="btn cerrar" onclick={finish}>Cerrar la sesión</button>
      </div>
    </div>
    <p class="muted nota">Funciona aunque los dispositivos no estén en la misma red: cada dispositivo envía solo el número de lista y las respuestas, cifradas. Sigue su progreso en las fichas del aula.</p>
  </section>

  {#if projecting}
    <div class="proyeccion" role="dialog" aria-modal="true" aria-label="Pasos para entrar en el test">
      <ol class="tres-pasos grande-p">
        <li style:--c="var(--magenta)"><span class="n">1</span><span class="que">Escanea el QR</span>
          <div class="qr grande-qr">{@html qr}</div></li>
        <li style:--c="var(--cian)"><span class="n">2</span><span class="que">Escribe el código</span>
          <span class="mono grande" aria-label={showCode(live.session.room)}>{#each showCode(live.session.room).split(' · ') as parte (parte)}<span class="linea">{parte}</span>{/each}</span></li>
        <li style:--c="var(--lima)"><span class="n">3</span><span class="que">Escribe tu número de lista</span>
          <span class="lista" aria-hidden="true">?</span></li>
      </ol>
      <button type="button" class="btn secundario" onclick={() => (projecting = false)}>Cerrar</button>
    </div>
  {/if}
{/if}

<style>
  .voz { display: flex; flex-direction: column; gap: 12px; animation: entra .3s ease-out; }
  @keyframes entra { from { opacity: 0; transform: translateY(-8px); } to { opacity: 1; transform: none; } }
  .cabecera { display: flex; align-items: center; gap: 12px 16px; flex-wrap: wrap; }
  .cabecera h2 { font-size: 22px; margin-right: auto; }
  .nota { margin: 0; font-size: 13px; }
  .pie { display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
  .papel { color: #FFF; font-size: 15px; text-decoration: underline; text-underline-offset: 3px; }
  .cerrar { margin-left: auto; background: transparent; color: #FFF; border: 2px solid rgba(255,255,255,.7); min-height: 44px; }
  .cerrar:hover { background: rgba(255,255,255,.1); }
  a.qr { display: block; cursor: pointer; transition: transform .15s; }
  a.qr:hover { transform: scale(1.04); }
  .abierta { display: inline-flex; align-items: center; gap: 12px; font-size: 16px; font-weight: 700; color: var(--marino); background: var(--lima); padding: 8px 24px 8px 18px; border-radius: 999px; animation: brillo 2s ease-in-out infinite; }
  .abierta i { width: 14px; height: 14px; border-radius: 50%; background: #1F6B3A; animation: latido 1.2s ease-in-out infinite; }
  @keyframes latido { 50% { transform: scale(1.6); opacity: .4; } }
  @keyframes brillo { 0%, 100% { box-shadow: 0 0 0 0 rgba(127,205,67,.55); } 50% { box-shadow: 0 0 0 10px rgba(127,205,67,0); } }

  .contador { display: inline-flex; align-items: center; gap: 8px; font-size: 14px; color: var(--gris-2); padding: 8px 14px; border-radius: 999px; background: #F6F7FB; border: 1px solid var(--linea); }
  .contador strong { color: var(--tinta); }
  .mini-barra { width: 64px; height: 6px; border-radius: 3px; background: #E2E5EF; overflow: hidden; display: inline-flex; }
  .mini-barra span { background: var(--hoja); }

  .codigo { background: var(--marino); color: #FFF; border-radius: 20px; padding: 22px; display: flex; flex-direction: column; gap: 18px; }
  .tres-pasos { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
  .tres-pasos li { position: relative; display: flex; flex-direction: column; align-items: center; justify-content: flex-start; gap: 10px; padding: 18px 12px 16px; border-radius: 16px; background: rgba(255,255,255,.07); border-top: 6px solid var(--c); text-align: center; }
  .tres-pasos .n { width: 38px; height: 38px; border-radius: 50%; background: var(--c); color: var(--marino); font-size: 19px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; }
  .tres-pasos .que { font-size: 15px; font-weight: 500; color: #FFF; }
  .qr { background: #FFF; padding: 7px; border-radius: 10px; width: 124px; height: 124px; flex-shrink: 0; }
  .qr :global(svg) { width: 100%; height: 100%; display: block; }
  .grande { display: flex; flex-direction: column; align-items: center; font-size: clamp(34px, 3.6vw, 48px); font-weight: 700; letter-spacing: .08em; line-height: 1.15; white-space: nowrap; margin: auto 0;
    color: var(--marino); background: #FFF; border-radius: 12px; padding: 10px 16px; }
  .lista { margin: auto 0; width: 124px; height: 124px; border-radius: 18px; border: 4px dashed rgba(255,255,255,.6); font-size: 64px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; color: #FFF; }
  .proyectar { background: #FFF; color: var(--marino); min-height: 48px; align-self: flex-start; }



  .proyeccion { position: fixed; inset: 0; background: var(--marino); color: #FFF; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 28px; z-index: 30; padding: 24px; }
  .proyeccion .tres-pasos { flex: 0 1 auto; width: min(1200px, 100%); }
  .grande-p .que { font-size: clamp(20px, 2.4vw, 32px); }
  .grande-p .n { width: 56px; height: 56px; font-size: 28px; }
  .grande-p .grande { font-size: clamp(56px, 6.5vw, 120px); padding: 18px 30px; }
  .grande-p .lista { width: min(38vh, 22vw); height: min(38vh, 22vw); font-size: min(22vh, 13vw); border-width: 6px; border-radius: 28px; }
  .grande-qr { width: min(38vh, 26vw); height: min(38vh, 26vw); padding: 12px; }
  @media (max-width: 720px) { .tres-pasos { grid-template-columns: 1fr; } }
  @media (prefers-reduced-motion: reduce) { .abierta, .abierta i { animation: none; } }
</style>
