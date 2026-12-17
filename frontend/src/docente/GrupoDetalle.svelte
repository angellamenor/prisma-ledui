<script lang="ts">
  import { db, type Group, type SessionLog } from '../lib/db';
  import { fechaCorta, hora } from '../lib/nombres';
  import { alumnadoConPrueba, groupProfiles, planGate } from './profiles';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, openSession } from './session.svelte';
  import Aula, { type EstadoFicha } from './Aula.svelte';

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
  load();

  const withTest = $derived(group ? alumnadoConPrueba(pack, group) : []);
  const sessionHere = $derived(live.session?.groupId === id);
  // El perfil parte de la observación del docente; el test del alumnado la complementa
  const withData = $derived(Object.values(status).filter(x => x.obs).length);
  const obsHechas = $derived(withData);
  const testsHechos = $derived(Object.values(status).filter(x => x.test).length);
  const siguienteObs = $derived(group?.students.find(st => !status[st.num]?.obs)?.num ?? null);
  const gate = $derived(planGate(pack, group?.students.length ?? 0, withData));
  const fichas = $derived(Object.fromEntries((group?.students ?? []).map(st => [st.num, {
    obs: !!status[st.num]?.obs, test: !!status[st.num]?.test, papel: !!status[st.num]?.papel, niveles: niveles[st.num] ?? null,
  } satisfies EstadoFicha])) as Record<number, EstadoFicha>);
  const aAtender = $derived(Object.values(fichas).filter(f => f.obs && f.niveles && Math.max(...Object.values(f.niveles)) >= 3).length);
  const durMin = (e: SessionLog) => e.closedAt ? Math.max(1, Math.round((+new Date(e.closedAt) - +new Date(e.openedAt)) / 60000)) : null;

  async function start() {
    if (!group) return;
    if (live.session && !sessionHere && !confirm('Hay otra sesión del test abierta. Se cerrará para abrir esta. ¿Continuar?')) return;
    await openSession(group, pack.version);
    go('/sesion');
  }
</script>

{#if group === undefined}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div>
    <a href="#/">← Mis grupos</a>
    <h1>{group.name}</h1>
    <span class="muted">{pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage} · {group.students.length} alumnos</span>
  </div>

  <p class="marco-centro">Pensada para el alumnado con TEA y útil para toda la clase. No diagnostica: ayuda a detectar barreras de aprendizaje, como medida de centro acordada con orientación.</p>

  <div class="acciones-aula">
    {#if siguienteObs}
      <a class="accion-paso" style:--c="var(--azul-jccm)" href={`#/observacion/${id}/${siguienteObs}`}>
        <span class="n">1</span><span class="txt"><b>Observación docente</b><small>{obsHechas ? `Seguir con la siguiente · ${obsHechas} de ${group.students.length}` : 'Con lo que observas y te informa orientación'}</small></span>
      </a>
    {:else}
      <span class="accion-paso hecho" style:--c="#2E9D52"><span class="n">✓</span><span class="txt"><b>Observación completa</b><small>Pulsa en un alumno para ver su perfil</small></span></span>
    {/if}
    {#if withTest.length}
      <details class="menu-voz">
        <summary class="accion-paso" style:--c="var(--naranja)">
          <span class="n">2</span><span class="txt"><b>Dar voz al alumnado</b><small>Opcional · {testsHechos} de {group.students.length} · en el aula o en papel</small></span>
          <span class="flecha" aria-hidden="true">▾</span>
        </summary>
        <div class="opciones-voz">
          <button type="button" onclick={() => (sessionHere ? go('/sesion') : start())}><b>{sessionHere ? 'Volver al test en curso' : 'En el aula, con dispositivos'}</b><span>Cada alumno entra con el código (12–15 min)</span></button>
          <a href={`#/papel/${id}`}><b>En papel</b><span>Imprime las hojas y pasa las respuestas</span></a>
        </div>
      </details>
    {/if}
  </div>

  <div class="resumen">
    <span class="dato"><span class="ic obs">●</span> Tu observación <b>{obsHechas}/{group.students.length}</b></span>
    {#if withTest.length}<span class="dato"><span class="ic voz">●</span> Voz del alumnado <b>{testsHechos}/{group.students.length}</b></span>{/if}
    <span class="dato"><span class="ic atn">●</span> A atender <b>{aAtender}</b></span>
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

  <section class="plan" class:abierto={gate.open}>
    <svg class="icono" viewBox="0 0 48 48" aria-hidden="true"><path d="M24 4 41.3 14v20L24 44 6.7 34V14Z" fill="none" stroke="currentColor" stroke-width="3" stroke-linejoin="round"/><path d="M24 4v40M6.7 14 41.3 34M41.3 14 6.7 34" stroke="currentColor" stroke-width="1.5" opacity=".45"/></svg>
    <div class="cuerpo">
      <h2>Plan para toda la clase</h2>
      <p>Toda mejora pensada para un alumno suele ser útil para toda la clase.</p>
      {#if !gate.open}
        <div class="umbral" role="img" aria-label={`${gate.withData} de ${gate.needed} perfiles necesarios`}>
          <span class="relleno" style:width={`${Math.min(100, (gate.withData / gate.needed) * 100)}%`}></span>
        </div>
        <span class="nota">Disponible cuando haya perfil de al menos {gate.needed} de {gate.total} alumnos ({Math.round(gate.ratio * 100)} %). Ahora: {gate.withData}.</span>
      {:else}
        <span class="nota">Con perfil de {gate.withData} de {gate.total} alumnos.</span>
      {/if}
    </div>
    {#if gate.open}
      <a class="btn ir" href={`#/plan/${id}`}>Ver el plan de aula</a>
    {:else}
      <button type="button" class="btn ir" disabled>Ver el plan de aula</button>
    {/if}
  </section>

{/if}

<style>
  .marco-centro { margin: 0; font-size: 14px; color: var(--gris); background: #F4F6FC; border-left: 4px solid var(--azul-jccm); padding: 10px 14px; }
  .acciones-aula { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
  .accion-paso { display: flex; align-items: center; gap: 14px; padding: 10px 18px; border-radius: 999px; border: 2px solid var(--c); background: #FFF;
    color: var(--marino); text-decoration: none; box-shadow: 0 6px 18px rgba(28,42,80,.10); cursor: pointer; height: 100%; }
  .accion-paso:hover { background: #F7F8FC; }
  .accion-paso .n { flex-shrink: 0; width: 40px; height: 40px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 18px; font-weight: 700; }
  .accion-paso .txt { display: flex; flex-direction: column; line-height: 1.2; min-width: 0; flex: 1; }
  .accion-paso b { font-size: 17px; font-weight: 700; }
  .accion-paso small { font-size: 12.5px; color: var(--gris-2); margin-top: 2px; }
  .accion-paso.hecho { cursor: default; box-shadow: none; }
  .flecha { color: var(--c); font-size: 14px; }
  .menu-voz { position: relative; }
  .menu-voz summary { list-style: none; }
  .menu-voz summary::-webkit-details-marker { display: none; }
  .opciones-voz { position: absolute; z-index: 5; top: calc(100% + 6px); left: 0; min-width: 300px; background: #FFF; border: 1px solid var(--linea); border-radius: 12px; box-shadow: 0 12px 30px rgba(28,42,80,.16); padding: 6px; display: flex; flex-direction: column; }
  .opciones-voz > * { display: flex; flex-direction: column; gap: 2px; text-align: left; background: none; border: 0; border-radius: 8px; padding: 10px 12px; font: inherit; color: var(--tinta); text-decoration: none; cursor: pointer; }
  .opciones-voz > *:hover { background: #F4F6FC; }
  .opciones-voz span { font-size: 13px; color: var(--gris-2); }
  .resumen { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; font-size: 14px; color: var(--gris); }
  .resumen .ic { font-size: 12px; }
  .ic.obs { color: var(--azul-jccm); } .ic.voz { color: var(--naranja); } .ic.atn { color: #E0A21B; }
  .vistas { margin-left: auto; display: inline-flex; border: 1px solid var(--linea); border-radius: 999px; overflow: hidden; }
  .vistas button { background: #FFF; border: 0; padding: 6px 16px; font: inherit; font-size: 14px; cursor: pointer; color: var(--gris); }
  .vistas button[aria-pressed="true"] { background: var(--marino); color: #FFF; }
  @media (max-width: 760px) { .vistas { margin-left: 0; } .acciones-aula { grid-template-columns: 1fr; } }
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
