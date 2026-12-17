<script lang="ts">
  // Una indicación «Con IA»: título, si es material clave, dónde se aplica y botón de copiar.
  // El texto se personaliza con la etapa y la edad del grupo ({{alumnado}}).
  import type { Prompt, PromptUse } from '../lib/content';
  import type { StageCode } from '../engine/types';
  import CopiarIndicacion from './CopiarIndicacion.svelte';
  import { personalizar } from './alumnado';

  let { prompt, stage, alCopiar }: { prompt: Prompt; stage?: StageCode | null; alCopiar?: () => void } = $props();

  const texto = $derived(personalizar(prompt.text, stage));
  const USO: Record<PromptUse, string> = { explicaciones: 'Explicaciones', textos: 'Textos', tareas: 'Tareas y exámenes' };
</script>

<div class="ind" class:clave={prompt.featured}>
  <div class="cab">
    <span class="titulo">{prompt.title}</span>
    {#if prompt.featured}<span class="marca-clave" title="Material clave de esta dimensión">★ Material clave</span>{/if}
  </div>
  {#if prompt.uses?.length}
    <div class="usos" aria-label="Dónde se aplica">
      <span class="muted">Úsala en</span>
      {#each prompt.uses as u (u)}
        <span class="uso u-{u}">
          {#if u === 'explicaciones'}
            <svg viewBox="0 0 24 24" width="15" height="15" aria-hidden="true"><rect x="3" y="4" width="18" height="12" rx="1.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M12 16v4M8 20h8M7 9h6M7 12h9" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
          {:else if u === 'textos'}
            <svg viewBox="0 0 24 24" width="15" height="15" aria-hidden="true"><path d="M3 5.5C5.5 4.5 8.5 4.5 12 6.5c3.5-2 6.5-2 9-1V19c-2.5-1-5.5-1-9 1-3.5-2-6.5-2-9-1z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><path d="M12 6.5V20" stroke="currentColor" stroke-width="2"/></svg>
          {:else}
            <svg viewBox="0 0 24 24" width="15" height="15" aria-hidden="true"><rect x="5" y="4" width="14" height="17" rx="2" fill="none" stroke="currentColor" stroke-width="2"/><path d="M9 4h6v3H9zM8.5 13l2.5 2.5 4.5-5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
          {/if}
          {USO[u]}
        </span>
      {/each}
    </div>
  {/if}
  <div><CopiarIndicacion {texto} {alCopiar} /></div>
  <details class="ver-ia"><summary>Ver la orientación</summary><span class="mono texto-ia">{texto}</span>
    <div style="margin-top:8px"><CopiarIndicacion {texto} {alCopiar} /></div></details>
</div>

<style>
  .ind { background: #F6F7FC; padding: 10px 12px; display: flex; flex-direction: column; gap: 8px; border-left: 4px solid transparent; }
  .ind.clave { background: #FFF8E1; border-left-color: #F2B705; }
  .cab { display: flex; align-items: baseline; gap: 8px; flex-wrap: wrap; }
  .titulo { font-weight: 500; flex: 1; min-width: 0; }
  .marca-clave { font-size: 12px; font-weight: 500; color: #7A5600; background: #FFE9A6; border-radius: 999px; padding: 2px 9px; white-space: nowrap; }
  .usos { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; font-size: 12px; }
  .uso { display: inline-flex; align-items: center; gap: 4px; padding: 2px 8px; border-radius: 999px; background: #FFF; border: 1px solid var(--linea); color: var(--gris); }
  .u-explicaciones { color: #2E5F96; border-color: #B7CDE6; }
  .u-textos { color: #6B4FA6; border-color: #D2C6EA; }
  .u-tareas { color: #2E7A3F; border-color: #B9DDC2; }
</style>
