<script lang="ts">
  // Nombres de etapa más claros al crear el grupo (el contenido publicado no se toca)
  const ETAPA: Record<string, string> = { fp: 'Formación Profesional', otros: 'Otros (adultos, idiomas, enseñanzas artísticas…)' };
  import { db, newId, type Student } from '../lib/db';
  import { parseClassList } from '../lib/parse';
  import { go } from '../lib/router.svelte';
  import { track } from '../lib/usage';
  import type { FullPack } from '../lib/content';
  import type { StageCode } from '../engine';

  let { pack }: { pack: FullPack } = $props();

  let name = $state('');
  let stage = $state<StageCode | ''>('');
  let text = $state('');
  let alfa = $state(false);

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
  // Obligatorio: nombre, etapa y al menos un alumno
  const falta = $derived([!name.trim() && 'el nombre del grupo', !stage && 'la etapa', valid.length === 0 && 'al menos un alumno o alumna'].filter(Boolean) as string[]);

  async function save() {
    const students: Student[] = valid.map(r => ({ num: r.num!, nombre: r.nombre, modality: 'full' }));
    if (falta.length || !stage) return;
    const g = { id: newId(), name: name.trim(), stage, createdAt: new Date().toISOString(), students };
    await db.saveGroup(g);
    void track('class_created', { stage, version: pack.version });
    try { sessionStorage.setItem('prisma.grupoNuevo', g.id); } catch { /* sin almacenamiento */ }
    go(`/grupo/${g.id}`);
  }
</script>

<div>
  <a href="#/">← Mis grupos</a>
  <h1>Crear un grupo</h1>
</div>

<section class="panel">
  <h2>Datos del grupo</h2>
  <div class="botonera" style="align-items:flex-end">
    <label class="campo" style="flex:2 1 260px">Nombre del grupo * <input bind:value={name} required placeholder="Nombre del grupo (ejemplo: 1º A, 5ºB, SMR1...)"></label>
    <label class="campo" style="flex:1 1 180px">Etapa *
      <select bind:value={stage} required>
        <option value="" disabled>Elige la etapa</option>
        {#each pack.stages as s (s.code)}<option value={s.code}>{ETAPA[s.code] ?? s.name}</option>{/each}
      </select></label>
  </div>
  {#if noTest}<p class="muted" style="margin:0">En Infantil no hay prueba del alumnado: solo respondes tú.</p>{/if}
</section>

<section class="panel">
  <div class="botonera"><h2>Alumnado</h2><span class="muted">Formato: <span class="mono">Apellidos, Nombre</span>, uno por línea</span></div>
  <div class="dos">
    <label class="campo">Escribe o pega aquí la lista
      <textarea rows="14" class="mono" bind:value={text} placeholder="Apellidos, Nombre&#10;Apellidos, Nombre&#10;…"></textarea>
    </label>
    <div style="display:flex;flex-direction:column;gap:10px;min-width:0">
      <div class="botonera" style="font-size:14px">
        <strong>{valid.length} estudiantes detectados{pending ? ` · ${pending} para revisar` : ''}</strong>
        <span class="numerar">Numerar por
          <button type="button" class="mini" class:activo={!alfa} onclick={() => (alfa = false)}>Orden pegado</button>
          <button type="button" class="mini" class:activo={alfa} onclick={() => (alfa = true)}>Alfabético</button></span>
      </div>
      {#if parsed.discardedColumns}
        <div class="aviso ok">Se han descartado {parsed.discardedColumns} columnas (DNI, domicilio, teléfonos…). Solo se usa el nombre y no se guarda nada más.</div>
      {/if}
      {#if rows.length}
        <div class="scroll-x">
          <table class="tabla">
            <thead><tr><th>Nº</th><th>Apellidos, nombre</th></tr></thead>
            <tbody>
              {#each rows as r, i (i)}
                <tr>
                  <td>{r.num ?? '—'}</td>
                  <td style:text-decoration={r.aviso === 'repetido' ? 'line-through' : 'none'}>
                    {r.nombre}
                    {#if r.aviso === 'sin_coma'}<br><span style="font-size:12px;color:var(--ambar-osc)">Sin coma: comprueba qué es nombre y qué apellidos</span>{/if}
                    {#if r.aviso === 'repetido'}<br><span style="font-size:12px;color:var(--ambar-osc)">Repetido: se ignorará</span>{/if}
                  </td>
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
  <button type="button" class="btn fuerte" disabled={falta.length > 0} onclick={save}>Crear grupo</button>
  {#if falta.length}<span class="muted" style="font-size:14px">Falta {falta.join(', ').replace(/, ([^,]*)$/, ' y $1')}.</span>{/if}
</div>

<style>
  .numerar { margin-left: auto; display: inline-flex; align-items: center; gap: 4px; font-size: 12px; color: var(--gris); }
  .mini { font: inherit; font-size: 12px; padding: 3px 9px; border-radius: 999px; border: 1px solid #C9CEEB; background: #FFF; color: var(--tinta); cursor: pointer; }
  .mini.activo { background: var(--azul-jccm, #3D5AD6); border-color: transparent; color: #FFF; }
  .dos { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px; align-items: start; }
</style>
