// Estado de interfaz compartido entre pantallas del docente.
export const ui = $state({
  /** Panel lateral de ayuda abierto */
  help: localStorage.getItem('ayuda') !== 'no',
});

export function setHelp(on: boolean) {
  ui.help = on;
  localStorage.setItem('ayuda', on ? 'si' : 'no');
}
