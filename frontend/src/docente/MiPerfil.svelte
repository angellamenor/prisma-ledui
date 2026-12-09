<script lang="ts">
  // Mi perfil: datos del docente, copia para llevar a otro equipo y borrado de todo lo guardado aquí.
  import { db, exportarPerfil, importarPerfil, leerCopia, type CopiaPerfil, type Teacher } from '../lib/db';
  import { live, closeSession } from './session.svelte';
  import DatosDocente from './DatosDocente.svelte';

  let { code, teacher, onsaved }: { code: string; teacher: Teacher | null; onsaved: (c: string, t: Teacher) => void } = $props();

  let guardado = $state(false);
  function saved(c: string, t: Teacher) { guardado = true; onsaved(c, t); setTimeout(() => (guardado = false), 3000); }

  // ---- Exportar
  let exportando = $state(false);
  async function exportar() {
    exportando = true;
    const copia = await exportarPerfil();
    const blob = new Blob([JSON.stringify(copia)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `Prisma_LEdui_perfil_${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 1000);
    exportando = false;
  }

  // ---- Importar
  // raw: la copia se guarda tal cual en IndexedDB (un proxy reactivo no se puede clonar)
  let pendiente = $state.raw<{ copia: CopiaPerfil; grupos: number } | null>(null);
  let errorImport = $state('');
  let importado = $state(false);
  async function elegir(e: Event) {
    const input = e.currentTarget as HTMLInputElement;
    const f = input.files?.[0];
    input.value = '';
    errorImport = ''; importado = false; pendiente = null;
    if (!f) return;
    try { pendiente = leerCopia(JSON.parse(await f.text())); } catch { pendiente = null; }
    if (!pendiente) errorImport = 'Ese archivo no es una copia de Prisma LEdui.';
  }
  async function importar() {
    if (!pendiente) return;
    await importarPerfil(pendiente.copia);
    pendiente = null; importado = true;
    setTimeout(() => { location.hash = '/'; location.reload(); }, 1200);
  }

  // ---- Borrar todo
  let confirmando = $state(false);
  let borrando = $state(false);
  async function borrarTodo() {
    borrando = true;
    if (live.session) await closeSession();
    await db.borrarTodo();
    location.hash = '/';
    location.reload();
  }
</script>

<div>
  <a href="#/">← Mis grupos</a>
  <h1>Mi perfil</h1>
</div>

<section class="bloque">
  <h2>Mis datos</h2>
  <DatosDocente {code} {teacher} boton="Guardar cambios" onsaved={saved} />
  {#if guardado}<div class="aviso ok" role="status">Cambios guardados.</div>{/if}
</section>

<section class="bloque">
  <h2>Llevar mi perfil a otro equipo</h2>
  <p class="nota">Descarga un archivo con tus datos, tus grupos y todo lo trabajado con ellos (pruebas, observaciones, perfiles, plan de aula e historial). Ábrelo después en otro equipo con "Cargar una copia". Guárdalo en un lugar seguro: lleva los nombres de tu alumnado.</p>
  <div class="botonera">
    <button type="button" class="btn primario" disabled={exportando} onclick={exportar}>
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3v12M7 10l5 5 5-5M4 20h16"/></svg>
      Descargar mi perfil</button>
    <label class="btn secundario">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 15V3M7 8l5-5 5 5M4 20h16"/></svg>
      Cargar una copia
      <input type="file" accept="application/json,.json" class="oculto" onchange={elegir}></label>
  </div>
  {#if errorImport}<div class="aviso error">{errorImport}</div>{/if}
  {#if pendiente}
    <div class="aviso revisar" role="alert" style="flex-direction:column;align-items:flex-start;gap:8px">
      <strong>La copia trae {pendiente.grupos === 1 ? '1 grupo' : `${pendiente.grupos} grupos`}{pendiente.copia.exportadoEl ? `, descargada el ${new Date(pendiente.copia.exportadoEl).toLocaleDateString('es-ES')}` : ''}.</strong>
      <span>Tus datos se sustituirán por los de la copia. Los grupos se suman a los que ya hay en este equipo; si alguno ya estaba, se sustituye por el de la copia.</span>
      <div class="botonera">
        <button type="button" class="btn fuerte" onclick={importar}>Cargar la copia</button>
        <button type="button" class="btn secundario" onclick={() => (pendiente = null)}>Cancelar</button>
      </div>
    </div>
  {/if}
  {#if importado}<div class="aviso ok" role="status">Copia cargada. Actualizando…</div>{/if}
</section>

<section class="bloque peligro-zona">
  <h2>Borrar todos los datos de este equipo</h2>
  {#if !confirmando}
    <div class="botonera" style="justify-content:space-between">
      <span class="nota">Deja la aplicación como recién instalada. Si quieres conservar algo, descarga antes tu perfil.</span>
      <button type="button" class="btn secundario peq" onclick={() => (confirmando = true)}>Borrar todos los datos</button>
    </div>
  {:else}
    <div class="aviso revisar" role="alert" style="flex-direction:column;align-items:flex-start;gap:6px">
      <strong>Se borrará todo lo guardado en este navegador y no se podrá recuperar:</strong>
      <span>tus datos y los del centro, todos los grupos, el alumnado, los resultados de la prueba, las observaciones, los perfiles, el seguimiento del curso y el historial de sesiones. La aplicación volverá a preguntar quién la usa.</span>
      <span>No afecta a otros equipos ni a las estadísticas de uso ya enviadas.</span>
    </div>
    <div class="botonera">
      <button type="button" class="btn peligro" disabled={borrando} onclick={borrarTodo}>{borrando ? 'Borrando…' : 'Sí, borrarlo todo'}</button>
      <button type="button" class="btn secundario" disabled={borrando} onclick={() => (confirmando = false)}>Cancelar</button>
    </div>
  {/if}
</section>

<style>
  .bloque { display: flex; flex-direction: column; gap: 12px; max-width: 760px; }
  .bloque + .bloque { padding-top: 22px; border-top: 1px solid var(--linea); }
  .nota { margin: 0; font-size: 14px; color: var(--gris); max-width: 640px; }
  .oculto { position: absolute; width: 1px; height: 1px; opacity: 0; pointer-events: none; }
  label.btn { cursor: pointer; position: relative; }
  label.btn:focus-within { outline: 3px solid #9FB0EC; outline-offset: 2px; }
  .peligro-zona h2 { color: #8E1B1B; }
  .peligro { background: #B3261E; color: #FFF; border-color: #B3261E; }
  .peligro:hover:not(:disabled) { background: #8C1D18; }
</style>
