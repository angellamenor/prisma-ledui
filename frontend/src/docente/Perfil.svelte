<script lang="ts">
  import { db, type Adjustments, type Group, type Observation, type Teacher, type TestResult } from '../lib/db';
  import { alumnoArchivo, fechaArchivo, fechaCorta, nombreArchivo, nombreCorto } from '../lib/nombres';
  import CabeceraImpresion from './CabeceraImpresion.svelte';
  import { packVersion, dimName, type FullPack } from '../lib/content';
  import { track } from '../lib/usage';
  import { activeCoexistence, isProvisional, level4Dims, sheetsFor, type DimNum, type Level, type Profile } from '../engine';
  import Hexagono from './Hexagono.svelte';
  import { colorDim } from './colores';
  import { habilidadesPara } from '../lib/habilidades';
  import IconoApoyo from './IconoApoyo.svelte';
  import { buildProfile, registrarMomento } from './profiles';
  import { claveMomento, momentoDe, valorarConOrientacion, type Seguimiento } from '../engine';

  let { id, num, pack: currentPack }: { id: string; num: number; pack: FullPack } = $props();

  const DIMS: DimNum[] = [1, 2, 3, 4, 5, 6];
  let group = $state<Group | null>(null);
  let result = $state<TestResult | null>(null);
  let obs = $state<Observation | null>(null);
  let adj = $state<Adjustments>({ adjusted: {}, reviewed: [] });
  let pack = $state<FullPack | null>(null);
  let groupTimes = $state<number[]>([]);
  let teacher = $state<Teacher | null>(null);
  db.teacher().then(t => (teacher = t ?? null));

  async function load() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    result = (await db.result(id, num)) ?? null;
    obs = (await db.observation(id, num)) ?? null;
    adj = await db.adjustments(id, num);
    pack = result && result.version !== currentPack.version ? await packVersion(result.version).catch(() => currentPack) : currentPack;
    const times: number[] = [];
    for (const s of group?.students ?? []) {
      const r = await db.result(id, s.num);
      if (r) times.push(Object.values(r.telemetry ?? {}).reduce((a, t) => a + t.ms, 0));
    }
    groupTimes = times;
  }
  load();

  const student = $derived(group?.students.find(s => s.num === num));

  // Identificación al imprimir: fechas de la prueba y nombre de archivo
  const fechas = $derived([result ? `test ${fechaCorta(result.receivedAt)}` : '', obs ? `observación ${fechaCorta(obs.updatedAt)}` : '']
    .filter(Boolean).join(' · ') || '—');
  const ultima = $derived([result?.receivedAt, obs?.updatedAt].filter((x): x is string => !!x).sort().at(-1) ?? new Date().toISOString());
  const archivo = $derived(student && group
    ? [alumnoArchivo(student.nombre), nombreArchivo(group.name, teacher?.centro, fechaArchivo(ultima))].join('_')
    : 'Perfil');

  const profile = $derived.by((): Profile | null => {
    if (!group || !student || !pack) return null;
    return buildProfile(pack, group, student, result, obs, adj);
  });

  // Seguimiento del curso: niveles por momento y regla "valorar con orientación"
  let seg = $state<Seguimiento>({});
  $effect(() => {
    const p = profile, g = group, st = student, pk = pack;
    if (!p || !g || !st || !pk) return;
    registrarMomento(pk, g, st, result, obs, $state.snapshot(adj), p).then(x => (seg = x));
  });
  const orientacion = $derived(pack ? valorarConOrientacion(pack, seg) : null);
  const momentoActual = $derived(momentoDe(new Date()));
  const sinBarreras = $derived(!!profile && !!pack && pack.dimensions.filter(d => d.kind === 'support').every(d => profile!.adjusted[d.num] === 1));

  async function persist() { await db.saveAdjustments(id, num, $state.snapshot(adj)); }

  async function setLevel(d: DimNum, l: Level) {
    if (!profile || !pack) return;
    if (l === 4 && !confirm('El nivel 4 solo se activa junto con orientación. ¿Lo habéis acordado tutor y orientador?')) return;
    const before = profile.adjusted[d];
    adj.adjusted[d] = l;
    await persist();
    void track(l > before ? 'level_adjusted_up' : 'level_adjusted_down', { stage: group?.stage, version: pack.version, ref: `dim:${d}` });
  }
  async function reviewed(d: DimNum) { if (!adj.reviewed.includes(d)) adj.reviewed.push(d); await persist(); }
  const reasonText = { level3: 'Nivel 3', discrepancy: 'el alumno informa de necesidades no observadas', possible_l4: 'posible nivel 4' } as const;
  const fmt = (ms: number) => (ms < 60000 ? `${Math.round(ms / 1000)} s` : `${Math.round(ms / 60000)} min`);
  const totalMs = $derived(result ? Object.values(result.telemetry ?? {}).reduce((a, t) => a + t.ms, 0) : 0);
  const listens = $derived(result ? Object.values(result.telemetry ?? {}).filter(t => t.listens > 0).length : 0);
  const nItems = $derived(result ? Object.keys(result.telemetry ?? {}).length : 0);
  const median = $derived.by(() => {
    if (groupTimes.length < 3) return null;
    const s = [...groupTimes].sort((a, b) => a - b);
    return s[Math.floor(s.length / 2)]!;
  });
  const sheets = $derived(profile ? sheetsFor(profile).map(x => ({ ...x, sheet: pack?.sheets?.find(s => s.dimension === x.dim && s.level === x.level) })) : []);
  const l4 = $derived(profile ? level4Dims(profile) : []);
  const coex = $derived(profile && pack ? activeCoexistence(pack, profile) : []);
  const optionText = (key: string, sort: number | null | undefined) =>
    sort == null ? 'Sin respuesta' : pack?.test_items.find(i => i.key === key)?.options.find(o => o.sort === sort)?.text ?? '—';
  const freqText = (v: number | undefined) => v === undefined ? '—' : pack?.frequency.find(f => f.value === v)?.label ?? String(v);
</script>

{#if !profile || !group || !student || !pack}
  <p class="muted">Cargando…</p>
{:else}
  <div>
    <div class="botonera no-print">
      <a href={`#/grupo/${id}`}>← {group.name}</a>
    </div>
    <div class="botonera"><h1><span class="no-print">{nombreCorto(student.nombre)}</span><span class="solo-print">Perfil de {nombreCorto(student.nombre)}</span></h1>
    </div>
    <span class="muted">{result ? 'prueba recibida' : 'sin prueba del alumno: cuenta solo tu observación'} · {obs ? 'observación hecha' : 'observación pendiente'} · contenido {pack.version}</span>
  </div>

  {#if orientacion?.activa}
    <div class="aviso revisar" role="status">
      <strong>Este perfil muestra barreras persistentes en varias áreas. Se recomienda comentarlo con el equipo de orientación (Decreto 85/2018, art. 19).</strong>
      <span>Áreas: {orientacion.dims.map(d => dimName(pack!, d)).join(', ')}, en las dos aplicaciones del curso {orientacion.curso}.</span>
    </div>
  {/if}

  <CabeceraImpresion titulo="Perfil del alumno" {archivo} filas={[
    ['Alumno', `${nombreCorto(student.nombre)} · n.º ${student.num}`],
    ['Grupo', `${group.name} · ${pack.stages.find(s => s.code === group!.stage)?.name ?? group.stage}`],
    ['Fecha de la prueba', fechas],
  ]} />

  <div class="dos">
    <section class="tarjeta">
      <Hexagono sectors={pack.dimensions.map(d => ({ label: d.short_name, kind: d.kind, level: profile.adjusted[d.num], provisional: isProvisional(profile, d.num) }))} />
    </section>

    <section class="tarjeta">
      <h3>Niveles por dimensión</h3>
      <div class="scroll-x">
      <table class="tabla">
        <thead><tr><th>Dimensión</th><th>Nivel</th><th></th></tr></thead>
        <tbody>
          {#each profile.dims as d (d.dim)}
            {@const lvl = profile.adjusted[d.dim]}
            {@const prov = isProvisional(profile, d.dim)}
            {@const rv = profile.review.find(r => r.dim === d.dim)}
            <tr>
              <td><span class="punto" style:background={colorDim(d.dim)}></span>{pack.dimensions.find(x => x.num === d.dim)?.short_name ?? dimName(pack, d.dim)}</td>
              <td style="white-space:nowrap">
                <span class="nivel n{lvl}" title={`Alumno ${d.student ? d.student.level : '—'} · docente ${d.teacher ? d.teacher.level : '—'}${prov ? ' · provisional' : ''}`}>{lvl}</span>
                {#if rv}<span class="alerta" title={`Revisar: ${reasonText[rv.reason]}`} aria-label={`Revisar: ${reasonText[rv.reason]}`}>!</span>{/if}
                {#if lvl !== d.measured}<span class="muted" style="font-size:12px"> (medido {d.measured})</span>{/if}
              </td>
              <td class="ajuste">
                <button type="button" class="btn secundario peq" aria-label="Bajar nivel" disabled={lvl <= 1} onclick={() => setLevel(d.dim, (lvl - 1) as Level)}>−</button>
                <button type="button" class="btn secundario peq" aria-label="Subir nivel" disabled={lvl >= (pack.dimensions.find(x => x.num === d.dim)?.kind === 'enhancer' ? 3 : 4)} onclick={() => setLevel(d.dim, (lvl + 1) as Level)}>+</button>
                {#if profile.review.some(r => r.dim === d.dim)}
                  <button type="button" class="revisado" onclick={() => reviewed(d.dim)}>¿Revisado?</button>
                {/if}
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
      </div>
      {#if result}
        <div class="aviso" style="margin-top:4px">
          <span>Tiempo total {fmt(totalMs)}{median !== null ? ` (mediana del grupo: ${fmt(median)})` : ''} · usó "Escuchar" en {listens} de {nItems} preguntas. Información de contexto: no cuenta en el nivel.</span>
        </div>
      {/if}
    </section>
  </div>

  <div class="seguimiento muted">
    <span>Seguimiento del curso {momentoActual.curso}:</span>
    <span>1.ª aplicación (septiembre a diciembre) {seg[claveMomento({ curso: momentoActual.curso, m: 1 })] ? '· registrada' : '· pendiente'}</span>
    <span>2.ª aplicación (enero a junio) {seg[claveMomento({ curso: momentoActual.curso, m: 2 })] ? '· registrada' : '· pendiente'}</span>
  </div>
  {#if sinBarreras}
    <div class="aviso">Ahora mismo este perfil no muestra barreras en el aula. Eso no descarta dificultades: el seguimiento continúa en el día a día y en la siguiente aplicación del curso.</div>
  {/if}

  {#if coex.length}
    <div class="aviso revisar">{#each coex as c (c.key)}<span>{c.effect}</span>{/each}</div>
  {/if}

  {#if sheets.length}
    <div class="cab-fichas"><h2>Fichas de actuación</h2>
      <button type="button" class="imprimir no-print" onclick={() => print()}>
        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 9V3h12v6M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
        Imprimir el perfil</button></div>
    {#each sheets as s (s.dim)}
      <section class="panel ficha" style:--c={colorDim(s.dim)}>
        <div class="botonera"><h3>{dimName(pack, s.dim)}</h3><span class="nivel n{s.level}">{s.level}</span>
          <span class="muted">{s.level === 2 ? 'Cuándo intervenir: en momentos concretos' : 'Apoyo sistemático: en todas las sesiones'}</span></div>
        {#if s.sheet}
          <div class="fichas">
            <div class="bloque">
              <strong>En el aula</strong>
              <ol>{#each s.sheet.classroom as t, i (i)}<li>{t}</li>{/each}</ol>
            </div>
            <div class="bloque">
              <strong>Con apoyo IA</strong>
              <p class="refuerzo">Además de lo incluido en el <a href={`#/plan/${id}`}>plan para toda la clase</a>, a este alumno le vendrán especialmente bien estos materiales de apoyo, que puedes crear con el agente Prisma LEdui:</p>
              <ul class="mats">{#each habilidadesPara(pack, s.sheet.prompts, s.dim) as h (h.nombre)}
                <li><IconoApoyo clave={h.clave} dim={h.dim} size={44} /><span><b>{h.titulo}</b><small>{h.resumen}</small></span></li>
              {/each}</ul>
            </div>
          </div>
        {:else}
          <p class="muted" style="margin:0">Ficha pendiente de redactar en esta versión del contenido.</p>
        {/if}
      </section>
    {/each}
  {:else}
    <div class="aviso ok">Sin fichas individuales: sus necesidades quedan cubiertas por el plan para toda la clase.</div>
    <div class="cab-fichas" style="justify-content:flex-end"><button type="button" class="imprimir no-print" onclick={() => print()}>Imprimir el perfil</button></div>
  {/if}

  {#if l4.length}
    <section class="panel" style="border-left:4px solid var(--noche)">
      <h2>Resumen funcional para orientación</h2>
      {#each l4 as d (d)}
        {@const items = pack.test_items.filter(i => i.dimension_num === d && i.stages.includes(group!.stage))}
        {@const oitems = pack.observation_items.filter(i => i.dimension_num === d && i.stages.includes(group!.stage))}
        <h3>{dimName(pack, d)}</h3>
        <div class="fichas">
          <div class="bloque"><strong>Lectura del alumno</strong>
            {#if result}<ul>{#each items as it (it.key)}<li>{it.prompt.split('.')[0]}: <em>{optionText(it.key, result.answers[it.key])}</em></li>{/each}</ul>{:else}<span class="muted">Sin test del alumno.</span>{/if}
          </div>
          <div class="bloque"><strong>Lectura del tutor</strong>
            <ul>{#each oitems as it (it.key)}<li>{it.text} <em>{freqText(obs?.answers[it.key])}</em></li>{/each}</ul>
          </div>
        </div>
      {/each}
      <label class="campo">Observaciones del tutor (opcional) · No incluyas diagnósticos ni datos clínicos
        <textarea rows="4" bind:value={adj.notes} onchange={persist}></textarea></label>
      <span class="muted" style="font-size:13px">Resumen funcional de necesidades en el aula. No es un diagnóstico ni una evaluación psicopedagógica.</span>
    </section>
  {/if}
{/if}

<style>
  .seguimiento { display: flex; gap: 6px 14px; flex-wrap: wrap; font-size: 13px; }
  /* El hexágono manda: ocupa la mayor parte; la tabla, compacta, a su lado */
  .dos { display: grid; grid-template-columns: minmax(0, 1.6fr) minmax(280px, 1fr); gap: 20px; align-items: start; }
  @media (max-width: 860px) { .dos { grid-template-columns: 1fr; } }
  .punto { display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 8px; vertical-align: 1px; }
  .ficha { border-left: 8px solid var(--c); }
  .tarjeta { border: 1px solid var(--linea); border-top: 6px solid var(--marino); border-radius: 14px; padding: 18px; display: flex; flex-direction: column; gap: 12px; min-width: 0; }
  .fichas { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 16px; }
  .bloque { background: #FFF; padding: 16px; display: flex; flex-direction: column; gap: 10px; }
  .bloque ol, .bloque ul { margin: 0; padding-left: 20px; display: flex; flex-direction: column; gap: 6px; }
  .revisado { font: inherit; font-size: 12px; padding: 2px 10px; border-radius: 999px; border: 1px solid #E0A93A; background: #FFF; color: #8A5A00; cursor: pointer; }
  .revisado:hover { background: #FFF6E5; }
  .refuerzo { margin: 0; font-size: 14px; color: var(--tinta); line-height: 1.5; }
  .alerta { display: inline-flex; align-items: center; justify-content: center; width: 20px; height: 20px; margin-left: 6px; border-radius: 50%; background: #E8A317; color: #FFF; font-weight: 800; font-size: 13px; vertical-align: middle; cursor: help; }
  .mats { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 10px; }
  .mats li { display: flex; align-items: center; gap: 12px; }
  .mats li span { display: flex; flex-direction: column; font-size: 14px; line-height: 1.35; }
  .mats small { color: var(--gris); font-size: 13px; }
  .cab-fichas { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
  .imprimir { display: inline-flex; align-items: center; gap: 6px; font: inherit; font-size: 13px; color: var(--gris); background: none; border: 1px solid var(--linea); border-radius: 999px; padding: 5px 12px; cursor: pointer; }
  .imprimir:hover { color: var(--azul-jccm); border-color: var(--azul-jccm); }
  .ajuste { white-space: nowrap; }
  .ajuste :global(.btn.peq) { min-width: 30px; min-height: 30px; padding: 0; }
  .ajuste .revisado { display: block; margin-top: 4px; }
</style>
