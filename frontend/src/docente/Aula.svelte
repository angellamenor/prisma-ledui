<script lang="ts" module>
  export interface EstadoFicha {
    obs: boolean; test: boolean; papel: boolean; niveles: Record<number, number> | null;
    /** Mientras hay una sesión de voz abierta y el alumno aún no ha enviado: esperando o respondiendo */
    voz?: 'espera' | 'habla' | null; progreso?: number; hechas?: string;
  }
</script>

<script lang="ts">
  // El aula de un vistazo: una ficha por alumno, colocada como se sienta en clase.
  // Cada alumno es un hexágono: dormido hasta tu observación; después, despierto y con los colores
  // de sus dimensiones (las que conviene atender resaltan). Fondo azul claro con tu observación,
  // verde si además ha dado su voz. Al pulsar: "Editar observaciones" o "Ver orientaciones".
  // Con "Organizar clase" se arrastran (o se toca una ficha y luego el sitio) y se guarda la colocación.
  import type { Group } from '../lib/db';
  import { nombreCorto } from '../lib/nombres';
  import HexAlumno from './HexAlumno.svelte';
  import Iconos from './Iconos.svelte';


  let { group, estado, onguardar }: {
    group: Group;
    estado: Record<number, EstadoFicha>;
    onguardar: (asientos: Record<number, number>, columnas: number) => void;
  } = $props();

  // svelte-ignore state_referenced_locally
  let columnas = $state(group.columnas ?? 6);
  // svelte-ignore state_referenced_locally
  let asientos = $state<Record<number, number>>(colocar(group.asientos ?? {}, group.columnas ?? 6));
  let mover = $state(false);
  let elegido = $state<number | null>(null);
  let menu = $state<number | null>(null);   // ficha con el menú abierto

  // Quien no tiene sitio guardado se coloca en el primer hueco libre, en orden de lista
  function colocar(base: Record<number, number>, cols: number): Record<number, number> {
    const r: Record<number, number> = {};
    const usados = new Set<number>();
    for (const s of group.students) {
      const p = base[s.num];
      if (p !== undefined && !usados.has(p)) { r[s.num] = p; usados.add(p); }
    }
    let i = 0;
    for (const s of group.students) {
      if (r[s.num] !== undefined) continue;
      while (usados.has(i)) i++;
      r[s.num] = i; usados.add(i);
    }
    void cols;
    return r;
  }

  const ocupado = $derived(Object.fromEntries(Object.entries(asientos).map(([n, p]) => [p, Number(n)])) as Record<number, number>);
  const huecos = $derived.by(() => {
    const max = Math.max(group.students.length - 1, ...Object.values(asientos));
    return (Math.ceil((max + 1) / columnas) + (mover ? 1 : 0)) * columnas; // al organizar, una fila libre para recolocar
  });
  const atender = (e?: EstadoFicha) => !!e?.niveles && Math.max(...Object.values(e.niveles)) >= 3;

  function soltar(num: number, destino: number) {
    const otro = ocupado[destino];
    const origen = asientos[num]!;
    const nuevo = { ...asientos, [num]: destino };
    if (otro !== undefined && otro !== num) nuevo[otro] = origen; // intercambian el sitio
    asientos = nuevo;
    elegido = null;
    onguardar(asientos, columnas);
  }
  function tocarHueco(p: number) {
    if (!mover) return;
    const n = ocupado[p];
    if (elegido === null) { if (n !== undefined) elegido = n; return; }
    if (n === elegido) { elegido = null; return; }
    soltar(elegido, p);
  }
  function cambiarColumnas(c: number) { columnas = c; onguardar(asientos, columnas); }
  function ordenLista() { asientos = colocar({}, columnas); onguardar(asientos, columnas); }
</script>

<svelte:window onclick={() => (menu = null)} onkeydown={ev => { if (ev.key === 'Escape') menu = null; }} />

<div class="aula" class:moviendo={mover}>
  <div class="barra">
    <div class="herr">
      {#if mover}
        <label class="cols">Columnas
          <select value={columnas} onchange={e => cambiarColumnas(Number((e.target as HTMLSelectElement).value))}>
            {#each [4, 5, 6, 7, 8] as c (c)}<option value={c}>{c}</option>{/each}
          </select>
        </label>
        <button type="button" class="btn peq secundario" onclick={ordenLista}>Orden de lista</button>
      {/if}
      <button type="button" class="organizar" class:activo={mover} aria-pressed={mover}
        onclick={() => { mover = !mover; elegido = null; menu = null; }}>{mover ? '✓ Hecho' : 'Organizar clase'}</button>
    </div>
  </div>
  {#if mover}<p class="muted ayuda-mover">Arrastra cada ficha a su sitio, o toca una ficha y después el sitio. Si el sitio está ocupado, se intercambian.</p>{/if}

  <ol class="asientos" style:--cols={columnas}>
    {#each Array.from({ length: huecos }, (_, p) => p) as p (p)}
      {@const num = ocupado[p]}
      {@const s = num !== undefined ? group.students.find(x => x.num === num) : undefined}
      {@const e = num !== undefined ? estado[num] : undefined}
      <li class="hueco" class:vacio={!s}
        ondragover={ev => { if (mover) ev.preventDefault(); }}
        ondrop={ev => { ev.preventDefault(); const n = Number(ev.dataTransfer?.getData('text/plain')); if (n) soltar(n, p); }}>
        {#if s && num !== undefined}
          {#if mover}
            <button type="button" class="ficha" class:elegida={elegido === num} draggable="true"
              ondragstart={ev => ev.dataTransfer?.setData('text/plain', String(num))}
              onclick={() => tocarHueco(p)} aria-label={`Colocar a ${s.nombre}`}>
              {@render contenido(s.nombre, num, e)}
            </button>
          {:else if !e?.obs}
            <a class="ficha" href={`#/observacion/${group.id}/${num}`} aria-label={`${nombreCorto(s.nombre)}: hacer tu observación`}>
              {@render contenido(s.nombre, num, e)}
            </a>
          {:else}
            <button type="button" class="ficha" class:observada={!e.test} class:convoz={e.test} class:respondiendo={e.voz === 'habla'} class:atender={atender(e)}
              aria-haspopup="menu" aria-expanded={menu === num} aria-label={`${nombreCorto(s.nombre)}: opciones`}
              onclick={ev => { ev.stopPropagation(); menu = menu === num ? null : num; }}>
              {@render contenido(s.nombre, num, e)}
            </button>
            {#if menu === num}
              <div class="menu-ficha" role="menu">
                <a role="menuitem" href={`#/observacion/${group.id}/${num}`}><Iconos tipo="ojo" size={16} />Editar observaciones</a>
                <a role="menuitem" href={`#/perfil/${group.id}/${num}`}><svg viewBox="0 0 24 24" width="16" height="16" aria-hidden="true"><path d="M12 2.5 20.2 7.25v9.5L12 21.5 3.8 16.75v-9.5Z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg>Ver orientaciones</a>
              </div>
            {/if}
          {/if}
        {:else if mover}
          <button type="button" class="libre" aria-label="Sitio libre" onclick={() => tocarHueco(p)}></button>
        {/if}
      </li>
    {/each}
  </ol>
</div>

{#snippet contenido(nombre: string, num: number, e: EstadoFicha | undefined)}
  <span class="num">{num}</span>
  <span class="av"><HexAlumno niveles={e?.obs ? e.niveles : null} voz={e?.voz ?? null} progreso={e?.progreso ?? 0} /></span>
  <span class="nombre">{nombreCorto(nombre)}</span>
  {#if e?.voz === 'habla' && e.hechas}<span class="hechas" title="Preguntas respondidas">{e.hechas}</span>{/if}
  <span class="estado">
    <span class="ic" class:si={e?.obs} title={e?.obs ? 'Tu observación: hecha' : 'Tu observación: pendiente'}><Iconos tipo="ojo" size={17} /></span>
    <span class="ic voz" class:si={e?.test} title={e?.test ? `Voz del alumno: recibida${e.papel ? ' (papel)' : ''}` : 'Voz del alumno: pendiente'}><Iconos tipo="voz" size={17} /></span>
  </span>
{/snippet}

<style>
  .aula { background: #FFF; border: 1px solid var(--linea); border-radius: 14px; padding: 14px 16px 18px; display: flex; flex-direction: column; gap: 12px; }
  .barra { display: flex; align-items: center; justify-content: flex-end; gap: 12px; flex-wrap: wrap; }
  .herr { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
  .organizar { font: inherit; font-size: 12.5px; padding: 4px 12px; border-radius: 999px; border: 1px solid #C9CEEB; background: #FFF; color: var(--gris); cursor: pointer; }
  .organizar:hover { border-color: var(--azul-jccm); color: var(--azul-jccm); }
  .organizar.activo { background: var(--azul-jccm); border-color: transparent; color: #FFF; }
  .cols { display: flex; gap: 6px; align-items: center; font-size: 14px; color: var(--gris); }
  .ayuda-mover { margin: -4px 0 0; font-size: 14px; }
  .asientos { list-style: none; margin: 0; padding: 8px 0 0 8px; display: grid; grid-template-columns: repeat(var(--cols), minmax(0, 1fr)); gap: 10px; }
  .hueco { position: relative; min-height: 150px; display: flex; }
  .moviendo .hueco.vacio { border: 2px dashed #D5D9EA; border-radius: 12px; }
  .ficha { position: relative; flex: 1; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 10px 6px 8px; border-radius: 12px;
    background: #F6F7FB; border: 2px solid transparent; color: var(--tinta); text-decoration: none; font: inherit; cursor: pointer; transition: transform .12s, box-shadow .12s; }
  a.ficha:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(28,42,80,.12); }
  button.ficha:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(28,42,80,.12); }
  .ficha.observada { background: #EAF0FF; }
  .ficha.convoz { background: #E3F5E8; }
  .ficha.respondiendo { background: #FFE6D3; border-color: #F5B48A; animation: late 1.6s ease-in-out infinite; }
  @keyframes late { 50% { box-shadow: 0 0 0 4px rgba(227,108,51,.18); } }
  .hechas { position: absolute; top: 6px; right: 8px; font-size: 12px; font-weight: 700; color: var(--naranja, #E36C33); font-variant-numeric: tabular-nums; }
  @media (prefers-reduced-motion: reduce) { .ficha.respondiendo { animation: none; } }
  .ficha.atender { border-color: #F2C46B; }
  .menu-ficha { position: absolute; z-index: 6; top: calc(100% - 6px); left: 50%; transform: translateX(-50%); min-width: 210px; background: #FFF; border: 1px solid var(--linea); border-radius: 12px; box-shadow: 0 12px 30px rgba(28,42,80,.18); padding: 6px; display: flex; flex-direction: column; }
  .menu-ficha a { display: flex; align-items: center; gap: 10px; padding: 10px 12px; border-radius: 8px; color: var(--tinta); text-decoration: none; font-size: 15px; font-weight: 500; }
  .menu-ficha a:hover { background: #F4F6FC; color: var(--azul-jccm); }
  .moviendo .ficha { cursor: grab; border-style: dashed; border-color: #C9CEEB; }
  .ficha.elegida { border-color: var(--azul-jccm); border-style: solid; box-shadow: 0 0 0 3px rgba(61,90,214,.2); }
  .libre { flex: 1; background: none; border: 0; cursor: pointer; border-radius: 12px; }
  .num { position: absolute; top: -8px; left: -8px; min-width: 30px; height: 30px; padding: 0 6px; border-radius: 15px; background: var(--marino); color: #FFF; font-size: 15px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 2px 6px rgba(28,42,80,.25); }
  .av { width: 74px; height: 80px; margin: 4px 0 2px; }
  .nombre { font-size: 13.5px; font-weight: 500; text-align: center; line-height: 1.2; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 2; line-clamp: 2; -webkit-box-orient: vertical; }
  .estado { display: flex; align-items: center; gap: 6px; margin-top: auto; min-height: 24px; align-self: flex-start; padding-left: 4px; }
  .ic { color: #C3C7D4; display: inline-flex; }
  .ic.si { color: var(--azul-jccm); }
  .ic.voz.si { color: var(--naranja); }
  @media (max-width: 760px) { .asientos { grid-template-columns: repeat(min(var(--cols), 3), minmax(0, 1fr)); } }
</style>
