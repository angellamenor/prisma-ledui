<script lang="ts">
  // Iconos compartidos entre los botones del grupo y las fichas: así se reconoce qué es cada cosa.
  //   ojo → observación docente · persona hablando → voz del alumnado
  let { tipo, size = 18 }: { tipo: 'ojo' | 'voz'; size?: number } = $props();
</script>

{#if tipo === 'ojo'}
  <svg viewBox="0 0 24 24" width={size} height={size} aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" fill="currentColor"/></svg>
{:else}
  <svg viewBox="0 0 24 24" width={size} height={size} aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8" r="3.6"/><path d="M2.5 21c0-3.9 2.9-6.5 6.5-6.5s6.5 2.6 6.5 6.5"/><path d="M16.5 6.2a3.6 3.6 0 0 1 0 5.2"/><path d="M19.4 3.6a7.4 7.4 0 0 1 0 10.4"/></svg>
{/if}
