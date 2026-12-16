<script lang="ts" module>
  export type Paso = 1 | 2 | 3 | 4;
  export const PASOS: { n: Paso; titulo: string; detalle: string; color: string }[] = [
    { n: 1, titulo: 'Crea el grupo', detalle: 'Pega la lista de clase', color: 'var(--magenta)' },
    { n: 2, titulo: 'Tu observación', detalle: 'Con lo que te informa orientación', color: 'var(--azul-jccm)' },
    { n: 3, titulo: 'Voz del alumnado', detalle: 'Opcional: en el aula o en papel', color: 'var(--naranja)' },
    { n: 4, titulo: 'Perfil y apoyos', detalle: 'Y adapta con Copilot', color: 'var(--lima)' },
  ];
</script>

<script lang="ts">
  // Barra superior con los tres pasos de Prisma LEdui: indica en todo momento dónde está el docente.
  let { actual, grupo = null }: { actual: Paso | null; grupo?: string | null } = $props();
  const href = (n: Paso) => (n === 1 ? '#/' : grupo ? `#/grupo/${grupo}` : null);
</script>

<nav class="pasos-app" aria-label="Pasos">
  <ol>
    {#each PASOS as p (p.n)}
      {@const enlace = href(p.n)}
      <li class:actual={actual === p.n} class:hecho={actual !== null && p.n < actual} style:--c={p.color}>
        {#if enlace && actual !== p.n}
          <a href={enlace}><span class="num">{p.n}</span><span class="txt"><b>{p.titulo}</b><small>{p.detalle}</small></span></a>
        {:else}
          <span class="etapa" aria-current={actual === p.n ? 'step' : undefined}><span class="num">{p.n}</span><span class="txt"><b>{p.titulo}</b><small>{p.detalle}</small></span></span>
        {/if}
      </li>
    {/each}
  </ol>
</nav>

<style>
  .pasos-app { background: #FFF; border-bottom: 1px solid var(--linea); padding: 14px 24px 10px; }
  ol { list-style: none; margin: 0 auto; padding: 0; max-width: 1192px; display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
  li { position: relative; }
  a, .etapa { display: flex; align-items: center; gap: 12px; padding: 8px 14px; border-radius: 999px; text-decoration: none; color: var(--gris-2); border: 2px solid transparent; height: 100%; }
  a:hover { background: #F4F5FA; color: var(--tinta); }
  .num { flex-shrink: 0; width: 36px; height: 36px; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center;
    font-size: 17px; font-weight: 700; color: #FFF; background: #C9CDDA; }
  .txt { display: flex; flex-direction: column; line-height: 1.2; min-width: 0; }
  b { font-weight: 500; font-size: 15px; }
  small { font-size: 12px; color: var(--gris-2); }
  .hecho .num { background: var(--c); opacity: .55; }
  .actual .etapa { border-color: var(--c); background: #FFF; color: var(--marino); box-shadow: 0 6px 18px rgba(28,42,80,.10); }
  .actual .num { background: var(--c); }
  .actual b { font-weight: 700; }
  @media (max-width: 720px) { small { display: none; } .pasos-app { padding: 10px 12px 8px; } a, .etapa { padding: 6px 8px; gap: 8px; } b { font-size: 13px; } }
</style>
