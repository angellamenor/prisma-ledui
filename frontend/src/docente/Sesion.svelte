<script lang="ts">
  import { db, type Group } from '../lib/db';
  import { showCode } from '../lib/crypto';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, closeSession } from './session.svelte';

  let { pack: _pack }: { pack: FullPack } = $props();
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
  const appUrl = location.host;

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
    <span class="muted">{group?.name ?? ''} · {live.session.stage}</span>
    <div class="botonera">
      <h1>Test en directo</h1>
      {#if live.online}<span class="chip ok">● Sesión abierta</span>{:else}<span class="chip revisar">Reconectando…</span>{/if}
    </div>
  </div>

  {#if live.lastError}<div class="aviso revisar">{live.lastError}</div>{/if}

  <div class="dos">
    <section class="codigo">
      <span>El alumnado abre <strong>{appUrl}</strong> en su dispositivo e introduce este código y su número de lista</span>
      <span class="mono grande">{showCode(live.session.room)}</span>
      <div class="botonera">
        <button type="button" class="btn" style="background:#FFF;color:var(--noche)" onclick={() => (projecting = true)}>Proyectar en el aula</button>
        <button type="button" class="btn" style="background:transparent;color:#FFF;border-color:#6F86B8" onclick={() => navigator.clipboard?.writeText(live.session!.room)}>Copiar código</button>
      </div>
    </section>
    <section class="progreso">
      <span class="muted">Respuestas recibidas</span>
      <span class="cifra">{nRecv} <small>de {students.length}</small></span>
      <span class="barra" role="img" aria-label={`${nRecv} recibidas, ${nProg} en curso`}>
        <span style:width={`${pct(nRecv)}%`} style:background="var(--hoja)"></span><span style:width={`${pct(nProg)}%`} style:background="#8C9BE6"></span>
      </span>
      <span class="muted">Recibidas {nRecv} · En curso {nProg} · Sin empezar {students.length - nRecv - nProg}</span>
    </section>
  </div>

  <section class="panel">
    <div class="botonera" style="justify-content:space-between"><h2>Alumnado</h2><span class="muted">Los nombres solo se ven en tu equipo</span></div>
    <div class="lista">
      {#each students as s (s.num)}
        <div class="alu" class:recibido={live.received.includes(s.num)}>
          <span class="mono muted">{String(s.num).padStart(2, '0')}</span>
          <span style="flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">{s.nombre}</span>
          {#if live.received.includes(s.num)}<strong style="color:var(--hoja-osc);font-size:13px">✓ Recibido</strong>
          {:else if live.progress[s.num]}<strong style="color:#2A3FA8;font-size:13px">En curso · {live.progress[s.num]!.done}/{live.progress[s.num]!.total}</strong>
          {:else}<span class="muted" style="font-size:13px">Sin empezar</span>{/if}
        </div>
      {/each}
    </div>
  </section>

  <div class="botonera" style="border-top:1px solid var(--linea);padding-top:20px">
    <span class="muted" style="flex:1 1 320px">Mantén esta pantalla abierta mientras el grupo hace el test. Si alguien pierde la conexión, su dispositivo guarda las respuestas y las envía al volver.</span>
    <button type="button" class="btn fuerte" onclick={finish}>Cerrar la sesión</button>
  </div>

  {#if projecting}
    <div class="proyeccion" role="dialog" aria-modal="true" aria-label="Código para proyectar">
      <span>Abre <strong>{appUrl}</strong> y escribe</span>
      <span class="mono">{showCode(live.session.room)}</span>
      <span>y tu número de lista</span>
      <button type="button" class="btn secundario" onclick={() => (projecting = false)}>Cerrar</button>
    </div>
  {/if}
{/if}

<style>
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px; }
  .codigo { background: var(--noche); color: #FFF; border-radius: 18px; padding: 26px 28px; display: flex; flex-direction: column; gap: 14px; }
  .codigo > span:first-child { color: #C8D2EA; font-size: 15px; }
  .grande { font-size: clamp(36px, 6vw, 56px); letter-spacing: .06em; line-height: 1; }
  .progreso { border: 1px solid var(--linea); border-radius: 18px; padding: 26px 28px; display: flex; flex-direction: column; gap: 12px; justify-content: center; }
  .cifra { font-size: 52px; font-weight: 700; color: var(--noche); line-height: 1; }
  .cifra small { font-size: 22px; color: var(--gris-2); font-weight: 400; }
  .barra { display: flex; height: 10px; border-radius: 5px; background: #EEF0F6; overflow: hidden; }
  .lista { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 10px; }
  .alu { display: flex; gap: 10px; align-items: center; background: #FFF; border: 1px solid var(--linea); border-radius: 10px; padding: 10px 12px; font-size: 15px; }
  .alu.recibido { border-color: #9BD3AE; }
  .proyeccion { position: fixed; inset: 0; background: var(--noche); color: #FFF; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 24px; font-size: clamp(22px, 3vw, 36px); z-index: 10; text-align: center; padding: 24px; }
  .proyeccion .mono { font-size: clamp(56px, 12vw, 160px); letter-spacing: .08em; }
</style>
