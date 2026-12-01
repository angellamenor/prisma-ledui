<script lang="ts">
  import { db, type DeviceMode } from './lib/db';
  import Bienvenida from './lib/Bienvenida.svelte';
  import Modo from './Modo.svelte';
  import Docente from './docente/Docente.svelte';
  import Alumno from './alumno/Alumno.svelte';

  let mode = $state<DeviceMode | null | undefined>(undefined);

  // Animación de entrada: una vez por sesión del navegador.
  let splash = $state(!sessionStorage.getItem('splash') && !matchMedia('(prefers-reduced-motion: reduce)').matches);

  // Un alumno que escanea el QR llega a #/unirse/CÓDIGO: si el dispositivo aún no tiene modo, es del alumnado.
  const joining = location.hash.startsWith('#/unirse/');

  db.mode().then(async m => {
    if (!m && joining) { await db.setMode('alumnado'); m = 'alumnado'; }
    mode = m ?? null;
  });

  async function choose(m: DeviceMode) { await db.setMode(m); mode = m; location.hash = '/'; }
  function reset() { mode = null; }
  function splashDone() { sessionStorage.setItem('splash', '1'); splash = false; }
</script>

{#if splash}<Bienvenida ondone={splashDone} />{/if}

{#if mode === undefined}
  <p class="muted" style="padding:24px">Cargando…</p>
{:else if mode === null}
  <Modo onchoose={choose} />
{:else if mode === 'docente'}
  <Docente onchangemode={reset} />
{:else}
  <Alumno />
{/if}
