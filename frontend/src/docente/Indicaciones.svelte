<script lang="ts">
  // Indicaciones «Con IA» de una ficha, en dos grupos: las que mejoran el material del docente
  // y las que lo amplían con un material nuevo. Dentro de cada grupo, primero el material clave.
  import type { FullPack, Prompt } from '../lib/content';
  import type { StageCode } from '../engine/types';
  import TarjetaIndicacion from './TarjetaIndicacion.svelte';

  let { claves, pack, stage, alCopiar }: { claves: string[]; pack: FullPack; stage?: StageCode | null; alCopiar?: (key: string) => void } = $props();

  const lista = $derived(claves.map(k => pack.prompts?.find(p => p.key === k)).filter((p): p is Prompt => !!p));
  const grupo = (kind: 'mejora' | 'ampliacion') =>
    lista.filter(p => (p.kind ?? 'mejora') === kind).sort((a, b) => Number(!!b.featured) - Number(!!a.featured));
  const mejoras = $derived(grupo('mejora'));
  const ampliaciones = $derived(grupo('ampliacion'));
</script>

<p class="copilot">Adapta tus materiales con <b>Copilot</b>, la herramienta oficial de la Consejería: copia la orientación, abre Copilot con tu cuenta educativa y pégala.</p>
{#if mejoras.length}
  <div class="grupo">
    <span class="gtit">Mejora tus materiales</span>
    <span class="muted gsub">Pega tu explicación, texto, tarea o examen y la IA lo reescribe.</span>
    {#each mejoras as p (p.key)}<TarjetaIndicacion prompt={p} {stage} alCopiar={() => alCopiar?.(p.key)} />{/each}
  </div>
{/if}
{#if ampliaciones.length}
  <div class="grupo">
    <span class="gtit">Amplía tus materiales</span>
    <span class="muted gsub">La IA crea, a partir de tu material, otro nuevo que lo acompaña.</span>
    {#each ampliaciones as p (p.key)}<TarjetaIndicacion prompt={p} {stage} alCopiar={() => alCopiar?.(p.key)} />{/each}
  </div>
{/if}

<style>
  .copilot { margin: 0 0 6px; font-size: 14px; background: #EEF1FD; border-left: 4px solid var(--azul-jccm); padding: 8px 12px; color: var(--marino); }
  .grupo { display: flex; flex-direction: column; gap: 8px; }
  .grupo + .grupo { margin-top: 6px; }
  .gtit { font-size: 13px; font-weight: 700; text-transform: uppercase; letter-spacing: .04em; color: var(--azul-osc); }
  .gsub { font-size: 12px; margin-top: -6px; }
</style>
