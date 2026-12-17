<script lang="ts">
  // Botón para copiar una indicación "Con IA" al portapapeles.
  // Si el navegador no deja usar el portapapeles moderno, prueba el método clásico; si tampoco,
  // avisa para que se seleccione el texto a mano. La confirmación desaparece a los 4 segundos.
  let { texto, alCopiar, grande = false }: { texto: string; alCopiar?: () => void; grande?: boolean } = $props();

  // Copilot es la herramienta de IA oficial de la Consejería (con la cuenta educativa)
  const COPILOT = 'https://m365.cloud.microsoft/chat';
  let estado = $state<'' | 'ok' | 'error'>('');
  let reloj: ReturnType<typeof setTimeout> | undefined;

  function copiaClasica(t: string): boolean {
    const area = document.createElement('textarea');
    area.value = t;
    area.setAttribute('readonly', '');
    area.style.position = 'fixed';
    area.style.opacity = '0';
    document.body.appendChild(area);
    area.select();
    let ok = false;
    try { ok = document.execCommand('copy'); } catch { ok = false; }
    area.remove();
    return ok;
  }

  async function copiar() {
    let ok = false;
    try {
      if (navigator.clipboard) { await navigator.clipboard.writeText(texto); ok = true; }
    } catch { ok = false; }
    if (!ok) ok = copiaClasica(texto);
    estado = ok ? 'ok' : 'error';
    if (ok) alCopiar?.();
    clearTimeout(reloj);
    reloj = setTimeout(() => (estado = ''), 4000);
  }
</script>

<span class="copiar no-print">
  <button type="button" class="btn peq" class:primario={estado !== 'ok'} class:secundario={estado === 'ok'} class:grande
    onclick={copiar} aria-label={estado === 'ok' ? 'Orientación copiada' : 'Copiar la orientación para Copilot'}>
    {#if estado === 'ok'}
      ✓ Copiada
    {:else}
      <svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><rect x="8" y="8" width="12" height="12" rx="2" fill="none" stroke="currentColor" stroke-width="2"/><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2" fill="none" stroke="currentColor" stroke-width="2"/></svg>
      Copiar para Copilot
    {/if}
  </button>
  <a class="btn peq secundario" href={COPILOT} target="_blank" rel="noopener">Abrir Copilot ↗</a>
  <span class="aviso-copia" role="status">
    {#if estado === 'ok'}Ábrela en Copilot, pega (Ctrl+V) y cambia lo que va entre corchetes.{:else if estado === 'error'}No se ha podido copiar: abre "Ver la orientación", selecciona el texto y cópialo.{/if}
  </span>
</span>

<style>
  .copiar { display: inline-flex; align-items: center; gap: 8px; flex-wrap: wrap; }
  .copiar .btn { display: inline-flex; align-items: center; gap: 6px; }
  .copiar .btn.grande { padding: 8px 16px; font-size: 14px; }
  .aviso-copia { font-size: 12px; color: var(--gris); }
  .aviso-copia:empty { display: none; }
</style>
