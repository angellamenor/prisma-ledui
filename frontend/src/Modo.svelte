<script lang="ts">
  import type { DeviceMode } from './lib/db';
  let { onchoose }: { onchoose: (m: DeviceMode) => void } = $props();
  let pick = $state<DeviceMode | null>(null);
</script>

<div class="modo">
  <div class="cab">
    <span class="marca">Prisma <span>LEdui</span></span>
    <h1>¿Quién va a usar este dispositivo?</h1>
    <p class="muted">Se elige una sola vez. El docente puede cambiarlo después desde su menú.</p>
  </div>
  <div class="tarjetas">
    <button type="button" class="tarjeta" aria-pressed={pick === 'docente'} onclick={() => (pick = 'docente')}>
      <svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#3D5AD6" stroke-width="1.6" aria-hidden="true"><rect x="3" y="4" width="18" height="12" rx="1.5"/><path d="M8 20h8M12 16v4"/></svg>
      <strong>El docente</strong>
      <span>Crear grupos, abrir el test, completar la observación y ver perfiles y fichas. Los datos del alumnado se guardan solo aquí.</span>
    </button>
    <button type="button" class="tarjeta" aria-pressed={pick === 'alumnado'} onclick={() => (pick = 'alumnado')}>
      <svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#3D5AD6" stroke-width="1.6" aria-hidden="true"><rect x="5" y="2.5" width="14" height="19" rx="2"/><path d="M10 18.5h4"/></svg>
      <strong>El alumnado</strong>
      <span>Solo hacer el test, con letra grande, audio y pausa. No guarda nombres ni resultados: lo envía todo al equipo del docente.</span>
    </button>
  </div>
  {#if pick === 'alumnado'}
    <div class="aviso" style="max-width:860px">Ideal para las tabletas del aula: se prepara una vez y el alumnado solo verá la pantalla del código y el test.</div>
  {/if}
  <button type="button" class="btn fuerte" disabled={!pick} onclick={() => pick && onchoose(pick)}>Continuar</button>
</div>

<style>
  .modo { min-height: 100vh; background: #F4F6FC; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 26px; padding: 32px 20px; }
  .cab { display: flex; flex-direction: column; align-items: center; gap: 8px; text-align: center; }
  .cab h1 { font-size: 30px; }
  .tarjetas { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; width: 100%; max-width: 900px; }
  .tarjeta { font: inherit; color: var(--tinta); text-align: left; cursor: pointer; display: flex; flex-direction: column; gap: 12px; padding: 26px; border-radius: 16px; background: #FFF; border: 3px solid var(--linea); min-height: 230px; }
  .tarjeta strong { font-size: 22px; }
  .tarjeta span { font-size: 15px; color: var(--gris); }
  .tarjeta[aria-pressed="true"] { border-color: var(--azul); box-shadow: 0 10px 28px rgba(61,90,214,.16); }
</style>
