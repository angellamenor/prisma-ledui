<script lang="ts" module>
  export interface EstadoFicha { obs: boolean; test: boolean; papel: boolean; niveles: Record<number, number> | null }
</script>

<script lang="ts">
  // El aula de un vistazo: una ficha por alumno, colocada como se sienta en clase.
  // Cada ficha muestra si está tu observación (ojo), si el alumno ha dado su opinión (bocadillo)
  // y, con tu observación, su prisma: las dimensiones resaltadas son las que conviene atender.
  // Con "Organizar clase" se arrastran (o se toca una ficha y luego el sitio) y se guarda la colocación.
  import type { Group } from '../lib/db';
  import AvatarAlumno from './AvatarAlumno.svelte';
  import PrismaMini from './PrismaMini.svelte';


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
    return (Math.ceil((max + 1) / columnas) + 1) * columnas; // siempre una fila libre para recolocar
  });
  const nombreCorto = (n: string) => { const [ap, no] = n.split(',').map(x => x.trim()); return no ? `${no} ${ap!.split(' ')[0]}` : n; };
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
  function destino(num: number) {
    const e = estado[num];
    return e?.obs ? `#/perfil/${group.id}/${num}` : `#/observacion/${group.id}/${num}`;
  }
</script>

<div class="aula" class:moviendo={mover}>
  <div class="barra">
    <span class="pizarra">Pizarra</span>
    <div class="herr">
      {#if mover}
        <label class="cols">Columnas
          <select value={columnas} onchange={e => cambiarColumnas(Number((e.target as HTMLSelectElement).value))}>
            {#each [4, 5, 6, 7, 8] as c (c)}<option value={c}>{c}</option>{/each}
          </select>
        </label>
        <button type="button" class="btn peq secundario" onclick={ordenLista}>Orden de lista</button>
      {/if}
      <button type="button" class="btn peq" class:primario={mover} class:secundario={!mover} aria-pressed={mover}
        onclick={() => { mover = !mover; elegido = null; }}>{mover ? '✓ Hecho' : 'Organizar clase'}</button>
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
          {:else}
            <a class="ficha" class:atender={atender(e)} href={destino(num)}
              aria-label={`${s.nombre}: ${e?.obs ? 'ver perfil' : 'hacer tu observación'}`}>
              {@render contenido(s.nombre, num, e)}
            </a>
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
  <span class="av"><AvatarAlumno {num} estado="curso" retrato /></span>
  <span class="nombre">{nombreCorto(nombre)}</span>
  <span class="estado">
    <span class="ic" class:si={e?.obs} title={e?.obs ? 'Tu observación: hecha' : 'Tu observación: pendiente'}>
      <svg viewBox="0 0 24 24" width="17" height="17" aria-hidden="true"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" fill="currentColor"/></svg>
    </span>
    <span class="ic voz" class:si={e?.test} title={e?.test ? `Voz del alumno: recibida${e.papel ? ' (papel)' : ''}` : 'Voz del alumno: sin test'}>
      <svg viewBox="0 0 24 24" width="17" height="17" aria-hidden="true"><path d="M4 5h16v11H9l-5 4z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>{#if e?.test}<path d="M8 10.5h8" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>{/if}</svg>
    </span>
  </span>
  {#if e?.obs && e.niveles}<span class="prisma" title="Su prisma: pulsa para ver el perfil"><PrismaMini niveles={e.niveles} size={40} /></span>{/if}
{/snippet}

<style>
  .aula { background: #FFF; border: 1px solid var(--linea); border-radius: 14px; padding: 14px 16px 18px; display: flex; flex-direction: column; gap: 12px; }
  .barra { display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
  .pizarra { flex: 1; min-width: 160px; max-width: 420px; margin: 0 auto 0 0; text-align: center; background: #2F4A3A; color: #E8F2EA; font-size: 13px; letter-spacing: .12em; text-transform: uppercase; padding: 6px 0; border-radius: 4px; }
  .herr { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
  .cols { display: flex; gap: 6px; align-items: center; font-size: 14px; color: var(--gris); }
  .ayuda-mover { margin: -4px 0 0; font-size: 14px; }
  .asientos { list-style: none; margin: 0; padding: 8px 0 0 8px; display: grid; grid-template-columns: repeat(var(--cols), minmax(0, 1fr)); gap: 10px; }
  .hueco { min-height: 132px; display: flex; }
  .moviendo .hueco.vacio { border: 2px dashed #D5D9EA; border-radius: 12px; }
  .ficha { position: relative; flex: 1; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 10px 6px 8px; border-radius: 12px;
    background: #F6F7FB; border: 2px solid transparent; color: var(--tinta); text-decoration: none; font: inherit; cursor: pointer; transition: transform .12s, box-shadow .12s; }
  a.ficha:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(28,42,80,.12); }
  .ficha.atender { background: #FFF6E5; border-color: #F2C46B; }
  .moviendo .ficha { cursor: grab; border-style: dashed; border-color: #C9CEEB; }
  .ficha.elegida { border-color: var(--azul-jccm); border-style: solid; box-shadow: 0 0 0 3px rgba(61,90,214,.2); }
  .libre { flex: 1; background: none; border: 0; cursor: pointer; border-radius: 12px; }
  .num { position: absolute; top: -8px; left: -8px; min-width: 30px; height: 30px; padding: 0 6px; border-radius: 15px; background: var(--marino); color: #FFF; font-size: 15px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 2px 6px rgba(28,42,80,.25); }
  .prisma { position: absolute; right: 4px; top: 4px; display: inline-flex; }
  .av { width: 46px; height: 48px; margin-top: 8px; }
  .nombre { font-size: 13.5px; font-weight: 500; text-align: center; line-height: 1.2; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 2; line-clamp: 2; -webkit-box-orient: vertical; }
  .estado { display: flex; align-items: center; gap: 6px; margin-top: auto; min-height: 24px; align-self: flex-start; padding-left: 4px; }
  .ic { color: #C3C7D4; display: inline-flex; }
  .ic.si { color: var(--azul-jccm); }
  .ic.voz.si { color: var(--naranja); }
  @media (max-width: 760px) { .asientos { grid-template-columns: repeat(min(var(--cols), 3), minmax(0, 1fr)); } }
</style>
