<script lang="ts">
  import { nombreCorto } from '../lib/nombres';
  // Test del alumnado en papel, para centros donde no se usan dispositivos en el aula.
  // 1. Imprimir: una hoja por alumno (solo su número de lista), con las preguntas y las opciones en su propio orden.
  // 2. Pasar las respuestas: a mano, alumno a alumno, o pegando lo que devuelve Copilot a partir de las hojas escaneadas.
  // El orden de cada hoja sale del grupo y del número de lista, así que la app sabe qué pregunta es cada número.
  import { db, type Group } from '../lib/db';
  import { studentItems, type FullPack, type UITestItem } from '../lib/content';
  import { barajarTest } from '../alumno/barajar';
  import { registrarMomentoAlumno } from './profiles';
  import CopiarIndicacion from './CopiarIndicacion.svelte';

  let { id, pack }: { id: string; pack: FullPack } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let hechos = $state(new Set<number>());

  async function cargar() {
    group = (await db.groups()).find(g => g.id === id) ?? null;
    const h = new Set<number>();
    for (const st of group?.students ?? []) if ((await db.result(id, st.num))?.origen === 'papel') h.add(st.num);
    hechos = h;
  }
  cargar();

  const base = $derived(group ? studentItems(pack, group.stage) : []);
  const hoja = (num: number): UITestItem[] => barajarTest(base, `${id}-papel-${num}`);
  const letra = (i: number) => String.fromCharCode(65 + i);

  // ---------- pasar a mano ----------
  let num = $state<number | null>(null);
  let marcas = $state<Record<number, number>>({}); // posición de la pregunta → posición de la opción
  let aviso = $state('');
  const preguntas = $derived(num !== null ? hoja(num) : []);
  $effect(() => { if (group && num === null) num = group.students.find(s => !hechos.has(s.num))?.num ?? group.students[0]?.num ?? null; });

  async function guardar(n: number, porPosicion: Record<number, number>) {
    if (!group) return;
    const items = hoja(n);
    const answers: Record<string, number | null> = {};
    items.forEach((it, qi) => {
      const oi = porPosicion[qi];
      const op = oi !== undefined ? it.options[oi] : undefined;
      answers[it.key] = op ? op.sort : (it.options.find(o => o.sort === 9)?.sort ?? null);
    });
    if (await db.result(id, n)) await registrarMomentoAlumno(pack, group, n).catch(() => {});
    await db.saveResult(id, { num: n, version: pack.version, answers, telemetry: {}, receivedAt: new Date().toISOString(), origen: 'papel' });
    hechos = new Set([...hechos, n]);
  }

  async function guardarManual() {
    if (num === null) return;
    const faltan = preguntas.length - Object.keys(marcas).length;
    if (faltan && !confirm(`Faltan ${faltan} preguntas sin marcar. Se guardarán como "No lo sé". ¿Continuar?`)) return;
    await guardar(num, marcas);
    aviso = `Guardadas las respuestas del número ${num}.`;
    const sig = group?.students.find(s => !hechos.has(s.num));
    num = sig?.num ?? num;
    marcas = {};
  }

  // ---------- con Copilot ----------
  const indicacion = $derived(`Te adjunto hojas escaneadas de un test escolar. Cada hoja tiene un "Nº de lista" arriba y preguntas numeradas; en cada pregunta se ha rodeado o marcado una letra (A, B, C, D…).

Para cada hoja, devuelve UNA sola línea con este formato exacto:
Nº: pregunta+letra pregunta+letra …

Ejemplo: 7: 1A 2C 3B 4A

Reglas:
- Usa solo el número de lista impreso en la hoja. No escribas nombres.
- Si una pregunta no tiene marca o hay dos letras marcadas, escribe X en lugar de la letra (por ejemplo, 5X).
- Una línea por hoja, sin explicaciones ni texto adicional.`);

  let pegado = $state('');
  type Fila = { num: number; marcas: Record<number, number>; dudas: number; error?: string };
  const filas = $derived.by<Fila[]>(() => {
    if (!group) return [];
    const r: Fila[] = [];
    for (const linea of pegado.split(/\r?\n/)) {
      const m = linea.match(/^\D*?(\d+)\s*[:.\-–]\s*(.+)$/);
      if (!m) continue;
      const n = Number(m[1]);
      if (!group.students.some(s => s.num === n)) { r.push({ num: n, marcas: {}, dudas: 0, error: 'Ese número no está en el grupo' }); continue; }
      const items = hoja(n);
      const mk: Record<number, number> = {};
      for (const t of m[2]!.matchAll(/(\d+)\s*([A-Za-z])/g)) {
        const qi = Number(t[1]) - 1, oi = t[2]!.toUpperCase().charCodeAt(0) - 65;
        if (items[qi]?.options[oi]) mk[qi] = oi; // X o una letra que no existe: sin marca clara
      }
      const dudas = items.length - Object.keys(mk).length;
      r.push({ num: n, marcas: mk, dudas });
    }
    return r;
  });
  const nValidas = $derived(filas.filter(f => !f.error).length);
  let avisoCopilot = $state('');
  async function guardarPegado() {
    const validas = filas.filter(f => !f.error);
    for (const f of validas) await guardar(f.num, f.marcas);
    avisoCopilot = `Guardadas las respuestas de ${validas.length} ${validas.length === 1 ? 'estudiante' : 'estudiantes'}.`;
    pegado = '';
  }
</script>

{#if group === undefined}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div class="no-print">
    <a href={`#/grupo/${id}`}>← {group.name}</a>
    <h1>Test en papel</h1>
    <span class="muted">Para dar voz al alumnado sin usar dispositivos en el aula. {hechos.size} de {group.students.length} pasados.</span>
  </div>

  <section class="panel no-print paso">
    <h2><span class="n">1</span> Imprime las hojas</h2>
    <p>Una hoja por estudiante, con su número de lista y las preguntas en un orden distinto, para que no se copien. Puedes leer las preguntas en voz alta.</p>
    <div><button type="button" class="btn primario" onclick={() => window.print()}>Imprimir o guardar en PDF</button></div>
  </section>

  <section class="panel no-print paso">
    <h2><span class="n">2</span> Pasa las respuestas</h2>
    <div class="dos">
      <div class="modo">
        <h3>A mano</h3>
        <label class="campo">Nº de lista
          <select bind:value={num} onchange={() => { marcas = {}; aviso = ''; }}>
            {#each group.students as s (s.num)}<option value={s.num}>{s.num} · {nombreCorto(s.nombre)}{hechos.has(s.num) ? ' ✓' : ''}</option>{/each}
          </select>
        </label>
        <ol class="rejilla">
          {#each preguntas as it, qi (it.key)}
            <li>
              <span class="qn">{qi + 1}</span>
              <span class="letras" role="group" aria-label={`Pregunta ${qi + 1}`}>
                {#each it.options as o, oi (o.sort)}
                  <button type="button" aria-pressed={marcas[qi] === oi} title={o.sort === 9 ? 'No lo sé' : (o.steps ? o.label ?? '' : o.text)}
                    onclick={() => (marcas = { ...marcas, [qi]: oi })}>{letra(oi)}</button>
                {/each}
              </span>
            </li>
          {/each}
        </ol>
        <div class="acciones">
          <button type="button" class="btn primario" onclick={guardarManual}>Guardar el número {num}</button>
          {#if aviso}<span class="ok" role="status">✓ {aviso}</span>{/if}
        </div>
      </div>

      <div class="modo">
        <h3>Con Copilot, desde las hojas escaneadas</h3>
        <ol class="mini">
          <li>Copia la orientación y pégala en Copilot.</li>
          <li>Adjunta las hojas escaneadas (PDF o fotos).</li>
          <li>Pega aquí lo que te devuelva y revisa antes de guardar.</li>
        </ol>
        <CopiarIndicacion texto={indicacion} />
        <label class="campo">Respuesta de Copilot
          <textarea rows="6" bind:value={pegado} placeholder="7: 1A 2C 3B 4A …"></textarea>
        </label>
        {#if filas.length}
          <ul class="vista">
            {#each filas as f, i (i)}
              <li class:mal={!!f.error}>
                <b>Nº {f.num}</b>
                {#if f.error}{f.error}{:else}{Object.keys(f.marcas).length} respuestas{#if f.dudas} · {f.dudas} sin marca clara (se guardan como "No lo sé"){/if}{/if}
              </li>
            {/each}
          </ul>
          <div class="acciones"><button type="button" class="btn primario" onclick={guardarPegado}>Guardar {nValidas} {nValidas === 1 ? 'estudiante' : 'estudiantes'}</button></div>
        {/if}
        {#if avisoCopilot}<span class="ok" role="status">✓ {avisoCopilot}</span>{/if}
      </div>
    </div>
  </section>

  <!-- Hojas para imprimir: solo se ven al imprimir o guardar en PDF -->
  <div class="solo-print hojas">
    {#each group.students as s (s.num)}
      <article class="hoja">
        <header>
          <div><strong>Prisma LEdui · Test del alumnado</strong><span>{group.name}</span></div>
          <div class="numero">Nº de lista<b>{s.num}</b></div>
        </header>
        <p class="instr">Lee cada pregunta y rodea la letra de la respuesta que más se parece a lo que te pasa. No hay respuestas buenas ni malas.</p>
        <ol class="preguntas">
          {#each hoja(s.num) as it, qi (it.key)}
            <li>
              <span class="q"><b>{qi + 1}.</b> {it.prompt}</span>
              <ul>
                {#each it.options as o, oi (o.sort)}
                  <li><span class="circ">{letra(oi)}</span>
                    {#if o.sort === 9}No lo sé
                    {:else if o.steps}<span>{#if o.label}<b>{o.label}:&nbsp;</b>{/if}{o.steps.map((p, k) => `${k + 1}) ${p.text}`).join('  ')}</span>
                    {:else}<span>{#if o.label}<b>{o.label}:&nbsp;</b>{/if}{o.text}</span>{/if}
                  </li>
                {/each}
              </ul>
            </li>
          {/each}
        </ol>
      </article>
    {/each}
  </div>
{/if}

<style>
  .paso h2 { display: flex; align-items: center; gap: 10px; font-size: 21px; }
  .paso .n { width: 32px; height: 32px; border-radius: 50%; background: var(--naranja); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-size: 16px; }
  .paso p { margin: 0; color: var(--gris); }
  .dos { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: 24px; }
  .modo { display: flex; flex-direction: column; gap: 12px; background: #F6F7FB; border-radius: 12px; padding: 16px 18px; }
  .modo h3 { margin: 0; font-size: 17px; }
  .rejilla { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); gap: 6px 14px; }
  .rejilla li { display: flex; align-items: center; gap: 8px; }
  .qn { width: 26px; text-align: right; font-weight: 700; color: var(--gris-2); font-variant-numeric: tabular-nums; }
  .letras { display: flex; gap: 4px; }
  .letras button { width: 34px; height: 34px; border-radius: 50%; border: 2px solid #C9CEEB; background: #FFF; font-weight: 700; color: var(--marino); cursor: pointer; }
  .letras button[aria-pressed="true"] { background: var(--naranja); border-color: var(--naranja); color: #FFF; }
  .acciones { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
  .ok { color: #146B32; font-weight: 500; font-size: 14px; }
  .mini { margin: 0; padding-left: 20px; font-size: 14px; color: var(--gris); line-height: 1.5; }
  textarea { width: 100%; font-family: ui-monospace, monospace; font-size: 14px; }
  .vista { list-style: none; margin: 0; padding: 0; font-size: 14px; display: flex; flex-direction: column; gap: 4px; }
  .vista li.mal { color: #A3261C; }
  @media (max-width: 860px) { .dos { grid-template-columns: 1fr; } }

  /* Hojas impresas */
  .hoja { break-after: page; font-size: 11.5pt; color: #000; }
  .hoja:last-child { break-after: auto; }
  .hoja header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #000; padding-bottom: 6px; margin-bottom: 8px; }
  .hoja header div:first-child { display: flex; flex-direction: column; }
  .numero { display: flex; flex-direction: column; align-items: center; font-size: 9pt; border: 2px solid #000; border-radius: 6px; padding: 2px 12px; }
  .numero b { font-size: 26pt; line-height: 1; }
  .instr { margin: 0 0 8px; font-style: italic; }
  .preguntas { list-style: none; margin: 0; padding: 0; }
  .preguntas > li { break-inside: avoid; margin-bottom: 10px; }
  .q { display: block; margin-bottom: 4px; }
  .preguntas ul { list-style: none; margin: 0; padding-left: 18px; display: flex; flex-direction: column; gap: 3px; }
  .preguntas ul li { display: flex; gap: 8px; align-items: baseline; }
  .circ { flex-shrink: 0; width: 20px; height: 20px; border: 1.5px solid #000; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; font-size: 10pt; }
</style>
