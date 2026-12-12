<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { showCode } from '../lib/crypto';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';
  import QRCode from 'qrcode';
  import { nombreCorto } from '../lib/nombres';
  import AvatarAlumno from './AvatarAlumno.svelte';

  let { pack }: { pack: FullPack } = $props();
  let group = $state<Group | null>(null);
  let projecting = $state(false);

  $effect(() => {
    const gid = live.session?.groupId;
    if (gid) db.groups().then(gs => (group = gs.find(g => g.id === gid) ?? null));
  });

  const students = $derived(group?.students ?? []);
  const nRecv = $derived(students.filter(s => live.received.includes(s.num)).length);
  const nProg = $derived(students.filter(s => !live.received.includes(s.num) && live.progress[s.num]).length);
  const pct = (n: number) => (students.length ? (n / students.length) * 100 : 0);
  // El QR solo abre la aplicación en modo alumnado: el código de clase se escribe después (paso 2)
  // Dirección pública de la app (VITE_PUBLIC_URL) o la de esta página. Sin "#", para que el móvil la reconozca como enlace.
  const base = ((import.meta.env.VITE_PUBLIC_URL as string | undefined) || `${location.origin}${location.pathname}`).replace(/\/+$/, '');
  const joinUrl = $derived(live.session ? `${base}/?unirse` : '');
  let qr = $state('');
  $effect(() => {
    if (joinUrl) QRCode.toString(joinUrl, { type: 'svg', margin: 1, errorCorrectionLevel: 'M', color: { dark: '#1C2A50', light: '#FFFFFF' } }).then(s => (qr = s));
  });

  async function finish() {
    const pendientes = students.length - nRecv;
    if (pendientes && !confirm(`Faltan ${pendientes} tests por llegar. Si cierras la sesión, esos dispositivos guardarán las respuestas hasta que vuelvas a abrirla. ¿Cerrar?`)) return;
    const gid = live.session?.groupId;
    await closeSession();
    go(gid ? `/grupo/${gid}` : '/');
  }
</script>

{#if !live.session}
  <div class="aviso">No hay ningún test en curso. Ábrelo desde la página de un grupo con "Realizar la prueba al grupo".</div>
  <div><a class="btn primario" href="#/">Mis grupos</a></div>
{:else}
  <div class="cabecera">
    <div>
      <span class="muted">{group?.name ?? ''} · {pack.stages.find(s => s.code === live.session!.stage)?.name ?? live.session.stage}</span>
      <h1>Test</h1>
    </div>
    {#if live.online}
      <span class="abierta" role="status"><i aria-hidden="true"></i>Sesión abierta</span>
    {:else}
      <span class="abierta reconectando" role="status"><i aria-hidden="true"></i>Reconectando…</span>
    {/if}
    <span class="contador" role="status" aria-label={`${nRecv} de ${students.length} han terminado`}>
      <span class="mini-barra" aria-hidden="true"><span style:width={`${pct(nRecv)}%`}></span></span>
      <span><strong>{nRecv}</strong>/{students.length} han terminado</span>
    </span>
  </div>

  {#if live.lastError}<div class="aviso revisar">{live.lastError}</div>{/if}

  <section class="codigo">
    <ol class="tres-pasos">
      <li style:--c="var(--magenta)"><span class="n">1</span><span class="que">Escanea el QR</span>
        <div class="qr" aria-label="Código QR para abrir el test" role="img">{@html qr}</div></li>
      <li style:--c="var(--cian)"><span class="n">2</span><span class="que">Escribe el código</span>
        <span class="mono grande" aria-label={showCode(live.session.room)}>{#each showCode(live.session.room).split(' · ') as parte (parte)}<span class="linea">{parte}</span>{/each}</span></li>
      <li style:--c="var(--lima)"><span class="n">3</span><span class="que">Escribe tu número de lista</span>
        <span class="lista" aria-hidden="true">?</span></li>
    </ol>
    <button type="button" class="btn proyectar" onclick={() => (projecting = true)}>
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="12" rx="1.5"/><path d="M12 16v4M8 20h8"/></svg>
      Proyectar en el aula</button>
  </section>

  <section class="panel">
    <div class="botonera" style="justify-content:space-between">
      <h2>Alumnado</h2>
      <div class="leyenda">
        <span>Sin empezar <b>{students.length - nRecv - nProg}</b></span>
        <span>Respondiendo <b>{nProg}</b></span>
        <span>Terminado <b>{nRecv}</b></span>
      </div>
    </div>
    <ul class="avatares">
      {#each students as s (s.num)}
        {@const fin = live.received.includes(s.num)}
        {@const prog = fin ? undefined : live.progress[s.num]}
        {@const estado = fin ? 'Terminado' : prog ? `Respondiendo · ${prog.done}/${prog.total}` : 'Sin empezar'}
        <li class="avatar" class:fin class:curso={!!prog} aria-label={`${nombreCorto(s.nombre)}, número ${s.num}: ${estado}`}>
          <span class="figura">
            <AvatarAlumno num={s.num} estado={fin ? 'fin' : prog ? 'curso' : 'espera'} progreso={prog ? prog.done / Math.max(1, prog.total) : 0} />
            <span class="num mono">{s.num}</span>
          </span>
          <span class="nombre">{nombreCorto(s.nombre)}</span>
          <span class="estado">{fin ? '✓ Terminado' : prog ? `${prog.done}/${prog.total}` : 'Sin empezar'}</span>
        </li>
      {/each}
    </ul>
  </section>

  <div class="botonera" style="border-top:1px solid var(--linea);padding-top:20px;justify-content:space-between">
    <span class="muted">Mantén esta pantalla abierta mientras el grupo hace el test.</span>
    <button type="button" class="btn fuerte" onclick={finish}>Cerrar la sesión</button>
  </div>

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
  .cabecera { display: flex; align-items: flex-end; gap: 16px 20px; flex-wrap: wrap; }
  .abierta { display: inline-flex; align-items: center; gap: 12px; font-size: 20px; font-weight: 700; color: var(--marino); background: var(--lima); padding: 8px 24px 8px 18px; border-radius: 999px; animation: brillo 2s ease-in-out infinite; }
  .abierta i { width: 14px; height: 14px; border-radius: 50%; background: #1F6B3A; animation: latido 1.2s ease-in-out infinite; }
  .abierta.reconectando { background: var(--ambar-fondo); color: var(--ambar-osc); animation: none; }
  .abierta.reconectando i { background: var(--ambar); }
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

  .leyenda { display: flex; gap: 16px; flex-wrap: wrap; font-size: 14px; color: var(--gris-2); }
  .leyenda b { color: var(--tinta); }

  .avatares { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fill, minmax(128px, 1fr)); gap: 12px; }
  .avatar { background: #FFF; border: 2px solid var(--linea); border-radius: 16px; padding: 14px 8px 10px; display: flex; flex-direction: column; align-items: center; gap: 6px; text-align: center; transition: border-color .3s, background .3s; }
  .figura { position: relative; width: 88px; height: 92px; }
  .num { position: absolute; top: -10px; left: -16px; min-width: 38px; height: 38px; padding: 0 8px; border-radius: 19px; background: var(--marino); color: #FFF; font-size: 20px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 2px 6px rgba(28,42,80,.25); }
  .nombre { font-size: 16px; font-weight: 500; line-height: 1.2; max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
  .estado { font-size: 12px; color: var(--gris-2); }
  .avatar.curso { background: #FFF8DC; border-color: #F2D56B; }
  .avatar.curso .estado { color: #7A5B00; font-weight: 500; }
  .avatar.fin { background: var(--hoja-fondo); border-color: #9BD3AE; }
  .avatar.fin .estado { color: var(--hoja-osc); font-weight: 500; }

  .proyeccion { position: fixed; inset: 0; background: var(--marino); color: #FFF; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 28px; z-index: 30; padding: 24px; }
  .proyeccion .tres-pasos { flex: 0 1 auto; width: min(1200px, 100%); }
  .grande-p .que { font-size: clamp(20px, 2.4vw, 32px); }
  .grande-p .n { width: 56px; height: 56px; font-size: 28px; }
  .grande-p .grande { font-size: clamp(56px, 6.5vw, 120px); padding: 18px 30px; }
  .grande-p .lista { width: min(38vh, 22vw); height: min(38vh, 22vw); font-size: min(22vh, 13vw); border-width: 6px; border-radius: 28px; }
  .grande-qr { width: min(38vh, 26vw); height: min(38vh, 26vw); padding: 12px; }
  @media (max-width: 720px) { .tres-pasos { grid-template-columns: 1fr; } }
  @media (prefers-reduced-motion: reduce) { .abierta, .abierta i { animation: none; } .avatar { transition: none; } }
</style>
