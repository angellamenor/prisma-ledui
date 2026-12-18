<script lang="ts">
  // Prisma LEdui está en fase de pruebas: la etiqueta BETA acompaña siempre al logo
  let { grande = false, claro = false }: { grande?: boolean; claro?: boolean } = $props();
</script>

<span class="beta" class:grande class:claro title="Versión BETA: en fase de pruebas">BETA</span>

<style>
  /* Sutil: solo un contorno fino del color del texto de alrededor */
  .beta { display: inline-flex; align-items: center; padding: 1px 6px; border-radius: 999px; font: 600 10px/1.3 Roboto, sans-serif; letter-spacing: .14em;
    background: transparent; color: inherit; border: 1px solid currentColor; opacity: .7; vertical-align: middle; white-space: nowrap; margin-left: 6px; }
  .beta.grande { font-size: 13px; padding: 2px 10px; }
  .beta.claro { opacity: .6; }
</style>
