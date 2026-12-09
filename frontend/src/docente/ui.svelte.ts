// Estado de interfaz compartido entre pantallas del docente.
const leer = (k: string) => { try { return localStorage.getItem(k); } catch { return null; } };
const guardar = (k: string, v: string) => { try { localStorage.setItem(k, v); } catch { /* sin almacenamiento */ } };

export const ui = $state({
  /** Panel lateral de ayuda abierto (cerrado por defecto; recuerda si el docente lo deja abierto) */
  help: leer('ayuda') === 'si',
  /** ¿Ha descubierto ya el botón de ayuda? Hasta entonces, el botón brilla para llamar la atención */
  ayudaVista: leer('ayuda-vista') === 'si',
});

export function setHelp(on: boolean) {
  ui.help = on;
  guardar('ayuda', on ? 'si' : 'no');
  if (!ui.ayudaVista) { ui.ayudaVista = true; guardar('ayuda-vista', 'si'); }
}
