<script lang="ts">
  // Los tres pasos para llevarse una habilidad a Copilot
  let { breve = false }: { breve?: boolean } = $props();
</script>

{#if breve}
  <p class="breve">Descarga la habilidad y, en Copilot, ve a <b>Complementos → Agregar → Cargar habilidad</b>. Después, pídele el material y adjunta el tuyo.</p>
{:else}
  <ol class="pasos-copilot">
    <li><span class="n">1</span><span><b>Descarga</b> tu asistente (un archivo .zip). No hace falta abrirlo.</span></li>
    <li><span class="n">2</span><span>En <b>Copilot</b> (tu cuenta educativa), ve a <b>Complementos → Agregar → Cargar habilidad</b> y sube el .zip. Solo se repite si cambias el plan.</span></li>
    <li><span class="n">3</span><span>En un chat nuevo, pregúntale («¿Qué necesidades hay en mi aula?») o pídele un material («Hazme un glosario de este tema») y <b>adjunta o pega el tuyo</b>.</span></li>
  </ol>
{/if}

<style>
  .breve { margin: 0; font-size: 13.5px; color: var(--gris); }
  .pasos-copilot { list-style: none; margin: 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; }
  .pasos-copilot li { display: flex; gap: 10px; align-items: flex-start; font-size: 14px; line-height: 1.5; background: #F4F6FC; border-radius: 12px; padding: 12px 14px; }
  .n { flex-shrink: 0; width: 26px; height: 26px; border-radius: 50%; background: var(--azul-jccm); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; font-size: 14px; }
  @media (max-width: 760px) { .pasos-copilot { grid-template-columns: 1fr; } }
  @media print { .pasos-copilot, .breve { display: none; } }
</style>
