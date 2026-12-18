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
  let revisar = $state(new Set<number>());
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
      revisar = new Set(perfiles.filter(r => r.hasObs && r.profile?.review.length).map(r => r.student.num));
      niveles = Object.fromEntries(perfiles.filter(r => r.profile && r.hasObs).map(r => [r.student.num, { ...r.profile!.adjusted }]));
    }
  }
  // Al entrar, recoge del buzón lo que el alumnado haya enviado con la sesión ya cerrada
  load().then(() => recogerPendientes(id)).then(load).catch(() => {});
  // Con la sesión abierta, cada test que llega actualiza la ficha
  $effect(() => { if (live.session?.groupId === id && live.received.length) void load(); });
  let errorVoz = $state('');
  // Recién creado: visita guiada por los tres pasos de arriba (1 → 2 → 3)
  let guia = $state<number | null>((() => { try { return sessionStorage.getItem('prisma.grupoNuevo') === id ? 0 : null; } catch { return null; } })());
  function cerrarGuia() { guia = null; try { sessionStorage.removeItem('prisma.grupoNuevo'); } catch { /* sin almacenamiento */ } }
  const GUIA = [
    { t: '1 · Observación docente', d: 'Empieza aquí. Marca lo que observas en el aula de cada alumno: unos 3 minutos por alumno.' },
    { t: '2 · Voz del alumnado', d: 'Cuando termines las observaciones, se activa: cada alumno responde un test breve desde un dispositivo o en papel.' },
    { t: '3 · Plan de clase', d: 'Con las observaciones hechas, tienes las medidas para toda la clase y tu plan para el agente de Copilot.' },
  ];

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
      revisar: revisar.has(st.num),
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
{:else}
  <div class="cab-grupo">
    <div>
      <a href="#/">← Mis grupos</a>
      <h1>{group.name}</h1>
      <span class="muted">{pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage} · {group.students.length} alumnos</span>
    </div>
    <!-- Tres pasos: lo que se puede pulsar va en color sólido; lo que aún no, gris y con candado.
         El paso que toca ahora, además, late. -->
    {#if guia !== null}<div class="velo" aria-hidden="true"></div>{/if}
    <div class="botones-grupo" class:guiando={guia !== null}>
      <span class="paso-wrap" class:foco={guia === 0}>
      {#if siguienteObs}
        <a class="boton-grupo puede activo" style:--c="var(--azul-jccm)" href={`#/observacion/${id}/${siguienteObs}`}>
          <span class="paso-n">1</span><Iconos tipo="ojo" size={22} /><span><b>Observación docente</b><small>{obsHechas} de {group.students.length} · sigue por el nº {siguienteObs}</small></span></a>
      {:else}
        <span class="boton-grupo hecho" style:--c="#2E9D52"><span class="paso-n">✓</span><Iconos tipo="ojo" size={22} /><span><b>Observación docente</b><small>hecha · {obsHechas} de {group.students.length}</small></span></span>
      {/if}
      {#if guia === 0}{@render burbuja(0)}{/if}
      </span>
      {#if withTest.length}
        <span class="tip paso-wrap" class:foco={guia === 1} data-tip={todasObs || guia !== null ? null : 'Se activa al terminar la observación docente de todo el alumnado'}>
          <button type="button" class="boton-grupo" class:puede={todasObs} class:activo={todasObs && !vozCompleta && !sessionHere} style:--c="var(--naranja)"
            aria-disabled={!todasObs} aria-pressed={sessionHere} onclick={() => { if (todasObs) void darVoz(); }}>
            <span class="paso-n">{!todasObs ? '🔒' : vozCompleta ? '✓' : '2'}</span><Iconos tipo="voz" size={22} /><span><b>Voz del alumnado</b><small>{sessionHere ? 'en curso · ' : ''}{testsHechos} de {group.students.length}</small></span></button>
          {#if guia === 1}{@render burbuja(1)}{/if}
        </span>
      {/if}
      <span class="tip paso-wrap" class:foco={guia === (withTest.length ? 2 : 1)} data-tip={gate.open || guia !== null ? null : 'Se activa al terminar la observación docente de todo el alumnado'}>
        {#if gate.open}
          <a class="boton-grupo puede" class:activo={vozCompleta || !withTest.length} style:--c="var(--marino)" href={`#/plan/${id}`}>
            <span class="paso-n">{withTest.length ? 3 : 2}</span><Iconos tipo="plan" size={22} /><span><b>Plan de clase</b><small>medidas y agente de Copilot</small></span></a>
        {:else}
          <span class="boton-grupo" style:--c="var(--marino)" aria-disabled="true" role="link">
            <span class="paso-n">🔒</span><Iconos tipo="plan" size={22} /><span><b>Plan de clase</b><small>tras la observación</small></span></span>
        {/if}
        {#if guia === (withTest.length ? 2 : 1)}{@render burbuja(2)}{/if}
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

{#snippet burbuja(k: number)}
  {@const ultimo = k === 2}
  <div class="burbuja" class:izq={k === 0} role="dialog" aria-label="Visita guiada">
    <b>{GUIA[k]!.t}</b>
    <p>{GUIA[k]!.d}</p>
    <div class="acc-guia">
      <span class="muted">{k + 1} de 3</span>
      <button type="button" class="btn peq secundario" onclick={cerrarGuia}>Saltar</button>
      <button type="button" class="btn peq primario" onclick={() => { if (ultimo) cerrarGuia(); else guia = (k === 0 && !withTest.length) ? 1 : k + 1; }}>{ultimo ? 'Entendido' : 'Siguiente →'}</button>
    </div>
  </div>
{/snippet}

<style>
  .cab-grupo { display: flex; align-items: flex-end; justify-content: space-between; gap: 12px 20px; flex-wrap: wrap; }
  /* El paso que toca ahora llama la atención */
  .boton-grupo { display: inline-flex; align-items: center; gap: 10px; padding: 9px 22px 9px 9px; border-radius: 999px; font: inherit; text-decoration: none;
    border: 2px dashed #CDD2E2; background: #F1F2F6; color: #9EA5BB; cursor: not-allowed; }
  .boton-grupo span { display: flex; flex-direction: column; line-height: 1.15; text-align: left; color: inherit; }
  .boton-grupo b { font-size: 16px; font-weight: 700; }
  .boton-grupo small { font-size: 11.5px; opacity: .9; }
  .paso-n { width: 30px; height: 30px; border-radius: 50%; display: inline-flex !important; align-items: center; justify-content: center; font-weight: 700; font-size: 15px; flex-shrink: 0;
    background: #D9DCE6; color: #FFF; }
  /* Se puede pulsar: color sólido, sombra y se levanta al pasar el ratón */
  .boton-grupo.puede { border: 2px solid var(--c); background: var(--c); color: #FFF; cursor: pointer; box-shadow: 0 6px 16px color-mix(in srgb, var(--c) 35%, transparent); transition: transform .15s, box-shadow .15s; }
  .boton-grupo.puede:hover { transform: translateY(-2px); box-shadow: 0 10px 22px color-mix(in srgb, var(--c) 45%, transparent); }
  .boton-grupo.puede .paso-n { background: #FFF; color: var(--c); }
  .boton-grupo[aria-pressed="true"] { outline: 3px solid color-mix(in srgb, var(--c) 35%, transparent); outline-offset: 2px; }
  /* Hecho: sin aspecto de botón */
  .boton-grupo.hecho { border: 2px solid #BFE3C9; background: #EEF8F1; color: #1F6B3A; cursor: default; }
  .boton-grupo.hecho .paso-n { background: #2E9D52; }
  /* El paso que toca ahora late */
  .boton-grupo.activo { animation: llama 2.2s ease-in-out infinite; }
  @keyframes llama { 0%, 100% { box-shadow: 0 6px 16px color-mix(in srgb, var(--c) 35%, transparent), 0 0 0 0 color-mix(in srgb, var(--c) 45%, transparent); } 50% { box-shadow: 0 6px 16px color-mix(in srgb, var(--c) 35%, transparent), 0 0 0 9px color-mix(in srgb, var(--c) 0%, transparent); } }
  @media (prefers-reduced-motion: reduce) { .boton-grupo.activo { animation: none; } }
  .tip { position: relative; display: inline-flex; }
  .paso-wrap { position: relative; display: inline-flex; }
  /* Visita guiada: oscurece la página y resalta un botón cada vez */
  .velo { position: fixed; inset: 0; background: rgba(20,26,50,.55); z-index: 40; }
  .botones-grupo.guiando { position: relative; z-index: 41; }
  .botones-grupo.guiando .paso-wrap:not(.foco) { opacity: .25; pointer-events: none; }
  .paso-wrap.foco > :global(.boton-grupo) { box-shadow: 0 0 0 4px #FFF, 0 0 0 9px rgba(255,255,255,.35); }
  .burbuja { position: absolute; top: calc(100% + 14px); right: 0; width: 300px; background: #FFF; color: var(--tinta); border-radius: 14px; padding: 16px 18px; box-shadow: 0 16px 40px rgba(0,0,0,.3); z-index: 42; animation: entra-b .25s ease-out; }
  .burbuja::before { content: ''; position: absolute; top: -8px; right: 40px; width: 16px; height: 16px; background: #FFF; transform: rotate(45deg); }
  .burbuja.izq { right: auto; left: 0; }
  .burbuja.izq::before { right: auto; left: 40px; }
  .burbuja b { font-size: 17px; color: var(--marino); }
  .burbuja p { margin: 6px 0 12px; font-size: 14.5px; line-height: 1.5; }
  .acc-guia { display: flex; align-items: center; gap: 8px; }
  .acc-guia .muted { margin-right: auto; font-size: 13px; }
  @keyframes entra-b { from { opacity: 0; transform: translateY(-6px); } to { opacity: 1; transform: none; } }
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
