<script lang="ts">
  import { db, type DeviceMode } from './lib/db';
  import Modo from './Modo.svelte';
  import Docente from './docente/Docente.svelte';
  import Alumno from './alumno/Alumno.svelte';

  let mode = $state<DeviceMode | null | undefined>(undefined);
  db.mode().then(m => (mode = m ?? null));

  async function choose(m: DeviceMode) { await db.setMode(m); mode = m; location.hash = '/'; }
  async function reset() { mode = null; }
</script>

{#if mode === undefined}
  <p class="muted" style="padding:24px">Cargando…</p>
{:else if mode === null}
  <Modo onchoose={choose} />
{:else if mode === 'docente'}
  <Docente onchangemode={reset} />
{:else}
  <Alumno />
{/if}
