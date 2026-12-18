<script lang="ts">
  // Habilidades de Copilot para crear materiales de apoyo: una tarjeta por habilidad con su descarga.
  // Son asépticas (sin datos del docente, del grupo ni del alumnado): sirven igual para cualquier clase.
  import type { FullPack } from '../lib/content';
  import type { DimNum } from '../engine';
  import { habilidades, zipHabilidad, type Habilidad } from '../lib/habilidades';
  import { descargar } from '../lib/zip';
  import { track } from '../lib/usage';
  import { colorDim } from './colores';

  let { pack, recomendadas = [], lista, compacto = false }: {
    pack: FullPack;
    /** Dimensiones que necesita el grupo: sus habilidades salen primero y marcadas */
    recomendadas?: DimNum[];
    /** Un subconjunto concreto (por ejemplo, el refuerzo de una ficha individual) */
    lista?: Habilidad[];
    compacto?: boolean;
  } = $props();

  const todas = $derived(lista ?? habilidades(pack));
  const orden = $derived([...todas].sort((a, b) => Number(recomendadas.includes(b.dim)) - Number(recomendadas.includes(a.dim)) || a.dim - b.dim));
  const dimNombre = (d: DimNum) => pack.dimensions.find(x => x.num === d)?.short_name ?? '';

  let bajadas = $state<string[]>([]);
  function bajar(h: Habilidad) {
    descargar(`${h.nombre}.zip`, zipHabilidad(h));
    if (!bajadas.includes(h.nombre)) bajadas.push(h.nombre);
    void track('prompt_copied', { version: pack.version, ref: `skill:${h.nombre}` });
  }
</script>

<div class="habilidades" class:compacto>
  {#each orden as h (h.nombre)}
    {@const rec = recomendadas.includes(h.dim)}
    <article class="hab" style:--c={colorDim(h.dim)} class:rec>
      <div class="cab">
        <span class="dim">{dimNombre(h.dim)}</span>
        {#if rec && !compacto}<span class="rec-et">Recomendada para tu grupo</span>{/if}
      </div>
      <strong>{h.titulo}</strong>
      {#if !compacto}<span class="res">{h.resumen}</span>{/if}
      <button type="button" class="bajar" onclick={() => bajar(h)} aria-label={`Descargar la habilidad ${h.titulo} para Copilot`}>
        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 10.5l5 5 5-5M5 20h14"/></svg>
        {bajadas.includes(h.nombre) ? 'Descargada · otra vez' : 'Descargar'}
      </button>
    </article>
  {/each}
</div>

<style>
  .habilidades { display: grid; grid-template-columns: repeat(auto-fill, minmax(230px, 1fr)); gap: 12px; }
  .habilidades.compacto { grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 8px; }
  .hab { position: relative; display: flex; flex-direction: column; gap: 6px; padding: 14px 16px 14px 18px; border-radius: 12px; background: #FFF; border: 1px solid var(--linea); border-left: 5px solid var(--c); }
  .hab.rec { background: color-mix(in srgb, var(--c) 7%, #FFF); box-shadow: 0 4px 14px rgba(28,42,80,.08); }
  .compacto .hab { padding: 10px 12px 10px 14px; gap: 4px; }
  .cab { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
  .dim { font-size: 11px; font-weight: 700; letter-spacing: .05em; text-transform: uppercase; color: var(--c); }
  .rec-et { font-size: 11px; font-weight: 700; color: #FFF; background: var(--c); padding: 2px 8px; border-radius: 999px; }
  strong { font-size: 16px; color: var(--marino); line-height: 1.25; }
  .compacto strong { font-size: 14.5px; }
  .res { font-size: 13.5px; color: var(--gris); line-height: 1.45; flex: 1; }
  .bajar { align-self: flex-start; margin-top: 4px; display: inline-flex; align-items: center; gap: 6px; font: inherit; font-size: 13px; font-weight: 700; padding: 6px 12px; border-radius: 999px; border: 0; background: var(--marino, #1C2A50); color: #FFF; cursor: pointer; }
  .bajar:hover { background: var(--azul-jccm, #3D5AD6); }
  @media print { .habilidades { display: none; } }
</style>
