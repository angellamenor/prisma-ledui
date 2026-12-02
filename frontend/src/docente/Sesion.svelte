<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { showCode } from '../lib/crypto';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';
  import QRCode from 'qrcode';
  import { nombreCorto } from '../lib/nombres';

  let { pack }: { pack: FullPack } = $props();
  let group = $state<Group | null>(null);
  let projecting = $state(false);

  $effect(() => {
    const gid = live.session?.groupId;
    if (gid) db.groups().then(gs => (group = gs.find(g => g.id === gid) ?? null));
  });

  const students = $derived(group?.students.filter(s => s.modality === 'full') ?? []);
  const nRecv = $derived(students.filter(s => live.received.includes(s.num)).length);
  const nProg = $derived(students.filter(s => !live.received.includes(s.num) && live.progress[s.num]).length);
  const pct = (n: number) => (students.length ? (n / students.length) * 100 : 0);
  const joinUrl = $derived(live.session ? `${location.origin}/#/unirse/${live.session.room}` : '');
  let qr = $state('');
  $effect(() => {
    if (joinUrl) QRCode.toString(joinUrl, { type: 'svg', margin: 1, errorCorrectionLevel: 'M', color: { dark: '#252B54', light: '#FFFFFF' } }).then(s => (qr = s));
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
  <div class="aviso">No hay ninguna sesión del test abierta. Ábrela desde la página de un grupo.</div>
  <div><a class="btn primario" href="#/">Mis grupos</a></div>
{:else}
  <div>
    <span class="muted">{group?.name ?? ''} · {pack.stages.find(s => s.code === live.session!.stage)?.name ?? live.session.stage}</span>
    <div class="botonera">
      <h1>Test en directo</h1>
      {#if live.online}<span class="chip ok">● Sesión abierta</span>{:else}<span class="chip revisar">Reconectando…</span>{/if}
      <span class="contador" role="status" aria-label={`${nRecv} de ${students.length} han terminado`}>
        <span class="mini-barra" aria-hidden="true"><span style:width={`${pct(nRecv)}%`}></span></span>
        <span><strong>{nRecv}</strong>/{students.length} han terminado</span>
      </span>
    </div>
  </div>

  {#if live.lastError}<div class="aviso revisar">{live.lastError}</div>{/if}

  <section class="codigo">
    <div class="qr" aria-label="Código QR para unirse al test" role="img">{@html qr}</div>
    <div class="texto">
      <span class="indica">Escanead el QR o escribid el código, y después vuestro número de lista</span>
      <span class="mono grande">{showCode(live.session.room)}</span>
    </div>
    <div class="acciones">
      <button type="button" class="btn" style="background:#FFF;color:var(--noche)" onclick={() => (projecting = true)}>Proyectar en el aula</button>
      <button type="button" class="btn" style="background:transparent;color:#FFF;border-color:#6F86B8" onclick={() => navigator.clipboard?.writeText(live.session!.room)}>Copiar código</button>
    </div>
  </section>

  <section class="panel">
    <div class="botonera" style="justify-content:space-between">
      <h2>Alumnado</h2>
      <div class="leyenda">
        <span><i class="punto"></i>Sin empezar {students.length - nRecv - nProg}</span>
        <span><i class="punto curso"></i>Respondiendo {nProg}</span>
        <span><i class="punto fin"></i>Terminado {nRecv}</span>
      </div>
    </div>
    <ul class="avatares">
      {#each students as s (s.num)}
        {@const fin = live.received.includes(s.num)}
        {@const prog = fin ? undefined : live.progress[s.num]}
        {@const estado = fin ? 'Terminado' : prog ? `Respondiendo · ${prog.done}/${prog.total}` : 'Sin empezar'}
        <li class="avatar" class:fin class:curso={!!prog} aria-label={`${nombreCorto(s.nombre)}, número ${s.num}: ${estado}`}>
          <span class="figura">
            <svg viewBox="0 0 64 64" aria-hidden="true">
              {#if prog}
                <circle class="anillo-fondo" cx="32" cy="32" r="30" />
                <circle class="anillo" cx="32" cy="32" r="30" pathLength="100" stroke-dasharray={`${(prog.done / Math.max(1, prog.total)) * 100} 100`} />
              {/if}
              <circle class="cara" cx="32" cy="32" r="26" />
              <circle class="silueta" cx="32" cy="25" r="9" />
              <path class="silueta" d="M15 50c2.5-9 9.5-13.5 17-13.5S46.5 41 49 50a26 26 0 0 1-34 0Z" />
            </svg>
            <span class="num mono">{s.num}</span>
            {#if fin}<span class="check" aria-hidden="true">✓</span>{/if}
          </span>
          <span class="nombre">{nombreCorto(s.nombre)}</span>
          <span class="estado">{fin ? 'Terminado' : prog ? `${prog.done}/${prog.total}` : 'Sin empezar'}</span>
        </li>
      {/each}
    </ul>
    <span class="muted" style="font-size:13px">Se muestran el nombre y las iniciales de los apellidos para que se pueda proyectar sin problema. Los nombres solo están en tu equipo.</span>
  </section>

  <div class="botonera" style="border-top:1px solid var(--linea);padding-top:20px">
    <span class="muted" style="flex:1 1 320px">Mantén esta pantalla abierta mientras el grupo hace el test. Si alguien pierde la conexión, su dispositivo guarda las respuestas y las envía al volver.</span>
    <button type="button" class="btn fuerte" onclick={finish}>Cerrar la sesión</button>
  </div>

  {#if projecting}
    <div class="proyeccion" role="dialog" aria-modal="true" aria-label="Código para proyectar">
      <span>Escanea el código con tu tableta</span>
      <div class="qr grande-qr">{@html qr}</div>
      <span>o escribe <span class="mono" style="letter-spacing:.06em">{showCode(live.session.room)}</span> y tu número de lista</span>
      <button type="button" class="btn secundario" onclick={() => (projecting = false)}>Cerrar</button>
    </div>
  {/if}
{/if}

<style>
  .contador { display: inline-flex; align-items: center; gap: 8px; font-size: 13px; color: var(--gris-2); padding: 4px 10px; border-radius: 999px; background: #F6F7FB; border: 1px solid var(--linea); }
  .contador strong { color: var(--tinta); }
  .mini-barra { width: 56px; height: 6px; border-radius: 3px; background: #E2E5EF; overflow: hidden; display: inline-flex; }
  .mini-barra span { background: var(--hoja); }

  .codigo { background: var(--noche); color: #FFF; border-radius: 18px; padding: 18px 22px; display: flex; gap: 22px; align-items: center; flex-wrap: wrap; }
  .qr { background: #FFF; padding: 7px; border-radius: 10px; width: 124px; height: 124px; flex-shrink: 0; }
  .qr :global(svg) { width: 100%; height: 100%; display: block; }
  .texto { flex: 1 1 260px; display: flex; flex-direction: column; gap: 8px; min-width: 0; }
  .indica { color: #C8D2EA; font-size: 14px; }
  .grande { font-size: clamp(30px, 4vw, 44px); letter-spacing: .06em; line-height: 1.1; white-space: nowrap; }
  .acciones { display: flex; flex-direction: column; gap: 10px; }
  .acciones .btn { min-height: 42px; }
  .grande-qr { width: min(52vh, 80vw); height: min(52vh, 80vw); padding: 14px; }

  .leyenda { display: flex; gap: 14px; flex-wrap: wrap; font-size: 13px; color: var(--gris-2); }
  .leyenda span { display: inline-flex; align-items: center; gap: 6px; }
  .punto { width: 10px; height: 10px; border-radius: 50%; background: #C3C7D6; display: inline-block; }
  .punto.curso { background: var(--azul); }
  .punto.fin { background: var(--hoja); }

  .avatares { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fill, minmax(108px, 1fr)); gap: 12px; }
  .avatar { background: #FFF; border: 1px solid var(--linea); border-radius: 14px; padding: 12px 8px 10px; display: flex; flex-direction: column; align-items: center; gap: 4px; text-align: center; transition: border-color .3s, background .3s; }
  .figura { position: relative; width: 60px; height: 60px; }
  .figura svg { width: 100%; height: 100%; display: block; }
  .cara { fill: #EEF0F5; transition: fill .3s; }
  .silueta { fill: #B9BECF; transition: fill .3s; }
  .anillo-fondo { fill: none; stroke: #DCE1F7; stroke-width: 4; }
  .anillo { fill: none; stroke: var(--azul); stroke-width: 4; stroke-linecap: round; transform: rotate(-90deg); transform-origin: 32px 32px; transition: stroke-dasharray .4s; }
  .num { position: absolute; top: -4px; left: -6px; min-width: 22px; height: 22px; padding: 0 5px; border-radius: 11px; background: #FFF; border: 1px solid var(--linea); font-size: 12px; display: inline-flex; align-items: center; justify-content: center; color: var(--gris-2); }
  .check { position: absolute; bottom: -2px; right: -4px; width: 22px; height: 22px; border-radius: 50%; background: var(--hoja); color: #FFF; font-size: 13px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; border: 2px solid #FFF; }
  .nombre { font-size: 14px; font-weight: 500; line-height: 1.2; max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
  .estado { font-size: 12px; color: var(--gris-2); }
  .avatar.curso .cara { fill: var(--bruma); }
  .avatar.curso .silueta { fill: var(--azul); }
  .avatar.curso .estado { color: #2A3FA8; font-weight: 500; }
  .avatar.fin { background: var(--hoja-fondo); border-color: #9BD3AE; }
  .avatar.fin .cara { fill: #CBE8D4; }
  .avatar.fin .silueta { fill: var(--hoja); }
  .avatar.fin .estado { color: var(--hoja-osc); font-weight: 500; }
  @media (prefers-reduced-motion: reduce) { .avatar, .cara, .silueta, .anillo { transition: none; } }

  .proyeccion { position: fixed; inset: 0; background: var(--noche); color: #FFF; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 18px; font-size: clamp(22px, 3vw, 36px); z-index: 10; text-align: center; padding: 24px; }
</style>
