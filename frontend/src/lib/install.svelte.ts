// Instalación de la aplicación (PWA). El modo docente exige usarla instalada.
// Los navegadores no permiten instalar sin un gesto de la persona: se ofrece el botón
// (Chrome, Edge) o las instrucciones (Safari en iPad/iPhone).

interface BeforeInstallPromptEvent extends Event {
  prompt: () => Promise<void>;
  userChoice: Promise<{ outcome: 'accepted' | 'dismissed' }>;
}

const ua = navigator.userAgent;
const standaloneNow = () =>
  matchMedia('(display-mode: standalone)').matches || matchMedia('(display-mode: window-controls-overlay)').matches ||
  (navigator as unknown as { standalone?: boolean }).standalone === true;

export const install = $state({
  standalone: standaloneNow(),
  canPrompt: false,
  installed: false,
  ios: /iPad|iPhone|iPod/.test(ua) || (ua.includes('Macintosh') && navigator.maxTouchPoints > 1),
  firefox: /Firefox\//.test(ua),
});

/** Se exige instalar en modo docente salvo que la construcción lo desactive (pruebas automáticas). */
export const REQUIRE_INSTALL = (import.meta.env.VITE_REQUIRE_INSTALL as string | undefined) !== 'false';

let deferred: BeforeInstallPromptEvent | null = null;

addEventListener('beforeinstallprompt', (e) => {
  e.preventDefault();
  deferred = e as BeforeInstallPromptEvent;
  install.canPrompt = true;
});
addEventListener('appinstalled', () => { install.installed = true; install.canPrompt = false; });
matchMedia('(display-mode: standalone)').addEventListener('change', () => (install.standalone = standaloneNow()));

export async function promptInstall() {
  if (!deferred) return;
  await deferred.prompt();
  const { outcome } = await deferred.userChoice;
  if (outcome === 'accepted') install.installed = true;
  deferred = null; install.canPrompt = false;
}
