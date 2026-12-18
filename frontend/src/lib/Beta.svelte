<script lang="ts">
  // Prisma LEdui está en fase de pruebas: la etiqueta BETA acompaña siempre al logo
  let { grande = false, claro = false }: { grande?: boolean; claro?: boolean } = $props();
</script>

<span class="beta" class:grande class:claro title="Versión BETA: en fase de pruebas">BETA</span>

<style>
  .beta { display: inline-flex; align-items: center; padding: 2px 7px; border-radius: 6px; font: 700 11px/1.2 Roboto, sans-serif; letter-spacing: .12em;
    background: #F5A524; color: #1C2A50; vertical-align: middle; box-shadow: 0 0 0 2px rgba(245,165,36,.25); white-space: nowrap; }
  .beta.grande { font-size: 18px; padding: 4px 12px; border-radius: 8px; }
  .beta.claro { background: #FFF3DC; box-shadow: 0 0 0 1px #F5A524; }
</style>
