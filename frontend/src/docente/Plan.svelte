<script lang="ts">
  // Plan para toda la clase: parte de la idea de que toda adaptación es útil para todo el grupo.
  //   1. Medidas de aula para toda la clase
  //   2. El plan para el agente Prisma LEdui de Copilot: un archivo que el docente le sube al empezar
  import { db, type Group, type Teacher } from '../lib/db';
  import { dimName, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { groupSummary, type DimNum } from '../engine';
  import Hexagono from './Hexagono.svelte';
  import { colorDim } from './colores';
  import { groupProfiles, planGate, type StudentProfile } from './profiles';
  import { fechaArchivo, fechaCorta, nombreArchivo, nombreCorto } from '../lib/nombres';
  import CabeceraImpresion from './CabeceraImpresion.svelte';
  import { planCopilot, archivoPlan } from '../lib/habilidades';
  import { AGENTE_COPILOT } from '../lib/config';
  import { textoAlumnado } from './alumnado';
  import { descargar } from '../lib/zip';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let rows = $state<StudentProfile[]>([]);
  let loaded = $state(false);
  let teacher = $state<Teacher | null>(null);
  db.teacher().then(t => (teacher = t ?? null));

  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    if (!group) return;
    rows = await groupProfiles(pack, group);
    loaded = true;
  }
  load();

  const profiles = $derived(rows.flatMap(r => (r.profile ? [r.profile] : [])));
  const summary = $derived(groupSummary(pack, profiles));
  // El plan se construye solo, por dimensiones. Todas parten del LEdui base (nivel 1) y crecen
  // con lo que se ha detectado en el alumnado: con algún apoyo puntual, se añade la medida de aula;
  // con algún apoyo sistemático, se intensifica; con nivel 4, además, se coordina con orientación.
  // Idea de fondo: toda mejora inclusiva ayuda a todo el alumnado, tenga o no necesidades reconocidas.
  const nivelPlan = (x: { distribution: Record<number, number> }) => (x.distribution[4] ? 4 : x.distribution[3] ? 3 : x.distribution[2] ? 2 : 1);
  const ranked = $derived([...summary].sort((a, b) => nivelPlan(b) - nivelPlan(a) || b.need - a.need || a.dim - b.dim));
  const reglasDim = (d: DimNum) => (pack.rules ?? []).filter(r => r.dimension_num === d);
  const pautas = (d: DimNum, nivel: number) => pack.sheets?.find(x => x.dimension === d && x.level === Math.min(3, nivel))?.classroom ?? [];
  const ETIQUETA = ['', 'LEdui base', 'Refuerzo puntual', 'Refuerzo sistemático', 'Refuerzo sistemático + orientación'];
  const review = $derived(rows.filter(r => r.profile && (r.profile.review.length || r.orientacion.activa)));
  const gate = $derived(planGate(group?.students.length ?? 0, rows.filter(r => r.hasObs).length));
  // Fecha de los datos: la más reciente de los tests y observaciones del grupo
  let lastData = $state<string | null>(null);
  $effect(() => {
    const g = group;
    if (!g) return;
    (async () => {
      const ds: string[] = [];
      for (const s of g.students) {
        const r = await db.result(g.id, s.num); if (r) ds.push(r.receivedAt);
        const o = await db.observation(g.id, s.num); if (o) ds.push(o.updatedAt);
      }
      lastData = ds.sort().at(-1) ?? null;
    })();
  });
  const archivo = $derived(nombreArchivo('Plan', group?.name, teacher?.centro, fechaArchivo(lastData ?? new Date())));
  const kind = (d: DimNum) => pack.dimensions.find(x => x.num === d)?.kind ?? 'support';
  const measure = (d: DimNum) => pack.class_measures?.find(m => m.dimension === d);
  // El plan para el agente de Copilot: sin identificar a nadie
  let bajado = $state(false);
  function bajarPlan() {
    if (!group) return;
    const texto = planCopilot(pack, {
      grupo: group.name, etapa: textoAlumnado(group.stage), docente: teacher?.nombre, centro: teacher?.centro,
      total: group.students.length, observados: gate.observados,
      niveles: summary.map(x => ({ dim: x.dim, n: [1, 2, 3, 4].map(l => (x.distribution as Record<number, number>)[l] ?? 0) as [number, number, number, number] })),
      medidas: summary.filter(x => nivelPlan(x) >= 2).map(x => ({ dim: x.dim, nivel: nivelPlan(x), aula: [measure(x.dim)?.classroom, ...pautas(x.dim, nivelPlan(x))].filter(Boolean).join(' ') })),
      revisar: review.length, fecha: fechaCorta(new Date().toISOString()),
    });
    descargar(archivoPlan(group.name), texto, 'text/plain;charset=utf-8');
    bajado = true;
    void track('prompt_copied', { stage: group.stage, version: pack.version, ref: 'plan-copilot' });
  }



  const pct = (r: number) => `${Math.round(r * 100)} %`;
</script>

{#if group === undefined || (group && !loaded)}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div>
    <a class="no-print" href={`#/grupo/${id}`}>← {group.name}</a>
    <div class="botonera" style="justify-content:space-between">
      <h1>Plan para toda la clase</h1>
      {#if gate.open}<button type="button" class="btn secundario peq no-print" onclick={() => print()}>Imprimir el plan</button>{/if}
    </div>
    <span class="muted">{group.name} · basado en {profiles.length} de {group.students.length} alumnos</span>
  </div>

  {#if !gate.open}
    <section class="panel"><h2>Falta tu observación de algún alumno</h2>
      <p style="margin:0">El plan para toda la clase estará disponible cuando hayas hecho la observación docente de todo el grupo. Llevas {gate.observados} de {gate.total}.</p>
      <div><a class="btn primario" href={`#/grupo/${id}`}>Volver al grupo</a></div></section>
  {:else}
    <CabeceraImpresion titulo="Plan para toda la clase" {archivo} filas={[
      ['Grupo', `${group.name} · ${pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage}`],
      ['Basado en', `${profiles.length} de ${group.students.length} alumnos`],
      ['Datos hasta el', lastData ? fechaCorta(lastData) : '—'],
    ]} />
    <div class="dos">
      <section class="tarjeta">
        <h3>Necesidades del grupo</h3>
        <Hexagono mode="grupo" sectors={summary.map(s => ({ label: pack.dimensions.find(d => d.num === s.dim)?.short_name ?? '', kind: kind(s.dim), ratio: s.ratio, count: s.need, level: nivelPlan(s) }))} />
      </section>
      <div style="display:flex;flex-direction:column;gap:16px;min-width:0">
        <section class="tarjeta">
          <h3>Alumnos por nivel</h3>
          <div class="scroll-x">
            <table class="tabla niveles-grupo">
              <thead><tr><th>Dimensión</th><th title="LEdui base">1 · Base</th><th title="Apoyo puntual">2 · Puntual</th><th title="Apoyo sistemático">3 · Sistemático</th><th title="Con orientación">4 · Orientación</th></tr></thead>
              <tbody>
                {#each summary as s (s.dim)}
                  <tr>
                    <td><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</td>
                    {#each [1, 2, 3, 4] as l (l)}<td class="cifra-n" class:cero={!(s.distribution as Record<number, number>)[l]}>{(s.distribution as Record<number, number>)[l] ?? 0}</td>{/each}
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
          <span class="muted" style="font-size:12px">Número de alumnos de la clase en cada nivel. Todos parten del LEdui base.</span>
        </section>
      </div>
    </div>

    <section class="como-plan">
      <h2>Cómo funciona este plan</h2>
      <p><b>Toda mejora inclusiva ayuda a todo el alumnado</b>, tenga o no necesidades reconocidas. Por eso el plan se aplica a toda la clase y se construye solo, dimensión a dimensión, con lo que han detectado tu observación y la voz del alumnado:</p>
      <ol class="escalera">
        <li style:--o=".3"><b>LEdui base</b><span>Para todas las dimensiones y todo el alumnado: las reglas LEdui.</span></li>
        <li style:--o=".55"><b>Refuerzo puntual</b><span>Si algún alumno necesita apoyo en una dimensión, se añade su medida de aula.</span></li>
        <li style:--o=".82"><b>Refuerzo sistemático</b><span>Si alguno necesita apoyo sistemático, la medida se intensifica.</span></li>
        <li style:--o="1"><b>Con orientación</b><span>Si alguno llega al nivel 4, además se coordina con orientación.</span></li>
      </ol>
      <p class="muted" style="margin:0;font-size:13.5px">Se actualiza solo cada vez que completas observaciones o llegan tests.</p>
    </section>

    <h2>Medidas para toda la clase</h2>
    <div class="medidas">
      {#each ranked as s (s.dim)}
        {@const m = measure(s.dim)}
        {@const nv = nivelPlan(s)}
        <article class="medida" class:on={nv >= 2} style:--c={colorDim(s.dim)}>
          <div class="botonera">
            <strong><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</strong>
            <span class="chip nivel-plan" style:--o={[0, .12, .55, .82, 1][nv]} style:color={nv <= 1 ? '#1C2A50' : '#FFF'}>{ETIQUETA[nv]}</span>
            {#if s.need}<span class="muted" style="margin-left:auto">{s.need} {s.need === 1 ? 'alumno' : 'alumnos'} con más apoyo</span>{/if}
          </div>
          <div class="bloque"><span class="etq">LEdui base</span>
            <span>{#each reglasDim(s.dim) as r, k (r.num)}{k ? ' · ' : ''}<b>{r.name}</b>: {r.description}{/each}</span></div>
          {#if nv >= 2}
            {#if m}<div class="bloque"><span class="etq ok">En el aula</span><span>{m.classroom}</span></div>{/if}
            <ul class="pautas">{#each pautas(s.dim, nv) as t (t)}<li>{t}</li>{/each}</ul>
            {#if nv === 4}<div class="bloque"><span class="etq orient">Orientación</span><span>Hay alumnado con nivel 4: coordina con orientación, el aula sola no basta.</span></div>{/if}
          {/if}
        </article>
      {/each}
    </div>

    {#if review.length}
      <section class="panel">
        <h2>Además, casos para revisar con orientación</h2>
        <ul style="margin:0;padding-left:20px;display:flex;flex-direction:column;gap:6px">
          {#each review as r (r.student.num)}
            <li><a href={`#/perfil/${id}/${r.student.num}`}>{nombreCorto(r.student.nombre)}</a> · {[...(r.orientacion.activa ? ['barreras persistentes en varias áreas en las dos aplicaciones del curso'] : []),
                ...r.profile!.review.map(x => `${x.reason === 'level3' ? 'nivel 3' : x.reason === 'discrepancy' ? 'discrepancia' : 'posible nivel 4'} en ${dimName(pack, x.dim)}`)].join(', ')}</li>
          {/each}
        </ul>
      </section>
    {/if}
  {/if}

  {#if gate.open}
  <section class="copilot-hab">
    <div class="asistente">
      <img src="icon-192.png" alt="" width="72" height="72" class="logo-as">
      <div class="cab-hab">
        <h2>Transforma todo esto con IA: agente Prisma LEdui en Copilot</h2>
        <p>Descarga tu plan de clase y súbelo al agente Prisma LEdui en Copilot. Con él:</p>
        <ul class="sabe">
          <li>te responde sobre tu plan: qué necesidades hay en tu aula y por dónde empezar;</li>
          <li>adapta tus explicaciones, textos, tareas y exámenes para toda la clase;</li>
          <li>crea materiales de apoyo: glosarios, agendas, pictogramas, esquemas, imágenes…;</li>
          <li>te dice qué materiales les vendrán especialmente bien a algunos alumnos. Quiénes son lo ves aquí: el plan no lleva nombres ni números de lista.</li>
        </ul>
        <div class="botones-as">
          <button type="button" class="btn bajar-as" onclick={bajarPlan}>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 10.5l5 5 5-5M5 20h14"/></svg>
            {bajado ? 'Plan descargado · otra vez' : '1. Descargar mi plan para Copilot'}</button>
          {#if AGENTE_COPILOT}
            <a class="btn abrir-as" href={AGENTE_COPILOT} target="_blank" rel="noopener">2. Abrir el agente Prisma LEdui ↗</a>
          {/if}
        </div>
        <span class="muted nombre-as">{archivoPlan(group.name)} · {AGENTE_COPILOT ? 'en el agente, pulsa + y súbelo al empezar' : 'en Copilot, busca el agente "Prisma LEdui" en Agentes y súbelo al empezar'}. Si cambia el plan, descárgalo de nuevo.</span>
      </div>
    </div>
  </section>
  {/if}
{/if}

<style>
  .punto { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; vertical-align: 1px; }
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; align-items: start; }
  .tarjeta { border: 1px solid var(--linea); border-radius: 14px; padding: 18px; display: flex; flex-direction: column; gap: 10px; }
  .medidas { display: grid; grid-template-columns: repeat(auto-fit, minmax(360px, 1fr)); gap: 16px; }
  .medida { border: 2px solid var(--linea); border-radius: 14px; padding: 16px 18px; display: flex; flex-direction: column; gap: 12px; align-items: flex-start; }
  .medida .botonera { width: 100%; }
  .medida.on { border-color: var(--azul); box-shadow: 0 4px 14px rgba(61,90,214,.12); }
  .bloque { display: flex; gap: 10px; align-items: flex-start; font-size: 14px; }
  .etq { font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; background: var(--bruma); color: #2A3FA8; flex-shrink: 0; }
  .etq.ok { background: var(--hoja-fondo); color: var(--hoja-osc); }
  .copilot-hab { display: flex; flex-direction: column; gap: 14px; margin-top: 10px; padding: 22px; border-radius: 16px; background: linear-gradient(180deg, #F2F4FD, #FFF 70%); border: 1px solid #DCE2F6; }
  .cab-hab h2 { margin: 0 0 4px; }
  .niveles-grupo td, .niveles-grupo th { text-align: center; }
  .niveles-grupo td:first-child, .niveles-grupo th:first-child { text-align: left; }
  .cifra-n { font-weight: 700; font-variant-numeric: tabular-nums; color: var(--marino); }
  .cifra-n.cero { color: #C3C7D4; font-weight: 400; }
  .como-plan { background: #F6F7FB; border-radius: 16px; padding: 20px 22px; display: flex; flex-direction: column; gap: 10px; }
  .como-plan h2 { margin: 0; }
  .como-plan p { margin: 0; font-size: 15px; line-height: 1.55; }
  .escalera { list-style: none; margin: 4px 0; padding: 0; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 10px; }
  .escalera li { display: flex; flex-direction: column; gap: 4px; padding: 12px 14px; border-radius: 12px; background: #FFF; border-top: 6px solid rgba(28,42,80,var(--o)); font-size: 13.5px; line-height: 1.45; color: var(--gris); }
  .escalera b { color: var(--marino); font-size: 15px; }
  @media (max-width: 760px) { .escalera { grid-template-columns: 1fr 1fr; } }
  .nivel-plan { background: rgba(28,42,80,var(--o)) !important; }
  .medida { border-left: 6px solid var(--c) !important; }
  .pautas { margin: 0; padding-left: 20px; display: flex; flex-direction: column; gap: 4px; font-size: 14px; }
  .etq.orient { background: #FFF1D6; color: #8A5A00; }
  .asistente { display: flex; gap: 20px; align-items: flex-start; }
  .logo-as { border-radius: 18px; box-shadow: 0 6px 18px rgba(28,42,80,.18); flex-shrink: 0; }
  .sabe { margin: 8px 0 14px; padding-left: 20px; display: flex; flex-direction: column; gap: 4px; font-size: 15px; color: var(--tinta); }
  .bajar-as { background: var(--marino); color: #FFF; border-radius: 999px; min-height: 50px; padding: 0 26px; font-size: 16px; font-weight: 700; gap: 10px; display: inline-flex; align-items: center; }
  .bajar-as:hover { background: var(--azul-jccm); }
  .botones-as { display: flex; gap: 10px; flex-wrap: wrap; }
  .abrir-as { background: #FFF; color: var(--marino); border: 2px solid var(--marino); border-radius: 999px; min-height: 50px; padding: 0 22px; font-size: 16px; font-weight: 700; display: inline-flex; align-items: center; text-decoration: none; }
  .abrir-as:hover { background: #F2F4FD; }
  .nombre-as { display: block; margin-top: 6px; font-size: 12.5px; }
  @media (max-width: 640px) { .asistente { flex-direction: column; } }
  .cab-hab p { margin: 0; color: var(--gris); font-size: 15px; }
  @media print { .medida:not(.on) { display: none; } .copilot-hab { display: none; } }
</style>
