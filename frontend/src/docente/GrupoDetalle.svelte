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
  let vista = $state<'aula' | 'lista'>((() => { try { return localStorage.getItem('prisma.vistaGrupo') === 'lista' ? 'lista' : 'aula'; } catch { return 'aula'; } })());
  function cambiarVista(v: 'aula' | 'lista') { vista = v; try { localStorage.setItem('prisma.vistaGrupo', v); } catch { /* sin almacenamiento */ } }
  async function guardarAsientos(asientos: Record<number, number>, columnas: number) {
    if (!group) return;
    group = { ...$state.snapshot(group), asientos, columnas };
    await db.saveGroup($state.snapshot(group));
  }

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
    <div class="botones-grupo">
      {#if siguienteObs}
        <a class="boton-grupo" style:--c="var(--azul-jccm)" href={`#/observacion/${id}/${siguienteObs}`}>
          <Iconos tipo="ojo" /><span><b>Observación docente</b><small>{obsHechas} de {group.students.length}</small></span></a>
      {:else}
        <span class="boton-grupo hecho" style:--c="#2E9D52"><Iconos tipo="ojo" /><span><b>Observación completa</b><small>{obsHechas} de {group.students.length}</small></span></span>
      {/if}
      {#if withTest.length}
        <button type="button" class="boton-grupo" style:--c="var(--naranja)" disabled={!todasObs} aria-pressed={sessionHere}
          title={todasObs ? '' : 'Antes, completa la observación docente de todo el alumnado'} onclick={darVoz}>
          <Iconos tipo="voz" /><span><b>{sessionHere ? 'Voz en curso' : 'Dar voz al alumnado'}</b><small>{testsHechos} de {group.students.length}</small></span></button>
      {/if}
    </div>
  </div>

  {#if !sessionHere && !(todasObs && (vozCompleta || !withTest.length))}
    <div class="aviso-paso" class:listo={todasObs}>
      {#if !todasObs}
        <Iconos tipo="ojo" size={22} />
        <p><b>Empieza por tu observación docente</b> ({obsHechas} de {group.students.length}).
          {#if withTest.length}Cuando hayas validado la de todo el alumnado podrás dar voz al alumnado con el test.{/if}</p>
      {:else}
        <Iconos tipo="voz" size={22} />
        <p><b>Observación completa. Ya puedes dar voz al alumnado.</b> Pulsa «Dar voz al alumnado»: cada alumno responde el test desde un dispositivo (12–15 min).</p>
      {/if}
    </div>
  {/if}

  {#if errorVoz}<div class="aviso error">{errorVoz}</div>{/if}
  {#if sessionHere}<PanelVoz {group} onclose={load} />{/if}

  <div class="resumen">
    <span class="dato"><span class="ic obs"><Iconos tipo="ojo" size={15} /></span> Tu observación <b>{obsHechas}/{group.students.length}</b></span>
    {#if withTest.length}<span class="dato"><span class="ic voz"><Iconos tipo="voz" size={15} /></span> Voz del alumnado <b>{testsHechos}/{group.students.length}</b></span>{/if}
    <span class="dato"><span class="ic atn">●</span> A ayudar <b>{aAtender}</b></span>
    <span class="vistas" role="group" aria-label="Vista">
      <button type="button" aria-pressed={vista === 'aula'} onclick={() => cambiarVista('aula')}>Aula</button>
      <button type="button" aria-pressed={vista === 'lista'} onclick={() => cambiarVista('lista')}>Lista</button>
    </span>
  </div>

  {#if vista === 'aula'}
    <Aula {group} estado={fichas} onguardar={guardarAsientos} />
  {:else}
  <div class="scroll-x">
    <table class="tabla">
      <thead><tr><th>Nº</th><th>Apellidos, nombre</th><th>Tu observación</th>{#if withTest.length}<th>Voz del alumno</th>{/if}<th>Perfil</th></tr></thead>
      <tbody>
        {#each group.students as s (s.num)}
          {@const st = status[s.num]}
          {@const listo = !!st?.obs}
          <tr class:listo>
            <td class="mono">{s.num}</td>
            <td>{s.nombre}</td>
            <td>
              {#if st?.obs}<a class="btn peq obs-ok" href={`#/observacion/${id}/${s.num}`} title="Revisar la observación">✓ Hecha</a>
              {:else}<a class="btn peq obs-falta" href={`#/observacion/${id}/${s.num}`}>Completar</a>{/if}
            </td>
            {#if withTest.length}
              <td>{#if st?.test}<span class="estado-ok">✓ {st.papel ? 'En papel' : 'Recibido'}</span>{:else}<span class="muted">—</span>{/if}</td>
            {/if}
            <td>
              {#if st?.obs}<a class="btn peq ver listo" href={`#/perfil/${id}/${s.num}`}>Ver perfil</a>{:else}<span class="muted" title="El perfil se abre con tu observación">Falta tu observación</span>{/if}
              {#if orientar.has(s.num)}<span class="chip revisar" title="Barreras persistentes en varias áreas en los dos momentos del curso">Valorar con orientación</span>{/if}
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
  {/if}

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

  {#if obsHechas > 0}
  <section class="plan" class:abierto={gate.open}>
    <svg class="icono" viewBox="0 0 48 48" aria-hidden="true"><path d="M24 4 41.3 14v20L24 44 6.7 34V14Z" fill="none" stroke="currentColor" stroke-width="3" stroke-linejoin="round"/><path d="M24 4v40M6.7 14 41.3 34M41.3 14 6.7 34" stroke="currentColor" stroke-width="1.5" opacity=".45"/></svg>
    <div class="cuerpo">
      <h2>Plan para toda la clase</h2>
      <p>Toda mejora pensada para un alumno suele ser útil para toda la clase.</p>
      {#if !gate.open}
        <div class="umbral" role="img" aria-label={`${gate.observados} de ${gate.total} observaciones`}>
          <span class="relleno" style:width={`${(gate.observados / Math.max(1, gate.total)) * 100}%`}></span>
        </div>
        <span class="nota">Disponible cuando hayas hecho la observación de todo el alumnado. Llevas {gate.observados} de {gate.total}.</span>
      {:else}
        <span class="nota">Con la observación de todo el alumnado.</span>
      {/if}
    </div>
    {#if gate.open}
      <a class="btn ir" href={`#/plan/${id}`}>Ver el plan de aula</a>
    {:else}
      <button type="button" class="btn ir" disabled>Ver el plan de aula</button>
    {/if}
  </section>
  {/if}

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
  .aviso-paso { display: flex; align-items: center; gap: 14px; padding: 12px 18px; border-radius: 12px; background: #EEF2FF; border-left: 5px solid var(--azul-jccm); color: var(--azul-jccm); }
  .aviso-paso p { margin: 0; color: var(--tinta); font-size: 15px; }
  .aviso-paso.listo { background: #FFF2EA; border-left-color: var(--naranja); color: var(--naranja); }
  .resumen { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; font-size: 14px; color: var(--gris); }
  .resumen .ic { display: inline-flex; vertical-align: -3px; }
  .ic.obs { color: var(--azul-jccm); } .ic.voz { color: var(--naranja); } .ic.atn { color: #E0A21B; }
  .vistas { margin-left: auto; display: inline-flex; border: 1px solid var(--linea); border-radius: 999px; overflow: hidden; }
  .vistas button { background: #FFF; border: 0; padding: 6px 16px; font: inherit; font-size: 14px; cursor: pointer; color: var(--gris); }
  .vistas button[aria-pressed="true"] { background: var(--marino); color: #FFF; }
  @media (max-width: 760px) { .vistas { margin-left: 0; } }
  .estado-ok { display: inline-flex; align-items: center; min-height: 32px; padding: 0 14px; border-radius: 999px; font-size: 14px; font-weight: 500; }
  .estado-ok { background: #C9F2D3; color: #146B32; }
  .obs-falta { background: #FFF; color: #B3261E; border: 2px solid #E7847B; }
  .obs-falta:hover { background: #FDE4E1; }
  .obs-ok { background: #C9F2D3; color: #146B32; border: 2px solid #C9F2D3; font-weight: 500; }
  .obs-ok:hover { border-color: #6CC46F; }
  .ver { background: #FFF; color: var(--azul); border: 2px solid var(--azul); font-weight: 500; }
  .ver.listo { background: #3FA35B; border-color: #3FA35B; color: #FFF; }
  .ver.listo:hover { background: #2F8A49; }
  tr.listo td { background: #F1FBF3; }
  .plan { display: flex; align-items: center; gap: 22px; flex-wrap: wrap; border-radius: 18px; padding: 22px 26px; background: #F6F7FB; border: 1px dashed #C5CAE0; color: var(--gris); }
  .plan .icono { width: 52px; height: 52px; flex-shrink: 0; color: #A9B0CC; }
  .plan .cuerpo { flex: 1 1 320px; display: flex; flex-direction: column; gap: 8px; min-width: 0; }
  .plan h2 { color: var(--gris); }
  .plan p { margin: 0; font-size: 15px; }
  .plan .nota { font-size: 13px; }
  .umbral { height: 8px; border-radius: 4px; background: #E2E5EF; overflow: hidden; max-width: 420px; }
  .umbral .relleno { display: block; height: 100%; background: #8C9BE6; }
  .plan .ir { min-height: 52px; padding: 0 28px; font-size: 17px; }
  .plan.abierto { background: linear-gradient(135deg, var(--azul) 0%, var(--azul-osc) 100%); border: 0; color: #FFF; box-shadow: 0 10px 28px rgba(46,58,122,.22); }
  .plan.abierto .icono { color: #FFF; }
  .plan.abierto h2 { color: #FFF; }
  .plan.abierto .nota { color: #D5DCF5; }
  .plan.abierto .ir { background: #FFF; color: var(--azul-osc); font-weight: 500; }
  .historial { background: var(--panel); border-radius: 14px; padding: 16px 24px; }
  .historial summary { cursor: pointer; display: flex; align-items: baseline; gap: 12px; list-style: none; }
  .historial summary::-webkit-details-marker { display: none; }
  .historial summary::before { content: '▸'; color: var(--azul); transition: transform .15s; display: inline-block; }
  .historial[open] summary::before { transform: rotate(90deg); }
  .historial[open] summary { margin-bottom: 14px; }
  .historial h2 { font-size: 22px; }
</style>
