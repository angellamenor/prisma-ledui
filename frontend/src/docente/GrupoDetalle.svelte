<script lang="ts">
  import { db, type Group, type SessionLog } from '../lib/db';
  import { fechaCorta, hora } from '../lib/nombres';
  import { alumnadoConPrueba, groupProfiles, planGate } from './profiles';
  import type { FullPack } from '../lib/content';
  import { live, openSession, recogerPendientes } from './session.svelte';
  import Aula, { type EstadoFicha } from './Aula.svelte';
  import PanelVoz from './PanelVoz.svelte';
  import Iconos from './Iconos.svelte';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let status = $state<Record<number, { test: boolean; obs: boolean; papel: boolean }>>({});
  let history = $state<SessionLog[]>([]);
  let orientar = $state(new Set<number>());
  let niveles = $state<Record<number, Record<number, number>>>({});
  // Vista del grupo: el aula (fichas colocadas como en clase) o la lista


  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    const s: Record<number, { test: boolean; obs: boolean; papel: boolean }> = {};
    for (const st of group?.students ?? []) {
      const r = await db.result(id, st.num);
      s[st.num] = { test: !!r, papel: r?.origen === 'papel', obs: !!(await db.observation(id, st.num)) };
    }
    status = s;
    history = await db.history(id);
    // Registra los niveles del momento actual y evalúa la regla "valorar con orientación"
    if (group) {
      const perfiles = await groupProfiles(pack, group);
      orientar = new Set(perfiles.filter(r => r.orientacion.activa).map(r => r.student.num));
      niveles = Object.fromEntries(perfiles.filter(r => r.profile && r.hasObs).map(r => [r.student.num, { ...r.profile!.adjusted }]));
    }
  }
  // Al entrar, recoge del buzón lo que el alumnado haya enviado con la sesión ya cerrada
  load().then(() => recogerPendientes(id)).then(load).catch(() => {});
  // Con la sesión abierta, cada test que llega actualiza la ficha
  $effect(() => { if (live.session?.groupId === id && live.received.length) void load(); });
  let errorVoz = $state('');
  // Recién creado: una página con los tres pasos antes de ver el aula
  let inicio = $state((() => { try { return sessionStorage.getItem('prisma.grupoNuevo') === id; } catch { return false; } })());
  function cerrarInicio() { inicio = false; try { sessionStorage.removeItem('prisma.grupoNuevo'); } catch { /* sin almacenamiento */ } }

  const withTest = $derived(group ? alumnadoConPrueba(pack, group) : []);
  const sessionHere = $derived(live.session?.groupId === id);
  // El perfil parte de la observación del docente; el test del alumnado la complementa
  const withData = $derived(Object.values(status).filter(x => x.obs).length);
  const obsHechas = $derived(withData);
  const testsHechos = $derived(Object.values(status).filter(x => x.test).length);
  const siguienteObs = $derived(group?.students.find(st => !status[st.num]?.obs)?.num ?? null);
  const gate = $derived(planGate(group?.students.length ?? 0, obsHechas));
  const todasObs = $derived(!!group && group.students.length > 0 && obsHechas === group.students.length);
  const vozCompleta = $derived(!!group && testsHechos >= group.students.length);
  const fichas = $derived(Object.fromEntries((group?.students ?? []).map(st => {
    const test = !!status[st.num]?.test || (sessionHere && live.received.includes(st.num));
    const prog = live.progress[st.num];
    return [st.num, {
      obs: !!status[st.num]?.obs, test, papel: !!status[st.num]?.papel, niveles: niveles[st.num] ?? null,
      voz: sessionHere && !test ? (prog ? 'habla' : 'espera') : null,
      progreso: prog ? prog.done / Math.max(1, prog.total) : 0,
      hechas: prog ? `${prog.done}/${prog.total}` : undefined,
      orientar: orientar.has(st.num),
    } satisfies EstadoFicha];
  })) as Record<number, EstadoFicha>);
  const aAtender = $derived(Object.values(fichas).filter(f => f.obs && f.niveles && Math.max(...Object.values(f.niveles)) >= 3).length);
  const durMin = (e: SessionLog) => e.closedAt ? Math.max(1, Math.round((+new Date(e.closedAt) - +new Date(e.openedAt)) / 60000)) : null;

  async function darVoz() {
    if (!group || sessionHere) return;
    if (live.session && !confirm('Hay otra sesión del test abierta. Se cerrará para abrir esta. ¿Continuar?')) return;
    errorVoz = '';
    try { await openSession($state.snapshot(group), pack.version); }
    catch (e) { errorVoz = (e as Error).message; }
  }
</script>

{#if group === undefined}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else if inicio}
  <section class="inicio-grupo">
    <a href="#/">← Mis grupos</a>
    <h1>{group.name} está listo</h1>
    <p class="muted">Tres pasos, en este orden. Los tienes siempre arriba a la derecha del grupo.</p>
    <ol class="tres">
      <li style:--c="var(--azul-jccm)"><span class="paso-n">1</span><Iconos tipo="ojo" size={40} />
        <b>Observación docente</b><span>Marca lo que observas en el aula de cada alumno. Unos 3 minutos por alumno.</span></li>
      {#if withTest.length}
        <li style:--c="var(--naranja)"><span class="paso-n">2</span><Iconos tipo="voz" size={40} />
          <b>Voz del alumnado</b><span>Cuando termines las observaciones, cada alumno responde un test breve desde un dispositivo o en papel (12–15 min).</span></li>
      {/if}
      <li style:--c="var(--marino)"><span class="paso-n">{withTest.length ? 3 : 2}</span><Iconos tipo="plan" size={40} />
        <b>Plan de clase</b><span>Las medidas para toda la clase y tu asistente de Copilot para adaptar y crear materiales.</span></li>
    </ol>
    <div class="botonera">
      <a class="btn fuerte" href={`#/observacion/${id}/${group.students[0]?.num ?? 1}`} onclick={cerrarInicio}>Empezar: 1. Observación docente →</a>
      <button type="button" class="btn secundario" onclick={cerrarInicio}>Ver el grupo</button>
    </div>
  </section>
{:else}
  <div class="cab-grupo">
    <div>
      <a href="#/">← Mis grupos</a>
      <h1>{group.name}</h1>
      <span class="muted">{pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage} · {group.students.length} alumnos</span>
    </div>
    <div class="botones-grupo">
      {#if siguienteObs}
        <a class="boton-grupo activo" style:--c="var(--azul-jccm)" href={`#/observacion/${id}/${siguienteObs}`}>
          <span class="paso-n">1</span><Iconos tipo="ojo" size={22} /><span><b>Observación docente</b><small>{obsHechas} de {group.students.length} · sigue por el nº {siguienteObs}</small></span></a>
      {:else}
        <span class="boton-grupo hecho" style:--c="#2E9D52"><span class="paso-n">✓</span><Iconos tipo="ojo" size={22} /><span><b>Observación completa</b><small>{obsHechas} de {group.students.length}</small></span></span>
      {/if}
      {#if withTest.length}
        <span class="tip" data-tip={todasObs ? null : 'Primero haz la observación docente de todo el alumnado (paso 1)'}>
          <button type="button" class="boton-grupo" class:activo={todasObs && !vozCompleta} style:--c="var(--naranja)" aria-disabled={!todasObs} aria-pressed={sessionHere}
            onclick={() => { if (todasObs) void darVoz(); }}>
            <span class="paso-n">{vozCompleta ? '✓' : '2'}</span><Iconos tipo="voz" size={22} /><span><b>{sessionHere ? 'Voz en curso' : 'Dar voz al alumnado'}</b><small>{testsHechos} de {group.students.length}</small></span></button>
        </span>
      {/if}
      <span class="tip" data-tip={gate.open ? null : 'Disponible cuando hayas hecho la observación docente de todo el alumnado (paso 1)'}>
        {#if gate.open}
          <a class="boton-grupo" class:activo={vozCompleta || !withTest.length} style:--c="var(--marino)" href={`#/plan/${id}`}>
            <span class="paso-n">3</span><Iconos tipo="plan" size={22} /><span><b>Plan de clase</b><small>medidas y asistente de Copilot</small></span></a>
        {:else}
          <span class="boton-grupo" style:--c="var(--marino)" aria-disabled="true" role="link">
            <span class="paso-n">3</span><Iconos tipo="plan" size={22} /><span><b>Plan de clase</b><small>tras la observación</small></span></span>
        {/if}
      </span>
    </div>
  </div>

  {#if errorVoz}<div class="aviso error">{errorVoz}</div>{/if}
  {#if sessionHere}<PanelVoz {group} onclose={load} />{/if}

  <div class="resumen">
    <span class="dato"><span class="ic obs"><Iconos tipo="ojo" size={15} /></span> Tu observación <b>{obsHechas}/{group.students.length}</b></span>
    {#if withTest.length}<span class="dato"><span class="ic voz"><Iconos tipo="voz" size={15} /></span> Voz del alumnado <b>{testsHechos}/{group.students.length}</b></span>{/if}
    <span class="dato"><span class="ic atn">●</span> A ayudar <b>{aAtender}</b></span>
  </div>

  <Aula {group} estado={fichas} />

  <details class="historial">
    <summary><h2>Historial del test en el aula</h2><span class="muted">{history.length === 0 ? 'ninguna todavía' : history.length === 1 ? '1 sesión' : `${history.length} sesiones`}</span></summary>
    {#if history.length === 0}
      <p class="muted" style="margin:0">Aún no se ha hecho el test en el aula con este grupo.</p>
    {:else}
      <div class="scroll-x">
        <table class="tabla">
          <thead><tr><th>Fecha</th><th>Apertura</th><th>Cierre</th><th>Duración</th><th>Pruebas recibidas</th></tr></thead>
          <tbody>
            {#each history as e (e.openedAt)}
              <tr>
                <td>{fechaCorta(e.openedAt)}</td>
                <td class="mono">{hora(e.openedAt)}</td>
                <td>{#if e.closedAt}<span class="mono">{hora(e.closedAt)}</span>{#if fechaCorta(e.closedAt) !== fechaCorta(e.openedAt)} <span class="muted">({fechaCorta(e.closedAt)})</span>{/if}
                  {:else if live.session?.openedAt === e.openedAt}<span class="chip ok">● Abierta</span>{:else}<span class="muted">—</span>{/if}</td>
                <td>{durMin(e) !== null ? `${durMin(e)} min` : '—'}</td>
                <td>{e.nums.length} de {e.expected}</td>
              </tr>
            {/each}
          </tbody>
        </table>
      </div>
    {/if}
  </details>


{/if}

<style>
  .cab-grupo { display: flex; align-items: flex-end; justify-content: space-between; gap: 12px 20px; flex-wrap: wrap; }
  .botones-grupo { display: flex; gap: 10px; flex-wrap: wrap; }
  .boton-grupo { display: inline-flex; align-items: center; gap: 10px; padding: 7px 16px 7px 12px; border-radius: 999px; border: 2px solid var(--c); background: #FFF; color: var(--c);
    font: inherit; text-decoration: none; cursor: pointer; box-shadow: 0 3px 10px rgba(28,42,80,.08); }
  .boton-grupo span { display: flex; flex-direction: column; line-height: 1.15; text-align: left; color: var(--marino); }
  .boton-grupo b { font-size: 14.5px; font-weight: 700; }
  .boton-grupo small { font-size: 11.5px; color: var(--gris-2); }
  .boton-grupo:hover:not(:disabled) { background: #F7F8FC; }
  .boton-grupo[aria-pressed="true"] { background: var(--c); color: #FFF; }
  .boton-grupo[aria-pressed="true"] span, .boton-grupo[aria-pressed="true"] small { color: #FFF; }
  .boton-grupo:disabled { border-color: #D5D9E8; color: #A9B0C6; cursor: not-allowed; box-shadow: none; }
  .boton-grupo:disabled span, .boton-grupo:disabled small { color: #A9B0C6; }
  .boton-grupo.hecho { cursor: default; box-shadow: none; }
  .boton-grupo { padding: 9px 20px 9px 9px; }
  .boton-grupo b { font-size: 16px; }
  .paso-n { width: 30px; height: 30px; border-radius: 50%; background: var(--c); color: #FFF !important; display: inline-flex !important; align-items: center; justify-content: center; font-weight: 700; font-size: 15px; flex-shrink: 0; }
  .boton-grupo[aria-disabled="true"] { border-color: #D5D9E8; color: #A9B0C6; cursor: not-allowed; box-shadow: none; }
  .boton-grupo[aria-disabled="true"] span, .boton-grupo[aria-disabled="true"] small { color: #A9B0C6; }
  .boton-grupo[aria-disabled="true"] .paso-n { background: #C6CBDB; }
  /* El paso que toca ahora llama la atención */
  .boton-grupo.activo { background: var(--c); color: #FFF; animation: llama 2.2s ease-in-out infinite; }
  .boton-grupo.activo span, .boton-grupo.activo small { color: #FFF; }
  .boton-grupo.activo .paso-n { background: #FFF; color: var(--c) !important; }
  @keyframes llama { 0%, 100% { box-shadow: 0 4px 14px rgba(28,42,80,.18), 0 0 0 0 color-mix(in srgb, var(--c) 45%, transparent); } 50% { box-shadow: 0 4px 14px rgba(28,42,80,.18), 0 0 0 8px color-mix(in srgb, var(--c) 0%, transparent); } }
  @media (prefers-reduced-motion: reduce) { .boton-grupo.activo { animation: none; } }
  .tip { position: relative; display: inline-flex; }
  .inicio-grupo { display: flex; flex-direction: column; gap: 14px; }
  .inicio-grupo h1 { margin: 4px 0 0; }
  .tres { list-style: none; margin: 10px 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; }
  .tres li { position: relative; display: flex; flex-direction: column; align-items: flex-start; gap: 10px; padding: 26px 22px 22px; border-radius: 18px; background: color-mix(in srgb, var(--c) 8%, #FFF); border: 2px solid var(--c); color: var(--c); }
  .tres li .paso-n { position: absolute; top: -16px; left: 18px; width: 36px; height: 36px; font-size: 18px; box-shadow: 0 3px 10px rgba(28,42,80,.2); }
  .tres b { font-size: 20px; color: var(--marino); }
  .tres li > span:last-child { font-size: 15px; line-height: 1.5; color: var(--tinta); }
  .tip[data-tip]:hover::after, .tip[data-tip]:focus-within::after { content: attr(data-tip); position: absolute; top: calc(100% + 8px); right: 0; z-index: 8; width: 250px; padding: 10px 12px; border-radius: 10px;
    background: var(--marino); color: #FFF; font-size: 13.5px; line-height: 1.4; box-shadow: 0 10px 24px rgba(28,42,80,.25); }
  .resumen { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; font-size: 14px; color: var(--gris); }
  .resumen .ic { display: inline-flex; vertical-align: -3px; }
  .ic.obs { color: var(--azul-jccm); } .ic.voz { color: var(--naranja); } .ic.atn { color: #E0A21B; }
  .historial { background: var(--panel); border-radius: 14px; padding: 16px 24px; }
  .historial summary { cursor: pointer; display: flex; align-items: baseline; gap: 12px; list-style: none; }
  .historial summary::-webkit-details-marker { display: none; }
  .historial summary::before { content: '▸'; color: var(--azul); transition: transform .15s; display: inline-block; }
  .historial[open] summary::before { transform: rotate(90deg); }
  .historial[open] summary { margin-bottom: 14px; }
  .historial h2 { font-size: 22px; }
</style>
