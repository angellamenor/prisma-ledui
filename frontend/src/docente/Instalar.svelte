<script lang="ts">
  import Prisma from '../lib/Prisma.svelte';
  import Creditos from '../lib/Creditos.svelte';
  import { install, promptInstall } from '../lib/install.svelte';
</script>

<div class="instalar">
  <div class="caja">
    <Prisma size={84} />
    <h1>Instala Prisma LEdui en este equipo</h1>
    <p>Como docente, Prisma LEdui se usa siempre como aplicación instalada. Así:</p>
    <ul>
      <li><strong>Los datos del alumnado se quedan en este equipo.</strong> Nombres, respuestas y perfiles nunca se envían a ningún servidor.</li>
      <li><strong>Funciona sin conexión</strong> para consultar grupos, perfiles y fichas.</li>
      <li><strong>La tienes a mano</strong> en el escritorio o en el menú de aplicaciones, como cualquier otro programa.</li>
    </ul>

    {#if install.installed}
      <div class="aviso ok">Instalada. Ábrela desde el escritorio o el menú de aplicaciones: «Prisma LEdui». Ya puedes cerrar esta pestaña.</div>
    {:else if install.canPrompt}
      <button type="button" class="btn fuerte grande" onclick={promptInstall}>Instalar Prisma LEdui</button>
      <span class="muted">Tardará unos segundos. Después se abrirá en su propia ventana.</span>
    {:else if install.ios}
      <div class="pasos">
        <strong>En el iPad o iPhone (con Safari):</strong>
        <ol>
          <li>Pulsa el botón <strong>Compartir</strong> (el cuadrado con una flecha hacia arriba).</li>
          <li>Elige <strong>Añadir a pantalla de inicio</strong> y pulsa <strong>Añadir</strong>.</li>
          <li>Abre <strong>Prisma LEdui</strong> desde la pantalla de inicio.</li>
        </ol>
      </div>
    {:else if install.firefox}
      <div class="aviso revisar">Este navegador no permite instalar aplicaciones. Abre esta misma dirección en <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong> para instalarla.</div>
    {:else}
      <div class="pasos">
        <strong>Si no aparece el botón de instalar:</strong>
        <ol>
          <li>Usa <strong>Google Chrome</strong> o <strong>Microsoft Edge</strong>.</li>
          <li>Busca el icono de instalar a la derecha de la barra de direcciones, o abre el menú <strong>⋮</strong> → <strong>Instalar Prisma LEdui</strong> (en Edge: <strong>Aplicaciones → Instalar este sitio como aplicación</strong>).</li>
          <li>Si ya la instalaste, ábrela desde el escritorio o el menú de aplicaciones.</li>
        </ol>
      </div>
    {/if}
  </div>
  <Creditos />
</div>

<style>
  .instalar { min-height: 100vh; background: #F4F6FC; display: flex; flex-direction: column; }
  .caja { flex: 1; width: 100%; max-width: 640px; margin: 0 auto; padding: 48px 24px; display: flex; flex-direction: column; gap: 16px; align-items: flex-start; }
  .caja h1 { font-size: 30px; }
  ul, ol { margin: 0; padding-left: 22px; display: flex; flex-direction: column; gap: 8px; line-height: 1.5; }
  .grande { min-height: 54px; font-size: 18px; padding: 0 30px; }
  .pasos { background: #FFF; border: 1px solid var(--linea); border-radius: 12px; padding: 18px 20px; display: flex; flex-direction: column; gap: 10px; width: 100%; }
</style>
