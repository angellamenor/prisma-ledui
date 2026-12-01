<script lang="ts">
  import type { FullPack } from '../lib/content';
  import { HELP_DEFAULT, HELP_TITLES, type HelpKey } from './ayuda';

  let { key, pack, onclose }: { key: HelpKey; pack: FullPack | null; onclose: () => void } = $props();

  type Block = { t: 'p' | 'h' | 'ul' | 'ol'; items: string[] };
  const blocks = $derived.by((): Block[] => {
    const raw = (pack as unknown as { ui?: Record<string, string> | null })?.ui?.[`ayuda.${key}`] ?? HELP_DEFAULT[key];
    const out: Block[] = [];
    for (const line of raw.split('\n')) {
      const l = line.trim();
      const last = out[out.length - 1];
      if (!l) { out.push({ t: 'p', items: [] }); continue; }
      if (l.startsWith('## ')) out.push({ t: 'h', items: [l.slice(3)] });
      else if (l.startsWith('- ')) { if (last?.t === 'ul') last.items.push(l.slice(2)); else out.push({ t: 'ul', items: [l.slice(2)] }); }
      else if (/^\d+\.\s/.test(l)) { const x = l.replace(/^\d+\.\s/, ''); if (last?.t === 'ol') last.items.push(x); else out.push({ t: 'ol', items: [x] }); }
      else if (last?.t === 'p') last.items.push(l);
      else out.push({ t: 'p', items: [l] });
    }
    return out.filter(b => b.items.length);
  });
</script>

<aside class="ayuda" aria-label="Ayuda">
  <div class="cab">
    <strong>Ayuda · {HELP_TITLES[key]}</strong>
    <button type="button" class="cerrar" aria-label="Cerrar la ayuda" onclick={onclose}>×</button>
  </div>
  <div class="cuerpo">
    {#each blocks as b, i (i)}
      {#if b.t === 'h'}<h3>{b.items[0]}</h3>
      {:else if b.t === 'ul'}<ul>{#each b.items as it, j (j)}<li>{it}</li>{/each}</ul>
      {:else if b.t === 'ol'}<ol>{#each b.items as it, j (j)}<li>{it}</li>{/each}</ol>
      {:else}<p>{b.items.join(' ')}</p>{/if}
    {/each}
  </div>
</aside>

<style>
  .ayuda { width: 360px; flex-shrink: 0; background: #F7F8FC; border-left: 1px solid var(--linea); display: flex; flex-direction: column; position: sticky; top: 0; height: 100vh; overflow-y: auto; }
  .cab { display: flex; align-items: center; justify-content: space-between; padding: 16px 18px; border-bottom: 4px solid var(--azul); background: var(--info); position: sticky; top: 0; }
  .cerrar { font: inherit; font-size: 24px; line-height: 1; width: 40px; height: 40px; border: 0; background: transparent; cursor: pointer; color: var(--noche); }
  .cuerpo { padding: 16px 20px 28px; font-size: 14px; line-height: 1.55; }
  .cuerpo h3 { font-size: 15px; color: var(--azul); margin: 16px 0 6px; font-weight: 500; }
  .cuerpo p { margin: 0 0 10px; }
  .cuerpo ul, .cuerpo ol { margin: 0 0 10px; padding-left: 20px; display: flex; flex-direction: column; gap: 4px; }
  @media (max-width: 960px) { .ayuda { position: fixed; right: 0; top: 0; z-index: 20; box-shadow: -10px 0 30px rgba(30,40,90,.18); max-width: 92vw; } }
</style>
