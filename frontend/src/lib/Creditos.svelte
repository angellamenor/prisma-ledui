<script lang="ts">
  let { dark = false }: { dark?: boolean } = $props();
</script>

<footer class="creditos" class:dark>
  <strong>Prisma LEdui</strong> es un desarrollo del Servicio de Innovación Educativa de la Dirección General de Innovación Educativa y Centros
  · Consejería de Educación, Cultura y Deportes de Castilla-La Mancha
</footer>

<style>
  .creditos { font-size: 12px; line-height: 1.5; color: var(--gris-2); text-align: center; padding: 18px 24px; border-top: 1px solid var(--linea); }
  .creditos.dark { color: #C8D2EA; border-color: rgba(255,255,255,.15); }
</style>
