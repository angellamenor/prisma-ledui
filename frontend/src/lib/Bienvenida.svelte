<script lang="ts">
  // Animación de entrada: la luz llega al prisma y se forma el arcoíris.
  // Una vez por sesión; se puede saltar con un toque o una tecla; se omite si el sistema pide menos movimiento.
  import Prisma from './Prisma.svelte';
  import Beta from './Beta.svelte';
  let { ondone }: { ondone: () => void } = $props();
  let leaving = $state(false);
  let finished = false;

  function end() {
    if (finished) return;
    finished = true; leaving = true;
    setTimeout(ondone, 350);
  }
  $effect(() => {
    const t = setTimeout(end, 2900);
    const k = () => end();
    addEventListener('keydown', k);
    return () => { clearTimeout(t); removeEventListener('keydown', k); };
  });
</script>

<button type="button" class="splash" class:leaving onclick={end} aria-label="Prisma LEdui. Pulsa para continuar">
  <div class="escena"><Prisma size={420} animated wide /></div>
  <span class="nombre">Prisma <b>LEdui</b></span>
  <span class="lema">Cada alumno, su luz</span>
  <span class="beta-splash"><Beta grande /> Versión en pruebas</span>
</button>

<style>
  .splash { position: fixed; inset: 0; z-index: 50; border: 0; cursor: pointer; font: inherit; background: radial-gradient(circle at 50% 45%, #2E3A7A 0%, #252B54 55%, #1B2042 100%); display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 22px; transition: opacity .35s ease; }
  .splash.leaving { opacity: 0; }
  .escena { width: 100vw; display: flex; justify-content: center; overflow: hidden; margin-bottom: -70px; }
  .escena :global(svg) { max-width: none; flex-shrink: 0; }
  .nombre { font-family: Roboto, sans-serif; font-size: 34px; font-weight: 300; color: #FFFFFF; letter-spacing: .01em; animation: aparece .6s ease 1.7s both; }
  .nombre b { font-weight: 500; color: #9FB0EC; }
  .lema { font-family: 'Atkinson Hyperlegible Next', sans-serif; font-size: 17px; color: #C8D2EA; animation: aparece .6s ease 2s both; }
  @keyframes aparece { from { opacity: 0; transform: translateY(6px) } to { opacity: 1; transform: none } }
  @media (prefers-reduced-motion: reduce) { .nombre, .lema { animation: none; } }
  .beta-splash { display: inline-flex; align-items: center; gap: 12px; color: #FFE2A8; font-size: 16px; letter-spacing: .04em; opacity: 0; animation: aparece-beta .6s ease-out 1.2s forwards; }
  @keyframes aparece-beta { to { opacity: 1; } }
  @media (prefers-reduced-motion: reduce) { .beta-splash { animation: none; opacity: 1; } }
</style>
