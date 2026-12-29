<script lang="ts">
  // Presentación animada que aparece una vez, al pulsar "Empezar": explica los tres pasos.
  import { onDestroy } from 'svelte';
  import HexAlumno from './HexAlumno.svelte';

  let { onclose }: { onclose: () => void } = $props();

  let escena = $state(0);
  let t = $state(0);           // pulsos dentro de cada escena (para animar avatares)
  const DURACION = 5;          // pulsos de 1,1 s por escena
  const reducido = matchMedia('(prefers-reduced-motion: reduce)').matches;

  const reloj = setInterval(() => {
    t++;
    if (!reducido && t >= DURACION && escena < 2) { escena++; t = 0; }
  }, 1100);
  onDestroy(() => clearInterval(reloj));

  function ir(n: number) { escena = n; t = 0; }
  const estado = (i: number) => (t > i + 2 ? 'fin' : t > i ? 'curso' : 'espera') as 'espera' | 'curso' | 'fin';

  const PASOS = [
    { titulo: 'Crea el grupo', color: 'var(--magenta)' },
    { titulo: 'Tu observación y la voz del alumnado', color: 'var(--azul-jccm)' },
    { titulo: 'Perfil y apoyos', color: 'var(--lima)' },
  ];
  const TEXTOS = [
    'Pega la lista de tu clase. Los nombres se quedan en este equipo.',
    'Aportas tu observación de cada alumno o alumna. Si quieres, el alumnado da su opinión desde su dispositivo o en papel.',
    'Cada alumno o alumna tiene su perfil con apoyos para el aula, y el grupo, su plan para toda la clase.',
  ];
  const NOMBRES = ['García López, Ana', 'Martín Ruiz, Hugo', 'Sánchez Gil, Lucía', 'Pérez Díaz, Mario'];
</script>

<div class="velo" role="dialog" aria-modal="true" aria-label="Cómo funciona Prisma LEdui">
  <div class="tarjeta">
    <p class="ante">Así funciona Prisma LEdui</p>

    <div class="escenario" aria-hidden="true">
      {#key escena}
        {#if escena === 0}
          <div class="lista">
            {#each NOMBRES as n, i (n)}<div class="linea" style:animation-delay={`${0.3 + i * 0.5}s`}><b>{i + 1}</b>{n}</div>{/each}
          </div>
        {:else if escena === 1}
          <div class="avatares">
            {#each [3, 6, 9] as n, i (n)}<div class="av"><HexAlumno niveles={{ 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1 }} voz={estado(i) === 'fin' ? null : estado(i) === 'curso' ? 'habla' : 'espera'} progreso={Math.max(0, Math.min(1, (t - i) / 3))} /></div>{/each}
            <div class="docente"><svg viewBox="0 0 48 60"><rect x="4" y="6" width="40" height="50" rx="6" /><path d="M14 22l5 5 11-11M14 38h20M14 46h14" /></svg></div>
          </div>
        {:else}
          <div class="hexagono">
            <svg viewBox="-60 -60 120 120">
              <polygon class="marco" points="0,-50 43.3,-25 43.3,25 0,50 -43.3,25 -43.3,-25" />
              <polygon class="forma" points="0,-38 30,-17 22,13 0,26 -35,20 -18,-10" />
            </svg>
            <div class="fichas"><span>En el aula</span><span>Con IA</span></div>
          </div>
        {/if}
      {/key}
    </div>

    <div class="texto">
      <span class="n" style:background={PASOS[escena]!.color}>{escena + 1}</span>
      <div>
        <h2>{PASOS[escena]!.titulo}</h2>
        <p>{TEXTOS[escena]}</p>
      </div>
    </div>

    <div class="pie">
      <div class="puntos">
        {#each [0, 1, 2] as i (i)}<button type="button" class:activo={escena === i} aria-label={`Paso ${i + 1}`} onclick={() => ir(i)}></button>{/each}
      </div>
      {#if escena < 2}
        <button type="button" class="btn secundario" onclick={onclose}>Saltar</button>
        <button type="button" class="btn fuerte" onclick={() => ir(escena + 1)}>Siguiente</button>
      {:else}
        <button type="button" class="btn fuerte" onclick={onclose}>Ir a Mis grupos</button>
      {/if}
    </div>
  </div>
</div>

<style>
  .velo { position: fixed; inset: 0; z-index: 40; background: rgba(28,42,80,.72); display: flex; align-items: center; justify-content: center; padding: 20px; animation: aparece .3s ease-out; }
  .tarjeta { background: #FFF; border-radius: 24px; width: min(640px, 100%); padding: 28px; display: flex; flex-direction: column; gap: 22px; box-shadow: 0 24px 60px rgba(0,0,0,.25); border-top: 8px solid var(--marino); }
  .ante { margin: 0; font-size: 14px; font-weight: 500; color: var(--gris-2); text-transform: uppercase; letter-spacing: .06em; }
  .escenario { height: 220px; border-radius: 18px; background: #F4F6FC; display: flex; align-items: center; justify-content: center; overflow: hidden; }
  .texto { display: flex; gap: 16px; align-items: flex-start; min-height: 84px; }
  .texto .n { flex-shrink: 0; width: 44px; height: 44px; border-radius: 50%; color: #FFF; font-size: 22px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; }
  .texto h2 { color: var(--marino); }
  .texto p { margin: 4px 0 0; color: var(--gris); }
  .pie { display: flex; align-items: center; gap: 10px; }
  .puntos { display: flex; gap: 8px; margin-right: auto; }
  .puntos button { width: 10px; height: 10px; border-radius: 50%; border: 0; padding: 0; background: #C9CEDF; cursor: pointer; }
  .puntos button.activo { background: var(--marino); width: 26px; border-radius: 5px; }

  .lista { width: 320px; background: #FFF; border-radius: 12px; padding: 14px; box-shadow: 0 6px 18px rgba(28,42,80,.08); display: flex; flex-direction: column; gap: 8px; }
  .linea { display: flex; gap: 12px; font-size: 14px; padding: 6px 8px; border-radius: 6px; background: #F6F7FB; opacity: 0; animation: entra .5s ease-out forwards; }
  .linea b { color: var(--magenta); min-width: 16px; }

  .avatares { display: flex; align-items: flex-end; gap: 22px; }
  .av { width: 86px; height: 92px; }
  .docente { width: 64px; height: 80px; margin-left: 18px; animation: entra .6s 2.4s ease-out both; }
  .docente svg { width: 100%; height: 100%; fill: #FFF; stroke: var(--azul-jccm); stroke-width: 3; stroke-linecap: round; stroke-linejoin: round; }

  .hexagono { display: flex; align-items: center; gap: 26px; }
  .hexagono svg { width: 180px; height: 180px; }
  .marco { fill: #FFF; stroke: #C9CEDF; stroke-width: 1.5; }
  .forma { fill: rgba(127,205,67,.35); stroke: #4E9A2A; stroke-width: 2.5; stroke-linejoin: round; transform-origin: 0 0; animation: crece 1.2s .3s cubic-bezier(.3,1.4,.5,1) both; }
  .fichas { display: flex; flex-direction: column; gap: 10px; }
  .fichas span { background: #FFF; border-left: 5px solid var(--lima); border-radius: 8px; padding: 10px 16px; font-size: 14px; font-weight: 500; box-shadow: 0 4px 12px rgba(28,42,80,.08); animation: entra .5s ease-out both; }
  .fichas span:first-child { animation-delay: 1.4s; }
  .fichas span:last-child { animation-delay: 1.9s; border-color: var(--magenta); }

  @keyframes aparece { from { opacity: 0; } }
  @keyframes entra { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: none; } }
  @keyframes crece { from { transform: scale(0); } to { transform: scale(1); } }
  @media (prefers-reduced-motion: reduce) { .velo, .linea, .docente, .forma, .fichas span { animation: none; opacity: 1; } }
  @media (max-width: 560px) { .avatares { gap: 10px; } .av { width: 64px; height: 70px; } .docente { display: none; } }
</style>
