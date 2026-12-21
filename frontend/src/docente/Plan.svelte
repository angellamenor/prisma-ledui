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
  const ETIQUETA = ['', 'LEdui base', 'Refuerzo puntual', 'Refuerzo sistemático', 'Con orientación'];
  let pestana = $state<'aula' | 'ia'>('aula');
  const dimCorto = (d: DimNum) => pack.dimensions.find(x => x.num === d)?.short_name ?? '';
  // La base LEdui, escrita para el docente (las reglas del contenido están redactadas como criterio)
  const BASE: Record<number, string> = {
    1: 'Explica y escribe con frases cortas, una idea por frase y palabras cotidianas. Aclara los tecnicismos y evita ironías, frases hechas o dobles sentidos.',
    2: 'Da las instrucciones en pasos numerados, una acción por paso, y deja claro por dónde se empieza.',
    3: 'Organiza cada explicación con un inicio, un desarrollo y un cierre, y termina recordando lo más importante.',
    4: 'Usa un tono cercano, reconoce el esfuerzo y presenta el error como parte del aprendizaje. Avisa antes de lo difícil o de lo nuevo.',
    5: 'Prepara las tareas para que puedan hacerse sin tener que preguntarte: deja por escrito las dudas más habituales.',
    6: 'Al empezar, cuenta qué se va a aprender, qué hay que entregar, cómo se evaluará y cuánto tiempo llevará.',
    7: 'En el trabajo en grupo, reparte roles claros por escrito, empieza por parejas y ofrece una alternativa individual equivalente.',
    8: 'Incluye preguntas abiertas o pequeños dilemas que no tengan una única respuesta correcta.',
    9: 'Conecta lo que se aprende con situaciones reales y explica para qué sirve.',
    10: 'Acompaña las explicaciones con esquemas, pictogramas o imágenes, y ofrece otros formatos, como el audio.',
  };
  // Todas las medidas en una sola lista: primero los refuerzos del grupo, después la base LEdui
  const medidas = $derived.by(() => {
    const refuerzos = ranked.filter(x => nivelPlan(x) >= 2).flatMap(x => {
      const nv = nivelPlan(x); const m = measure(x.dim);
      return [
        ...(m ? [{ id: `m${x.dim}`, dim: x.dim, nivel: nv, texto: m.classroom }] : []),
        ...pautas(x.dim, nv).map((t, k) => ({ id: `p${x.dim}-${k}`, dim: x.dim, nivel: nv, texto: t })),
        ...(nv === 4 ? [{ id: `o${x.dim}`, dim: x.dim, nivel: 4, texto: 'Coordina con orientación: hay alumnado que necesita más de lo que el aula puede dar.' }] : []),
      ];
    });
    const base = [...summary].sort((a, b) => a.dim - b.dim).flatMap(x => reglasDim(x.dim).map(r => ({ id: `b${r.num}`, dim: x.dim, nivel: 1, texto: BASE[r.num] ?? r.description })));
    return [...refuerzos, ...base];
  });
  // Agrupadas por dimensión, en el orden de siempre (Lingüística → Implicación)
  const porDim = $derived([...summary].sort((a, b) => a.dim - b.dim).map(x => ({ dim: x.dim, nivel: nivelPlan(x), medidas: medidas.filter(m => m.dim === x.dim) })));
  let dimSel = $state<DimNum>(1);
  // Al abrir, la primera dimensión que tenga refuerzo
  let elegida = false;
  $effect(() => { if (!elegida && porDim.length) { elegida = true; dimSel = (porDim.find(g => g.nivel >= 2) ?? porDim[0]!).dim; } });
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
      perfiles: rows.flatMap(r => (r.profile ? [{ ...r.profile.adjusted }] : [])),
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
    </div>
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
              <thead><tr><th>Dimensión</th><th title="LEdui base">1</th><th title="Apoyo puntual">2</th><th title="Apoyo sistemático">3</th><th title="Con orientación">4</th></tr></thead>
              <tbody>
                {#each summary as s (s.dim)}
                  <tr>
                    <td><span class="punto" style:background={colorDim(s.dim)}></span>{dimCorto(s.dim)}</td>
                    {#each [1, 2, 3, 4] as l (l)}<td class="cifra-n" class:cero={!(s.distribution as Record<number, number>)[l]}>{(s.distribution as Record<number, number>)[l] ?? 0}</td>{/each}
                  </tr>
                {/each}
              </tbody>
            </table>
          </div>
          <span class="muted" style="font-size:12px">Alumnos en cada nivel: 1 Base · 2 Puntual · 3 Sistemático · 4 Orientación.</span>
        </section>
      </div>
    </div>

    <h2>Medidas para toda la clase</h2>
    <div class="pestanas no-print" role="tablist" aria-label="Medidas para toda la clase">
      <button type="button" role="tab" aria-selected={pestana === 'aula'} class:on={pestana === 'aula'} onclick={() => (pestana = 'aula')}>Orientaciones a aplicar</button>
      <button type="button" role="tab" aria-selected={pestana === 'ia'} class:on={pestana === 'ia'} onclick={() => (pestana = 'ia')}><img class="copilot-tab" src="copilot.png" alt="" width="20" height="20">Apoyo IA</button>
    </div>

    <div class="panel-pestana" class:oculta={pestana !== 'aula'} role="tabpanel">
      <div class="cab-medidas">
        <p class="muted intro-medidas">Elige una dimensión para ver qué poner en práctica con todo el grupo: primero los refuerzos que necesita esta clase y después la base LEdui.</p>
        <button type="button" class="imprimir no-print" onclick={() => print()}>
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9V3h12v6M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
          Imprimir el plan</button>
      </div>
      <div class="dims no-print" role="tablist" aria-label="Dimensiones">
        {#each porDim as g (g.dim)}
          <button type="button" role="tab" class="dim-b" class:on={dimSel === g.dim} aria-selected={dimSel === g.dim} style:--c={colorDim(g.dim)} onclick={() => (dimSel = g.dim)}>
            <span class="punto-dim" aria-hidden="true"></span>{dimCorto(g.dim)}</button>
        {/each}
      </div>
      {#each porDim as g (g.dim)}
        <section class="grupo-dim" class:oculta={dimSel !== g.dim} style:--c={colorDim(g.dim)}>
          <h3 class="solo-print">{dimName(pack, g.dim)} · {ETIQUETA[g.nivel]}</h3>
          <ul class="lista-medidas">
            {#each g.medidas as m (m.id)}
              <li class="medida-item" style:--c={colorDim(m.dim)}>
                <span class="texto-medida">{m.texto}</span>
                <span class="etq-nivel" class:base={m.nivel === 1}>{ETIQUETA[m.nivel]}</span>
              </li>
            {/each}
          </ul>
        </section>
      {/each}
    </div>

    <div class="panel-pestana no-print" class:oculta={pestana !== 'ia'} role="tabpanel">
  <section class="copilot-hab">
    <div class="asistente">
      <img src="copilot.png" alt="Microsoft Copilot" width="64" height="64" class="logo-as">
      <div class="cab-hab">
        <h2>Tu mejor aliado para llevar el plan al aula</h2>
        <p>Prisma LEdui dispone de un agente de inteligencia artificial desarrollado en Microsoft Copilot que te ayuda a poner en práctica tu plan de clase.</p>
        <h3 class="paso-as">1. Descarga tu plan de clase</h3>
        <div class="botones-as">
          <button type="button" class="btn bajar-as" onclick={bajarPlan}>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 10.5l5 5 5-5M5 20h14"/></svg>
            {bajado ? 'Plan descargado · descargar otra vez' : 'Descargar plan de clase'}</button>
        </div>
        <span class="muted nombre-as">{archivoPlan(group.name)}. Si cambia el plan, descárgalo de nuevo.</span>
        <h3 class="paso-as">2. Llévalo a Copilot</h3>
        <p>Sube el plan al agente Prisma LEdui y empieza a trabajar con él:</p>
        <ul class="sabe">
          <li><b>Consulta tu plan:</b> resuelve dudas y descubre por dónde empezar.</li>
          <li><b>Adapta materiales:</b> explicaciones, textos, actividades y exámenes.</li>
          <li><b>Crea recursos:</b> pictogramas, glosarios, agendas visuales, esquemas e imágenes.</li>
          <li><b>Personaliza los apoyos:</b> identifica qué recursos pueden ayudar especialmente a determinados alumnos.</li>
        </ul>
        {#if AGENTE_COPILOT}
          <div class="botones-as"><a class="btn abrir-as" href={AGENTE_COPILOT} target="_blank" rel="noopener"><img src="copilot.png" alt="" width="20" height="20">Abrir el agente Prisma LEdui ↗</a></div>
        {:else}
          <span class="muted nombre-as">En Copilot, busca el agente "Prisma LEdui" en Agentes y sube el plan al empezar.</span>
        {/if}
        <p class="lema-as"><b>Del plan a la acción, con la IA como aliada de tu trabajo docente.</b></p>
      </div>
    </div>
  </section>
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

{/if}

<style>
  .punto { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; vertical-align: 1px; }
  /* El hexágono manda: ocupa la mayor parte; la tabla, compacta, a su lado */
  .dos { display: grid; grid-template-columns: minmax(0, 1.75fr) minmax(250px, 1fr); gap: 20px; align-items: start; }
  @media (max-width: 860px) { .dos { grid-template-columns: 1fr; } }
  .niveles-grupo th, .niveles-grupo td { padding: 8px 6px; }
  .tarjeta { border: 1px solid var(--linea); border-radius: 14px; padding: 18px; display: flex; flex-direction: column; gap: 10px; }
  .copilot-hab { display: flex; flex-direction: column; gap: 14px; margin-top: 10px; padding: 22px; border-radius: 16px; background: linear-gradient(180deg, #F2F4FD, #FFF 70%); border: 1px solid #DCE2F6; }
  .cab-hab h2 { margin: 0 0 4px; }
  .niveles-grupo td, .niveles-grupo th { text-align: center; }
  .niveles-grupo td:first-child, .niveles-grupo th:first-child { text-align: left; }
  .cifra-n { font-weight: 700; font-variant-numeric: tabular-nums; color: var(--marino); }
  .cifra-n.cero { color: #C3C7D4; font-weight: 400; }
  .asistente { display: flex; gap: 20px; align-items: flex-start; }
  .logo-as { flex-shrink: 0; object-fit: contain; }
  .sabe { margin: 6px 0 4px; padding-left: 20px; display: flex; flex-direction: column; gap: 4px; font-size: 15px; color: var(--tinta); }
  .bajar-as { background: var(--marino); color: #FFF; border-radius: 999px; min-height: 50px; padding: 0 26px; font-size: 16px; font-weight: 700; gap: 10px; display: inline-flex; align-items: center; }
  .bajar-as:hover { background: var(--azul-jccm); }
  .botones-as { display: flex; gap: 10px; flex-wrap: wrap; }
  .abrir-as { background: #FFF; color: var(--marino); border: 2px solid var(--marino); border-radius: 999px; min-height: 50px; padding: 0 22px; font-size: 16px; font-weight: 700; display: inline-flex; align-items: center; text-decoration: none; }
  .abrir-as:hover { background: #F2F4FD; }
  .nombre-as { display: block; margin-top: 6px; font-size: 12.5px; }
  @media (max-width: 640px) { .asistente { flex-direction: column; } }
  .cab-hab p { margin: 0; color: var(--gris); font-size: 15px; }
  .pestanas { display: flex; gap: 6px; border-bottom: 2px solid var(--linea); margin-top: -8px; }
  .pestanas button { font: inherit; font-size: 15.5px; font-weight: 500; padding: 10px 18px; border: 0; background: none; color: var(--gris); cursor: pointer; border-bottom: 3px solid transparent; margin-bottom: -2px; }
  .pestanas button { display: inline-flex; align-items: center; gap: 8px; }
  .copilot-tab { width: 20px; height: 20px; }
  .paso-as { margin: 14px 0 0; font-size: 17px; color: var(--marino); }
  .lema-as { margin: 14px 0 0; color: var(--marino); }
  .abrir-as { display: inline-flex; align-items: center; gap: 8px; }
  .pestanas button.on { color: var(--marino); border-bottom-color: var(--azul-jccm); font-weight: 700; }
  .panel-pestana.oculta { display: none; }
  .intro-medidas { margin: 0 0 10px; font-size: 14px; }
  .cab-medidas { display: flex; align-items: flex-start; gap: 16px; justify-content: space-between; margin-top: 12px; }
  .imprimir { flex-shrink: 0; display: inline-flex; align-items: center; gap: 6px; font: inherit; font-size: 13px; color: var(--gris); background: none; border: 1px solid var(--linea); border-radius: 999px; padding: 5px 12px; cursor: pointer; }
  .imprimir:hover { color: var(--azul-jccm); border-color: var(--azul-jccm); }
  .dims { display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 8px; margin: 6px 0 14px; }
  @media (max-width: 760px) { .dims { grid-template-columns: repeat(3, minmax(0, 1fr)); } }
  .dim-b { display: inline-flex; align-items: center; justify-content: center; gap: 7px; padding: 7px 10px; border-radius: 999px; font: inherit; font-size: 14px; cursor: pointer;
    background: #FFF; border: 1px solid var(--linea); color: var(--gris); }
  .dim-b:hover { border-color: var(--c); color: var(--marino); }
  .dim-b.on { border-color: var(--c); background: color-mix(in srgb, var(--c) 10%, #FFF); color: var(--marino); font-weight: 600; }
  .punto-dim { width: 9px; height: 9px; border-radius: 50%; background: var(--c); flex-shrink: 0; }
  .grupo-dim.oculta { display: none; }
  .lista-medidas { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 8px; }
  .medida-item { display: grid; grid-template-columns: 1fr auto; align-items: center; gap: 14px; padding: 12px 16px; border-radius: 12px; background: #FFF; border: 1px solid var(--linea); border-left: 5px solid var(--c); }
  .texto-medida { font-size: 15px; line-height: 1.5; color: var(--tinta); }
  .etq-nivel { font-size: 11.5px; font-weight: 700; color: var(--marino); background: #E9ECF8; padding: 3px 10px; border-radius: 999px; white-space: nowrap; }
  .etq-nivel.base { background: transparent; color: var(--gris); border: 1px solid var(--linea); font-weight: 500; }
  @media (max-width: 760px) { .medida-item { grid-template-columns: 1fr; gap: 6px; } }
  @media print { .panel-pestana.oculta, .grupo-dim.oculta { display: block; } .copilot-hab { display: none; } .grupo-dim h3 { margin: 14px 0 6px; } }
</style>
