<script lang="ts">
  import { db, newId, type Student } from '../lib/db';
  import { parseClassList } from '../lib/parse';
  import { go } from '../lib/router.svelte';
  import { track } from '../lib/usage';
  import type { FullPack } from '../lib/content';
  import type { StageCode } from '../engine';

  let { pack }: { pack: FullPack } = $props();

  let name = $state('');
  let stage = $state<StageCode>('primaria');
  let text = $state('');
  let alfa = $state(false);
  let solo = $state<Record<string, boolean>>({});

  const parsed = $derived(parseClassList(text));
  const rows = $derived.by(() => {
    const list = parsed.names.slice();
    if (alfa) list.sort((a, b) => a.nombre.localeCompare(b.nombre, 'es'));
    let n = 0;
    return list.map(l => ({ ...l, num: l.aviso === 'repetido' ? null : ++n }));
  });
  const valid = $derived(rows.filter(r => r.num !== null));
  const pending = $derived(rows.filter(r => r.aviso === 'sin_coma').length);
  const noTest = $derived(pack.stages.find(s => s.code === stage)?.student_test === 'none');

  async function save() {
    const students: Student[] = valid.map(r => ({ num: r.num!, nombre: r.nombre, modality: noTest || solo[r.nombre] ? 'teacher_only' : 'full' }));
    const g = { id: newId(), name: name.trim() || 'Grupo sin nombre', stage, createdAt: new Date().toISOString(), students };
    await db.saveGroup(g);
    void track('class_created', { stage, version: pack.version });
    go(`/grupo/${g.id}`);
  }
</script>

<div>
  <a href="#/">← Mis grupos</a>
  <h1>Crear un grupo</h1>
</div>

<div class="aviso">Abre el Excel del listado de clase, selecciona las filas, cópialas y pégalas abajo. Solo se lee la columna «Apellidos y Nombre»: el resto se descarta al momento. Los nombres se quedan en este equipo y nunca se envían al servidor.</div>

<section class="panel">
  <h2>Datos del grupo</h2>
  <div class="botonera" style="align-items:flex-end">
    <label class="campo" style="flex:2 1 260px">Nombre del grupo <input bind:value={name} placeholder="5.º A · Tutoría"></label>
    <label class="campo" style="flex:1 1 180px">Etapa
      <select bind:value={stage}>
        {#each pack.stages as s (s.code)}<option value={s.code}>{s.code.charAt(0).toUpperCase() + s.code.slice(1)}</option>{/each}
      </select></label>
  </div>
  {#if noTest}<p class="muted" style="margin:0">En Infantil no hay test del alumno: todos van en modalidad «Solo docente».</p>{/if}
</section>

<section class="panel">
  <div class="botonera"><h2>Alumnado</h2><span class="muted">Formato habitual: <span class="mono">APELLIDOS, NOMBRE</span>, uno por línea</span></div>
  <div class="dos">
    <label class="campo">Pega aquí la lista: filas completas del Excel o solo la columna de nombres
      <textarea rows="14" class="mono" bind:value={text} placeholder="FERNÁNDEZ GIL, LUCÍA&#10;MARTÍN DÍAZ, HUGO&#10;…"></textarea>
    </label>
    <div style="display:flex;flex-direction:column;gap:10px;min-width:0">
      <div class="botonera" style="font-size:14px">
        <strong>{valid.length} alumnos detectados{pending ? ` · ${pending} para revisar` : ''}</strong>
        <span class="muted" style="margin-left:auto">Numerar por</span>
        <button type="button" class="btn peq" class:primario={!alfa} class:secundario={alfa} onclick={() => (alfa = false)}>Orden pegado</button>
        <button type="button" class="btn peq" class:primario={alfa} class:secundario={!alfa} onclick={() => (alfa = true)}>Alfabético</button>
      </div>
      {#if parsed.discardedColumns}
        <div class="aviso ok">Se han descartado {parsed.discardedColumns} columnas (DNI, domicilio, teléfonos…). Solo se usa el nombre y no se guarda nada más.</div>
      {/if}
      {#if rows.length}
        <div class="scroll-x">
          <table class="tabla">
            <thead><tr><th>Nº</th><th>Apellidos, nombre</th>{#if !noTest}<th>Modalidad del test</th>{/if}</tr></thead>
            <tbody>
              {#each rows as r, i (i)}
                <tr>
                  <td>{r.num ?? '—'}</td>
                  <td style:text-decoration={r.aviso === 'repetido' ? 'line-through' : 'none'}>
                    {r.nombre}
                    {#if r.aviso === 'sin_coma'}<br><span style="font-size:12px;color:var(--ambar-osc)">Sin coma: comprueba qué es nombre y qué apellidos</span>{/if}
                    {#if r.aviso === 'repetido'}<br><span style="font-size:12px;color:var(--ambar-osc)">Repetido: se ignorará</span>{/if}
                  </td>
                  {#if !noTest}
                    <td>{#if r.num}<button type="button" class="chip" class:revisar={solo[r.nombre]} onclick={() => (solo[r.nombre] = !solo[r.nombre])}>{solo[r.nombre] ? 'Solo docente' : 'Completa'}</button>{/if}</td>
                  {/if}
                </tr>
              {/each}
            </tbody>
          </table>
        </div>
      {:else}
        <p class="muted">La vista previa aparecerá aquí al pegar la lista.</p>
      {/if}
    </div>
  </div>
</section>

<div class="botonera">
  <a class="btn secundario" href="#/">Cancelar</a>
  <button type="button" class="btn fuerte" disabled={valid.length === 0} onclick={save}>Crear grupo</button>
</div>

<style>
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px; align-items: start; }
</style>
