<script lang="ts">
  // Editar el alumnado de un grupo: corregir nombres, dar de baja a quien se va y añadir a quien llega.
  // Los números de lista no cambian (los resultados están guardados por número); los nuevos van al final.
  import { db, type Group, type Student } from '../lib/db';
  import { parseClassList } from '../lib/parse';
  import { go } from '../lib/router.svelte';
  import { live, closeSession } from './session.svelte';

  let { id }: { id: string } = $props();

  let group = $state<Group | null | undefined>(undefined);
  let name = $state('');
  let lista = $state<Student[]>([]);
  let bajas = $state<number[]>([]);
  let nuevos = $state('');
  let guardando = $state(false);

  db.groups().then(gs => {
    group = gs.find(g => g.id === id) ?? null;
    if (group) { name = group.name; lista = group.students.map(s => ({ ...s })); }
  });

  const parsed = $derived(parseClassList(nuevos));
  const existentes = $derived(new Set(lista.map(s => s.nombre.toLocaleLowerCase('es'))));
  const altas = $derived(parsed.names.filter(n => n.aviso !== 'repetido' && !existentes.has(n.nombre.toLocaleLowerCase('es'))));
  const siguiente = $derived(Math.max(0, ...lista.map(s => s.num)) + 1);
  const sinComa = $derived(altas.filter(a => a.aviso === 'sin_coma').length);
  const quedan = $derived(lista.filter(s => !bajas.includes(s.num)).length + altas.length);

  function alternarBaja(n: number) { bajas = bajas.includes(n) ? bajas.filter(x => x !== n) : [...bajas, n]; }

  async function guardar() {
    if (!group || guardando) return;
    if (bajas.length && !confirm(`Se quitará${bajas.length === 1 ? '' : 'n'} ${bajas.length} estudiante${bajas.length === 1 ? '' : 's'} del grupo y se borrará todo lo suyo (prueba, observación y perfil). ¿Continuar?`)) return;
    guardando = true;
    if (live.session?.groupId === id) await closeSession();
    for (const n of bajas) await db.borrarDatosAlumno(id, n);
    const students: Student[] = [
      ...lista.filter(s => !bajas.includes(s.num)).map(s => ({ ...s, nombre: s.nombre.trim() || 'Sin nombre' })),
      ...altas.map((a, i) => ({ num: siguiente + i, nombre: a.nombre, modality: 'full' as const })),
    ];
    await db.saveGroup({ ...$state.snapshot(group), name: name.trim() || group.name, students });
    go(`/grupo/${id}`);
  }
</script>

{#if group === undefined}
  <p class="muted">Cargando…</p>
{:else if group === null}
  <div class="aviso error">No se encuentra el grupo en este equipo.</div>
{:else}
  <div>
    <a href="#/">← Mis grupos</a>
    <h1>Editar el grupo</h1>
  </div>

  <section class="panel">
    <label class="campo" style="max-width:480px">Nombre del grupo <input bind:value={name}></label>
  </section>

  <section class="panel">
    <h2>Alumnado actual</h2>
    <p class="muted" style="margin:0">Cada estudiante conserva su número de lista.</p>
    <div class="scroll-x">
      <table class="tabla">
        <thead><tr><th>Nº</th><th>Apellidos, nombre</th><th><span class="sr">Quitar</span></th></tr></thead>
        <tbody>
          {#each lista as s (s.num)}
            {@const baja = bajas.includes(s.num)}
            <tr class:baja>
              <td class="mono">{s.num}</td>
              <td><input class="nombre" aria-label={`Nombre del número ${s.num}`} bind:value={s.nombre} disabled={baja}></td>
              <td style="text-align:right">
                <button type="button" class="btn peq secundario" onclick={() => alternarBaja(s.num)}>{baja ? 'Deshacer' : 'Quitar'}</button>
              </td>
            </tr>
          {/each}
        </tbody>
      </table>
    </div>
  </section>

  <section class="panel">
    <h2>Añadir alumnado</h2>
    <label class="campo">Uno por línea, con el formato <span class="mono">Apellidos, Nombre</span>
      <textarea rows="4" class="mono" bind:value={nuevos} placeholder="Apellidos, Nombre"></textarea></label>
    {#if altas.length}
      <ul class="altas">
        {#each altas as a, i (a.nombre)}
          <li><span class="mono">{siguiente + i}</span> {a.nombre}
            {#if a.aviso === 'sin_coma'}<span class="ojo">Sin coma: comprueba qué es nombre y qué apellidos</span>{/if}</li>
        {/each}
      </ul>
    {/if}
    {#if sinComa}<div class="aviso revisar">Revisa {sinComa === 1 ? 'la línea' : `las ${sinComa} líneas`} sin coma.</div>{/if}
  </section>

  <div class="botonera">
    <button type="button" class="btn fuerte" disabled={guardando || quedan === 0} onclick={guardar}>Guardar cambios</button>
    <a class="btn secundario" href="#/">Cancelar</a>
    <span class="muted">{quedan} estudiantes{bajas.length ? ` · ${bajas.length} se quitan` : ''}{altas.length ? ` · ${altas.length} altas` : ''}</span>
  </div>
{/if}

<style>
  .nombre { width: 100%; min-width: 220px; border: 1px solid transparent; background: transparent; padding: 6px 8px; border-radius: 6px; font: inherit; }
  .nombre:hover, .nombre:focus { border-color: var(--linea); background: #FFF; }
  tr.baja td { color: var(--gris-2); }
  tr.baja .nombre { text-decoration: line-through; }
  .altas { margin: 0; padding: 0; list-style: none; display: flex; flex-direction: column; gap: 4px; font-size: 14px; }
  .altas .mono { display: inline-block; min-width: 28px; color: var(--gris-2); }
  .ojo { font-size: 12px; color: var(--ambar-osc); margin-left: 8px; }
  .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); }
</style>
