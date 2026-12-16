<script lang="ts">
  import { db, type Group, type SessionLog } from '../lib/db';
  import { fechaCorta, hora } from '../lib/nombres';
  import { alumnadoConPrueba, groupProfiles, planGate } from './profiles';
  import { go } from '../lib/router.svelte';
  import type { FullPack } from '../lib/content';
  import { live, openSession } from './session.svelte';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let status = $state<Record<number, { test: boolean; obs: boolean; papel: boolean }>>({});
  let history = $state<SessionLog[]>([]);
  let orientar = $state(new Set<number>());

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
    if (group) orientar = new Set((await groupProfiles(pack, group)).filter(r => r.orientacion.activa).map(r => r.student.num));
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

  <p class="marco-centro">Prisma no diagnostica: ayuda a detectar barreras de aprendizaje en todo el alumnado, como medida de centro. Acordadlo en el equipo docente con orientación.</p>

  <ol class="fases">
    <li class="fase" style:--c="var(--azul-jccm)">
      <span class="n">1</span>
      <div>
        <h2>Tu observación</h2>
        <p>Responde por cada alumno con lo que observas en clase y lo que te informa orientación.</p>
        <span class="progreso">{obsHechas} de {group.students.length} hechas</span>
      </div>
      {#if siguienteObs}
        <a class="btn primario" href={`#/observacion/${id}/${siguienteObs}`}>{obsHechas ? 'Seguir con la siguiente' : 'Empezar'}</a>
      {:else}<span class="hecho">✓ Completa</span>{/if}
    </li>
    {#if withTest.length}
      <li class="fase" style:--c="var(--naranja)">
        <span class="n">2</span>
        <div>
          <h2>Dar voz al alumnado <small>opcional</small></h2>
          <p>Muchos alumnos nunca han podido decir qué les cuesta. Su test (12–15 min) complementa tu observación; no la sustituye.</p>
          <span class="progreso">{testsHechos} de {group.students.length} recibidos</span>
        </div>
        <div class="botones">
          <button type="button" class="btn secundario" onclick={() => (sessionHere ? go('/sesion') : start())}>{sessionHere ? 'Volver al test en curso' : 'En el aula, con dispositivos'}</button>
          <a class="btn secundario" href={`#/papel/${id}`}>En papel</a>
        </div>
      </li>
    {/if}
    <li class="fase" style:--c="var(--lima)">
      <span class="n">{withTest.length ? 3 : 2}</span>
      <div>
        <h2>Perfil y apoyos</h2>
        <p>Con tu observación, Prisma propone apoyos para cada alumno. Adapta tus materiales con Copilot, la herramienta oficial de la Consejería.</p>
      </div>
    </li>
  </ol>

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
  .fases { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 12px; }
  .fase { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; background: #FFF; border: 1px solid var(--linea); border-left: 6px solid var(--c); border-radius: 12px; padding: 16px 20px; }
  .fase > div:first-of-type { flex: 1 1 340px; min-width: 0; }
  .fase .n { width: 40px; height: 40px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 19px; font-weight: 700; flex-shrink: 0; }
  .fase h2 { font-size: 20px; margin: 0 0 4px; }
  .fase h2 small { font-size: 13px; font-weight: 500; color: var(--gris-2); background: #F1F2F6; padding: 2px 8px; border-radius: 999px; margin-left: 6px; vertical-align: middle; }
  .fase p { margin: 0 0 4px; color: var(--gris); font-size: 15px; }
  .progreso { font-size: 13px; color: var(--gris-2); }
  .fase .botones { display: flex; gap: 8px; flex-wrap: wrap; }
  .fase .hecho { color: #146B32; font-weight: 500; }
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
