<script lang="ts">
  import type { DeviceMode } from './lib/db';
  import Prisma from './lib/Prisma.svelte';
  let { onchoose }: { onchoose: (m: DeviceMode) => void } = $props();
  let pick = $state<DeviceMode | null>(null);
</script>

<div class="modo">
  <div class="cab">
    <Prisma size={72} />
    <span class="marca">Prisma <span>LEdui</span></span>
    <h1>¿Quién va a usar este dispositivo?</h1>
    <p class="muted">Se elige una sola vez. El docente puede cambiarlo después desde su menú.</p>
  </div>
  <div class="tarjetas">
    <button type="button" class="tarjeta" aria-pressed={pick === 'docente'} onclick={() => (pick = 'docente')}>
      <!-- Docente ante la pizarra -->
      <svg width="64" height="56" viewBox="0 0 64 56" fill="none" stroke="#3D5AD6" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <rect x="24" y="4" width="36" height="26" rx="2" />
        <path d="M30 13h14M30 20h22" />
        <circle cx="14" cy="16" r="6" />
        <path d="M3 52V38a9 9 0 0 1 9-9h5l11-8" />
        <path d="M21 52V35" />
      </svg>
      <strong>El docente</strong>
      <span>Crear grupos, abrir el test, completar la observación y ver perfiles y fichas. Los datos del alumnado se guardan solo aquí.</span>
    </button>
    <button type="button" class="tarjeta" aria-pressed={pick === 'alumnado'} onclick={() => (pick = 'alumnado')}>
      <!-- Alumno con mochila -->
      <svg width="64" height="56" viewBox="0 0 64 56" fill="none" stroke="#3D5AD6" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
        <circle cx="30" cy="12" r="8" />
        <path d="M16 52V36a12 12 0 0 1 12-12h4a12 12 0 0 1 12 12v16" />
        <rect x="40" y="28" width="14" height="18" rx="4" />
        <path d="M44 34h6" />
        <path d="M24 52V42M36 52V42" />
      </svg>
      <strong>El alumnado</strong>
      <span>Solo hacer el test, con letra grande, audio y pausa. No guarda nombres ni resultados: lo envía todo al equipo del docente.</span>
    </button>
  </div>
  <button type="button" class="btn fuerte" disabled={!pick} onclick={() => pick && onchoose(pick)}>Continuar</button>
</div>

<style>
  .modo { min-height: 100vh; background: #F4F6FC; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 26px; padding: 32px 20px; }
  .cab { display: flex; flex-direction: column; align-items: center; gap: 8px; text-align: center; }
  .cab h1 { font-size: 30px; margin-top: 6px; }
  .tarjetas { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; width: 100%; max-width: 900px; }
  .tarjeta { font: inherit; color: var(--tinta); text-align: left; cursor: pointer; display: flex; flex-direction: column; gap: 12px; padding: 26px; border-radius: 16px; background: #FFF; border: 3px solid var(--linea); min-height: 230px; }
  .tarjeta strong { font-size: 22px; }
  .tarjeta span { font-size: 15px; color: var(--gris); }
  .tarjeta[aria-pressed="true"] { border-color: var(--azul); box-shadow: 0 10px 28px rgba(61,90,214,.16); }
</style>
