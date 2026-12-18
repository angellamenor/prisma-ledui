<script lang="ts">
  // Plan para toda la clase: parte de la idea de que toda adaptación es útil para todo el grupo.
  //   1. Medidas de aula para toda la clase
  //   2. Un solo asistente de Copilot para el grupo (habilidad SKILL.md): sabe el plan, adapta y crea materiales
  import { db, type Group, type Teacher } from '../lib/db';
  import { dimName, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { groupSummary, rankMeasures, type DimNum } from '../engine';
  import Hexagono from './Hexagono.svelte';
  import { colorDim } from './colores';
  import { groupProfiles, planGate, type StudentProfile } from './profiles';
  import { fechaArchivo, fechaCorta, nombreArchivo, nombreCorto } from '../lib/nombres';
  import CabeceraImpresion from './CabeceraImpresion.svelte';
  import ComoInstalar from './ComoInstalar.svelte';
  import { asistenteGrupo, nombreAsistente } from '../lib/habilidades';
  import { textoAlumnado } from './alumnado';
  import { zipBytes, descargar } from '../lib/zip';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let rows = $state<StudentProfile[]>([]);
  let chosen = $state<DimNum[]>([]);
  let loaded = $state(false);
  let teacher = $state<Teacher | null>(null);
  db.teacher().then(t => (teacher = t ?? null));

  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    if (!group) return;
    rows = await groupProfiles(pack, group);
    loaded = true;
    const saved = await db.plan(id);
    // Propuesta inicial: las dimensiones de apoyo que necesita al menos el 20 % de la clase
    chosen = saved ?? summary.filter(s => s.ratio >= 0.2 && pack.dimensions.find(d => d.num === s.dim)?.kind === 'support').map(s => s.dim);
  }
  load();

  const profiles = $derived(rows.flatMap(r => (r.profile ? [r.profile] : [])));
  const summary = $derived(groupSummary(pack, profiles));
  const ranked = $derived(rankMeasures(summary));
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
  // El asistente de Copilot del grupo: plan de clase (sin identificar a nadie) + herramientas
  let bajado = $state(false);
  function bajarAsistente() {
    if (!group) return;
    const a = asistenteGrupo(pack, {
      grupo: group.name, etapa: textoAlumnado(group.stage), docente: teacher?.nombre, centro: teacher?.centro,
      total: group.students.length, observados: gate.observados,
      necesidades: summary.map(x => ({ dim: x.dim, n: x.need, ratio: x.ratio, prioridad: x.priority, n3: (x.distribution[3] ?? 0) + (x.distribution[4] ?? 0) })),
      medidas: chosen.flatMap(d => { const m = measure(d); return m ? [{ dim: d, aula: m.classroom }] : []; }),
      revisar: review.length, fecha: fechaCorta(new Date().toISOString()),
    });
    descargar(`${a.nombre}.zip`, zipBytes(a.archivos));
    bajado = true;
    void track('prompt_copied', { stage: group.stage, version: pack.version, ref: 'asistente-grupo' });
  }

  async function toggle(d: DimNum) {
    const on = chosen.includes(d);
    chosen = on ? chosen.filter(x => x !== d) : [...chosen, d];
    await db.savePlan(id, $state.snapshot(chosen));
    if (!on) void track('measure_added', { stage: group?.stage, version: pack.version, ref: measure(d)?.key ?? `dim:${d}` });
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

  <div class="aviso">Toda adaptación es útil para toda la clase. Las medidas de este plan se aplican a todo el grupo: nadie queda señalado y se benefician también quienes no tienen ninguna necesidad reconocida.</div>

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
        <Hexagono mode="grupo" sectors={summary.map(s => ({ label: pack.dimensions.find(d => d.num === s.dim)?.short_name ?? '', kind: kind(s.dim), ratio: s.ratio }))} />
      </section>
      <div style="display:flex;flex-direction:column;gap:16px;min-width:0">
        <section class="tarjeta">
          <h3>Cómo se reparte la clase</h3>
          {#each summary as s (s.dim)}
            {@const n = profiles.length}
            <div class="fila">
              <span class="nombre"><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</span>
              <span class="barra" role="img" aria-label={`${s.distribution[1]} sin apoyo, ${s.distribution[2]} apoyo puntual, ${s.distribution[3]} sistemático, ${s.distribution[4]} con orientación`}>
                <span style:width={`${s.distribution[2] / n * 100}%`} style:background={kind(s.dim) === 'enhancer' ? '#F6C98B' : '#9FB0EC'}></span>
                <span style:width={`${s.distribution[3] / n * 100}%`} style:background={kind(s.dim) === 'enhancer' ? '#E08600' : '#3D5AD6'}></span>
                <span style:width={`${s.distribution[4] / n * 100}%`} style:background="#252B54"></span>
              </span>
              <span class="muted cuantos">{s.need} · {pct(s.ratio)}</span>
            </div>
          {/each}
          <span class="muted" style="font-size:12px">Barra: alumnos con apoyo puntual (claro), sistemático (intenso) o con orientación (oscuro).{pack.dimensions.some(d => d.kind === 'enhancer') ? ' En ámbar, alumnos que necesitan reto.' : ''}</span>
        </section>
      </div>
    </div>

    <h2>Medidas para toda la clase</h2>
    <span class="muted" style="margin-top:-12px">Ordenadas por número de alumnos que las necesitan. Añade al plan las que vayas a aplicar: tu asistente de Copilot las tendrá en cuenta.</span>
    <div class="medidas">
      {#each ranked as s (s.dim)}
        {@const m = measure(s.dim)}
        {@const on = chosen.includes(s.dim)}
        <article class="medida" class:on>
          <div class="botonera">
            <strong><span class="punto" style:background={colorDim(s.dim)}></span>{dimName(pack, s.dim)}</strong>
            <span class="chip" class:revisar={s.priority === 'Reto' || s.priority === 'Prioridad media'} class:gris={s.priority === 'Prioridad baja'}>{s.priority}</span>
            <span class="muted" style="margin-left:auto">Beneficia a <strong>{s.need}</strong> · {pct(s.ratio)}</span>
          </div>
          {#if m}
            <div class="bloque"><span class="etq ok">En el aula</span><span>{m.classroom}</span></div>

          {:else}
            <span class="muted">Medida pendiente de redactar en esta versión del contenido.</span>
          {/if}
          <button type="button" class="btn peq no-print" class:primario={on} class:secundario={!on} onclick={() => toggle(s.dim)}>{on ? '✓ En el plan de aula' : 'Añadir al plan de aula'}</button>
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
        <h2>Tu asistente Prisma LEdui en Copilot</h2>
        <p>Llévate el plan a Copilot y transforma todo esto con IA. Tu asistente de <b>{group.name}</b>:</p>
        <ul class="sabe">
          <li>responde sobre tu plan de clase: qué necesidades hay en tu aula y por dónde empezar;</li>
          <li>adapta tus explicaciones, textos, tareas y exámenes para toda la clase;</li>
          <li>crea materiales de apoyo: glosarios, agendas, pictogramas, esquemas, imágenes…;</li>
          <li>te avisa de qué materiales les vendrán especialmente bien a algunos alumnos. Quiénes son lo ves aquí, en Prisma LEdui: el asistente no lleva nombres ni números de lista.</li>
        </ul>
        <button type="button" class="btn bajar-as" onclick={bajarAsistente}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 10.5l5 5 5-5M5 20h14"/></svg>
          {bajado ? 'Descargado · descargar otra vez' : 'Descargar mi asistente para Copilot'}</button>
        <span class="muted nombre-as">{nombreAsistente(group.name)}.zip · si cambias el plan, descárgalo y súbelo de nuevo</span>
      </div>
    </div>
    <ComoInstalar />
  </section>
  {/if}
{/if}

<style>
  .punto { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; vertical-align: 1px; }
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; align-items: start; }
  .tarjeta { border: 1px solid var(--linea); border-radius: 14px; padding: 18px; display: flex; flex-direction: column; gap: 10px; }
  .fila { display: flex; align-items: center; gap: 10px; font-size: 13px; }
  .fila .nombre { width: 200px; flex-shrink: 0; }
  .barra { flex: 1; display: flex; height: 12px; border-radius: 4px; overflow: hidden; background: #EEF0F6; }
  .cuantos { width: 80px; text-align: right; font-size: 13px; }
  .medidas { display: grid; grid-template-columns: repeat(auto-fit, minmax(360px, 1fr)); gap: 16px; }
  .medida { border: 2px solid var(--linea); border-radius: 14px; padding: 16px 18px; display: flex; flex-direction: column; gap: 12px; align-items: flex-start; }
  .medida .botonera { width: 100%; }
  .medida.on { border-color: var(--azul); box-shadow: 0 4px 14px rgba(61,90,214,.12); }
  .bloque { display: flex; gap: 10px; align-items: flex-start; font-size: 14px; }
  .etq { font-size: 12px; font-weight: 700; padding: 3px 8px; border-radius: 6px; background: var(--bruma); color: #2A3FA8; flex-shrink: 0; }
  .etq.ok { background: var(--hoja-fondo); color: var(--hoja-osc); }
  .copilot-hab { display: flex; flex-direction: column; gap: 14px; margin-top: 10px; padding: 22px; border-radius: 16px; background: linear-gradient(180deg, #F2F4FD, #FFF 70%); border: 1px solid #DCE2F6; }
  .cab-hab h2 { margin: 0 0 4px; }
  .asistente { display: flex; gap: 20px; align-items: flex-start; }
  .logo-as { border-radius: 18px; box-shadow: 0 6px 18px rgba(28,42,80,.18); flex-shrink: 0; }
  .sabe { margin: 8px 0 14px; padding-left: 20px; display: flex; flex-direction: column; gap: 4px; font-size: 15px; color: var(--tinta); }
  .bajar-as { background: var(--marino); color: #FFF; border-radius: 999px; min-height: 50px; padding: 0 26px; font-size: 16px; font-weight: 700; gap: 10px; display: inline-flex; align-items: center; }
  .bajar-as:hover { background: var(--azul-jccm); }
  .nombre-as { display: block; margin-top: 6px; font-size: 12.5px; }
  @media (max-width: 640px) { .asistente { flex-direction: column; } }
  .cab-hab p { margin: 0; color: var(--gris); font-size: 15px; }
  @media print { .medida:not(.on) { display: none; } .copilot-hab { display: none; } }
</style>
