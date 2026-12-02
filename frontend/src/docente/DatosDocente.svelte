<script lang="ts">
  // Datos del docente y del centro. Se piden al empezar a usar la aplicación y se pueden cambiar en «Mis datos».
  import { untrack } from 'svelte';
  import { db, PROVINCIAS, PROVINCIA_POR_CODIGO, type Teacher } from '../lib/db';

  let { code: code0 = '', teacher: t0 = null, onsaved, oncancel }: {
    code?: string; teacher?: Teacher | null;
    onsaved: (code: string, t: Teacher) => void; oncancel?: () => void;
  } = $props();

  // Valores iniciales del formulario (después se editan aquí)
  const ini = untrack(() => ({ code: code0, t: t0 }));
  let code = $state(ini.code);
  let nombre = $state(ini.t?.nombre ?? '');
  let centro = $state(ini.t?.centro ?? '');
  let localidad = $state(ini.t?.localidad ?? '');
  let provincia = $state<string>(ini.t?.provincia ?? '');
  let saving = $state(false);

  const codeOk = $derived(/^\d{8}$/.test(code.trim()));
  const provCodigo = $derived(codeOk ? PROVINCIA_POR_CODIGO[code.trim().slice(0, 2)] : undefined);
  // Al escribir el código, la provincia se rellena sola (los códigos de CLM empiezan por el de la provincia)
  $effect(() => { if (provCodigo && !provincia) provincia = provCodigo; });

  const ok = $derived(codeOk && nombre.trim() && centro.trim() && localidad.trim() && (PROVINCIAS as readonly string[]).includes(provincia));

  async function save(e: SubmitEvent) {
    e.preventDefault();
    if (!ok || saving) return;
    saving = true;
    const t: Teacher = { nombre: nombre.trim(), centro: centro.trim(), localidad: localidad.trim(), provincia: provincia as Teacher['provincia'] };
    await db.setCenterCode(code.trim());
    await db.setTeacher(t);
    saving = false;
    onsaved(code.trim(), t);
  }
</script>

<form class="panel datos" onsubmit={save}>
  <div class="rejilla">
    <label class="campo ancho">Tu nombre y apellidos
      <input autocomplete="name" bind:value={nombre} required></label>
    <label class="campo">Código de centro (8 cifras)
      <input inputmode="numeric" maxlength="8" bind:value={code} placeholder="13000000" required></label>
    <label class="campo">Nombre del centro
      <input bind:value={centro} placeholder="CIFP Virgen de Gracia" required></label>
    <label class="campo">Localidad
      <input bind:value={localidad} required></label>
    <label class="campo">Provincia
      <select bind:value={provincia} required>
        <option value="" disabled>Elige la provincia</option>
        {#each PROVINCIAS as p (p)}<option value={p}>{p}</option>{/each}
      </select></label>
  </div>
  {#if codeOk && !provCodigo}
    <div class="aviso revisar">El código no empieza como los de Castilla-La Mancha (02, 13, 16, 19 o 45). Compruébalo.</div>
  {:else if provCodigo && provincia && provincia !== provCodigo}
    <div class="aviso revisar">El código es de un centro de {provCodigo}, pero has elegido {provincia}.</div>
  {/if}
  <p class="muted" style="margin:0">Se guardan solo en este equipo y aparecen en lo que imprimas (perfiles y plan de aula). A las estadísticas de uso solo llega el código de centro.</p>
  <div class="botonera">
    <button class="btn fuerte" type="submit" disabled={!ok || saving}>Guardar</button>
    {#if oncancel}<button class="btn secundario" type="button" onclick={oncancel}>Cancelar</button>{/if}
  </div>
</form>

<style>
  .datos { max-width: 720px; }
  .rejilla { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 14px 18px; }
  .ancho { grid-column: 1 / -1; }
</style>
