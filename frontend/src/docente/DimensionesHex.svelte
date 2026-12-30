<script lang="ts">
  // Las seis dimensiones explicadas con el hexágono: al elegir una, se resalta su sector.
  import { colorDim } from './colores';

  const DIMS = [
    { t: 'Lingüística', r: 'Reglas 1 y 3', q: '¿Entiende el lenguaje? ¿Lo interpreta al pie de la letra?', tea: ['Interpretación literal', 'Ironías y metáforas', 'Dobles sentidos'] },
    { t: 'Estructura y autonomía', r: 'Reglas 2, 5 y 6', q: '¿Sabe por dónde empezar y qué se espera?', tea: ['Anticipación y rutinas', 'Iniciar la tarea', 'Organizar los pasos'] },
    { t: 'Regulación emocional y sensorial', r: 'Regla 4', q: '¿Se bloquea ante el error? ¿Le afectan el ruido o la luz intensa?', tea: ['Ansiedad ante lo nuevo', 'Gestión del error', 'Ruido, luz intensa y otros estímulos'] },
    { t: 'Multimodal y visual', r: 'Regla 10', q: '¿Comprende y se expresa mejor con apoyos visuales?', tea: ['Pensamiento visual', 'Agendas y pictogramas', 'Esquemas'] },
    { t: 'Social y comunicativa', r: 'Regla 7', q: '¿Necesita apoyo para interactuar y trabajar con otros?', tea: ['Interacción social', 'Trabajo en grupo', 'Lectura de situaciones sociales'] },
    { t: 'Implicación', r: 'Reglas 8 y 9', q: '¿Encuentra sentido a la tarea? ¿El reto se ajusta a lo que necesita?', tea: ['Intereses intensos como motor', 'Reto ajustado a cada estudiante'] },
  ];
  let activa = $state(0);

  const CX = 150, CY = 150, R = 120;
  const v = (i: number, f = 1) => { const a = (-90 + 60 * i) * Math.PI / 180; return [CX + R * f * Math.cos(a), CY + R * f * Math.sin(a)] as const; };
  const p = (x: readonly [number, number]) => `${x[0].toFixed(1)},${x[1].toFixed(1)}`;
  const centro = (i: number) => { const a = (-60 + 60 * i) * Math.PI / 180; return [CX + R * 0.62 * Math.cos(a), CY + R * 0.62 * Math.sin(a)] as const; };
</script>

<div class="dimhex">
  <figure>
    <svg viewBox="0 0 300 300" role="img" aria-label={`Hexágono de Prisma: ${DIMS[activa]!.t} resaltada`}>
      {#each DIMS as d, i (d.t)}
        <polygon points={`${CX},${CY} ${p(v(i))} ${p(v(i + 1))}`} fill={colorDim(i + 1)} fill-opacity={activa === i ? 1 : 0.22}
          stroke="#FFF" stroke-width="3" class="sector" role="button" tabindex="-1" aria-label={d.t}
          onclick={() => (activa = i)} onkeydown={() => {}} />
        <text x={centro(i)[0]} y={centro(i)[1] + 9} text-anchor="middle" class="num" class:on={activa === i}>{i + 1}</text>
      {/each}
    </svg>
  </figure>

  <ol class="lista">
    {#each DIMS as d, i (d.t)}
      <li style:--c={colorDim(i + 1)} class:activa={activa === i}>
        <button type="button" aria-pressed={activa === i} onclick={() => (activa = i)} onmouseenter={() => (activa = i)} onfocus={() => (activa = i)}>
          <span class="dn">{i + 1}</span>
          <span class="tx">
            <b>{d.t}</b>
            <span class="q">{d.q}</span>
            {#if activa === i}<span class="tea"><strong>En el TEA</strong>{#each d.tea as t (t)}<span class="chip">{t}</span>{/each}</span>{/if}
          </span>
        </button>
      </li>
    {/each}
  </ol>
</div>

<style>
  .dimhex { display: grid; grid-template-columns: minmax(0, 380px) minmax(0, 1fr); gap: 36px; align-items: start; }
  figure { margin: 0; display: flex; flex-direction: column; gap: 10px; position: sticky; top: 16px; }
  svg { width: 100%; height: auto; }
  .sector { cursor: pointer; transition: fill-opacity .25s; }
  .num { font-size: 26px; font-weight: 700; fill: #FFF; pointer-events: none; opacity: .75; }
  .num.on { opacity: 1; }
  .lista { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 8px; }
  .lista button { width: 100%; display: flex; gap: 14px; align-items: flex-start; text-align: left; background: #F2F3F5; border: 0; border-left: 5px solid var(--c); padding: 12px 16px; font: inherit; color: var(--tinta); cursor: pointer; }
  .activa button { background: color-mix(in srgb, var(--c) 10%, #FFF); box-shadow: 0 4px 14px rgba(28,42,80,.08); }
  .dn { flex-shrink: 0; width: 30px; height: 30px; border-radius: 50%; background: var(--c); color: #FFF; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .tx { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 8px; }
  .tx b { font-size: 16px; font-weight: 500; color: var(--marino); }
  .q { flex-basis: 100%; font-size: 14.5px; color: var(--gris); }
  .tea { flex-basis: 100%; display: flex; flex-wrap: wrap; align-items: center; gap: 6px; font-size: 14px; color: var(--tinta); margin-top: 6px; }
  .tea strong { font-weight: 600; margin-right: 2px; }
  .chip { padding: 3px 10px; border-radius: 999px; background: #FFF; border: 1px solid color-mix(in srgb, var(--c) 45%, #FFF); }
  @media (max-width: 860px) { .dimhex { grid-template-columns: 1fr; } figure { position: static; max-width: 300px; margin: 0 auto; } }
</style>
