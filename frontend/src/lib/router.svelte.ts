// Navegación sencilla por almohadilla: #/grupos, #/grupo/<id>, #/sesion, #/perfil/<id>/<num>…
export const route = $state({ path: location.hash.slice(1) || '/' });

addEventListener('hashchange', () => { route.path = location.hash.slice(1) || '/'; scrollTo(0, 0); });

export function go(path: string) { location.hash = path; }

/** Devuelve los parámetros si la ruta encaja con el patrón (':x' = parámetro). */
export function match(pattern: string): Record<string, string> | null {
  const a = pattern.split('/'), b = route.path.split('/');
  if (a.length !== b.length) return null;
  const out: Record<string, string> = {};
  for (let i = 0; i < a.length; i++) {
    const p = a[i]!, v = b[i]!;
    if (p.startsWith(':')) out[p.slice(1)] = decodeURIComponent(v);
    else if (p !== v) return null;
  }
  return out;
}
