<script lang="ts">
  // Ficha de identificación de lo que se imprime (perfil o plan): de quién es, quién lo hizo y cuándo.
  // También fija el nombre de archivo que propone el navegador al guardar como PDF (el título de la página).
  import { db, type Teacher } from '../lib/db';
  import { fechaCorta } from '../lib/nombres';

  let { titulo, filas, archivo }: {
    titulo: string;
    /** Datos propios del documento (alumno, grupo, fechas…). Los del docente y el centro se añaden solos. */
    filas: [string, string][];
    /** Nombre de archivo sin extensión */
    archivo: string;
  } = $props();

  let teacher = $state<Teacher | null>(null);
  let center = $state('');
  db.teacher().then(t => (teacher = t ?? null));
  db.centerCode().then(c => (center = c ?? ''));

  $effect(() => {
    const before = document.title;
    const set = () => { document.title = archivo; };
    const reset = () => { document.title = before; };
    addEventListener('beforeprint', set);
    addEventListener('afterprint', reset);
    return () => { removeEventListener('beforeprint', set); removeEventListener('afterprint', reset); reset(); };
  });

  const todas = $derived<[string, string][]>([
    ...filas,
    ['Docente', teacher?.nombre ?? '—'],
    ['Centro', teacher ? `${teacher.centro}${center ? ` (${center})` : ''}` : center || '—'],
    ['Localidad', teacher ? `${teacher.localidad} (${teacher.provincia})` : '—'],
  ]);
</script>

<!-- En pantalla, una sola línea discreta; la ficha completa solo al imprimir -->
<p class="linea no-print" aria-label="Datos del documento">{todas.map(([, v]) => v).filter(v => v && v !== '—').join(' · ')}</p>
<section class="cab-impresion solo-print" aria-label="Datos del documento para imprimir">
  <div class="titulo"><strong>{titulo}</strong><span>Prisma LEdui · impreso el {fechaCorta(new Date())}</span></div>
  <dl>
    {#each todas as [k, v] (k)}<div><dt>{k}</dt><dd>{v}</dd></div>{/each}
  </dl>
</section>

<style>
  .linea { margin: -6px 0 0; font-size: 13px; color: var(--gris-2, #8A90A8); }
  .cab-impresion { border: 1px solid var(--linea); border-radius: 12px; padding: 12px 16px; display: flex; flex-direction: column; gap: 8px; background: #FAFBFD; }
  .titulo { display: flex; justify-content: space-between; gap: 12px; flex-wrap: wrap; font-size: 14px; color: var(--noche); }
  .titulo span { font-size: 12px; color: var(--gris-2); }
  dl { margin: 0; display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 6px 18px; }
  dl div { display: flex; flex-direction: column; min-width: 0; }
  dt { font-size: 11px; text-transform: uppercase; letter-spacing: .04em; color: var(--gris-2); }
  dd { margin: 0; font-size: 14px; }
  @media screen { .cab-impresion { display: none; } }
  @media print {
    .cab-impresion { border-color: #999; background: #FFF; break-inside: avoid; }
    dl { grid-template-columns: repeat(3, 1fr); }
  }
</style>
