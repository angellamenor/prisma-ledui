<script lang="ts">
  import type { DeviceMode } from './lib/db';
  import Prisma from './lib/Prisma.svelte';
  import Creditos from './lib/Creditos.svelte';
  let { onchoose }: { onchoose: (m: DeviceMode) => void } = $props();
</script>

<div class="modo">
  <Prisma size={64} />
  <h1>¿Quién eres?</h1>
  <div class="opciones">
    <button type="button" class="opcion-modo" onclick={() => onchoose('docente')}>
      <!-- Docente ante la pizarra -->
      <svg width="88" height="76" viewBox="0 0 64 56" fill="none" stroke="#3D5AD6" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <rect x="24" y="4" width="36" height="26" rx="2" /><path d="M30 13h14M30 20h22" />
        <circle cx="14" cy="16" r="6" /><path d="M3 52V38a9 9 0 0 1 9-9h5l11-8" /><path d="M21 52V35" />
      </svg>
      Docente
    </button>
    <button type="button" class="opcion-modo" onclick={() => onchoose('alumnado')}>
      <!-- Alumno con mochila -->
      <svg width="88" height="76" viewBox="0 0 64 56" fill="none" stroke="#3D5AD6" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <circle cx="30" cy="12" r="8" /><path d="M16 52V36a12 12 0 0 1 12-12h4a12 12 0 0 1 12 12v16" />
        <rect x="40" y="28" width="14" height="18" rx="4" /><path d="M44 34h6" /><path d="M24 52V42M36 52V42" />
      </svg>
      Alumno o alumna
    </button>
  </div>
</div>
<Creditos />

<style>
  .modo { min-height: calc(100vh - 70px); background: #F4F6FC; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 22px; padding: 32px 20px; }
  .modo h1 { font-size: 32px; }
  .opciones { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; width: 100%; max-width: 620px; }
  .opcion-modo { font: inherit; font-size: 24px; font-weight: 500; color: var(--noche); cursor: pointer; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 16px; padding: 30px 20px; min-height: 220px; border-radius: 18px; background: #FFF; border: 3px solid var(--linea); transition: border-color .15s, box-shadow .15s; }
  .opcion-modo:hover, .opcion-modo:focus-visible { border-color: var(--azul); box-shadow: 0 10px 28px rgba(61,90,214,.16); }
</style>
