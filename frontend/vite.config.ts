import { defineConfig } from 'vite';
import { svelte } from '@sveltejs/vite-plugin-svelte';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  // Fecha de la última versión publicada, visible en la página de inicio
  define: { __FECHA_ACTUALIZACION__: JSON.stringify(new Date().toISOString().slice(0, 10)) },
  plugins: [
    svelte(),
    VitePWA({
      registerType: 'autoUpdate',
      includeAssets: ['icon.svg'],
      manifest: {
        name: 'Prisma LEdui',
        short_name: 'Prisma LEdui',
        description: 'Respuesta educativa inclusiva. Servicio de Innovación Educativa · DG de Innovación Educativa y Centros · Consejería de Educación, Cultura y Deportes de Castilla-La Mancha',
        lang: 'es',
        theme_color: '#1C2A50',
        background_color: '#FFFFFF',
        display: 'standalone',
        start_url: '/',
        icons: [
          { src: 'icon-192.png', sizes: '192x192', type: 'image/png' },
          { src: 'icon-512.png', sizes: '512x512', type: 'image/png' },
          { src: 'icon-512.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' },
        ],
      },
      workbox: { navigateFallback: '/index.html', globPatterns: ['**/*.{js,css,html,svg,png,woff2}'] },
    }),
  ],
});
