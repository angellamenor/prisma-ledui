<script lang="ts" module>
  export interface EstadoFicha {
    obs: boolean; test: boolean; papel: boolean; niveles: Record<number, number> | null;
    /** Mientras hay una sesión de voz abierta y el alumno aún no ha enviado: esperando o respondiendo */
    voz?: 'espera' | 'habla' | null; progreso?: number; hechas?: string;
    /** Barreras persistentes en los dos momentos del curso: valorar con orientación */
    orientar?: boolean;
    /** Hay algo que revisar en su perfil (por ejemplo, informa de necesidades no observadas) */
    revisar?: boolean;
  }
</script>

<script lang="ts">
  // El aula de un vistazo: una ficha por alumno, en orden de lista.
  // Cada alumno es un hexágono: dormido hasta tu observación; después, despierto y con los colores
  // de sus dimensiones (las que conviene atender resaltan). Fondo azul claro con tu observación,
  // verde si además ha dado su voz. Al pulsar: sin observación, se abre la observación; con ella, sus orientaciones.
  import type { Group } from '../lib/db';
  import { nombreCorto } from '../lib/nombres';
  import HexAlumno from './HexAlumno.svelte';
  import Iconos from './Iconos.svelte';

  let { group, estado }: { group: Group; estado: Record<number, EstadoFicha> } = $props();
  const atender = (e?: EstadoFicha) => !!e?.niveles && Math.max(...Object.values(e.niveles)) >= 3;
  const alumnos = $derived([...group.students].sort((a, b) => a.num - b.num));
</script>

<div class="aula">
  <ol class="asientos">
    {#each alumnos as s (s.num)}
      {@const e = estado[s.num]}
      <li class="hueco">
        {#if !e?.obs}
          <a class="ficha" href={`#/observacion/${group.id}/${s.num}`} aria-label={`${nombreCorto(s.nombre)}: hacer tu observación`}>
            {@render contenido(s.nombre, s.num, e)}
          </a>
        {:else}
          <a class="ficha" class:observada={!e.test} class:convoz={e.test} class:respondiendo={e.voz === 'habla'} class:atender={atender(e)}
            href={`#/perfil/${group.id}/${s.num}`} aria-label={`${nombreCorto(s.nombre)}: ver orientaciones${e.revisar ? ' (hay algo que revisar)' : ''}`}>
            {@render contenido(s.nombre, s.num, e)}
          </a>
        {/if}
      </li>
    {/each}
  </ol>
</div>

{#snippet contenido(nombre: string, num: number, e: EstadoFicha | undefined)}
  <span class="num">{num}</span>
  {#if e?.revisar}<span class="alerta-ficha" title="Hay algo que revisar en su perfil">!</span>{/if}
  <span class="av"><HexAlumno niveles={e?.obs ? e.niveles : null} voz={e?.voz ?? null} progreso={e?.progreso ?? 0} /></span>
  <span class="nombre">{nombreCorto(nombre)}</span>
  {#if e?.orientar}<span class="orientar" title="Barreras persistentes en varias áreas en los dos momentos del curso">Valorar con orientación</span>{/if}
  {#if e?.voz === 'habla' && e.hechas}<span class="hechas" title="Preguntas respondidas">{e.hechas}</span>{/if}
  <span class="estado">
    <span class="ic" class:si={e?.obs} title={e?.obs ? 'Tu observación: hecha' : 'Tu observación: pendiente'}><Iconos tipo="ojo" size={17} /></span>
    <span class="ic voz" class:si={e?.test} title={e?.test ? `Voz del alumnado: recibida${e.papel ? ' (papel)' : ''}` : 'Voz del alumnado: pendiente'}><Iconos tipo="voz" size={17} /></span>
  </span>
{/snippet}

<style>
  .aula { background: #FFF; border: 1px solid var(--linea); border-radius: 14px; padding: 14px 16px 18px; display: flex; flex-direction: column; gap: 12px; }
  .asientos { list-style: none; margin: 0; padding: 8px 0 0 8px; display: grid; grid-template-columns: repeat(auto-fill, minmax(128px, 1fr)); gap: 12px; }
  .hueco { position: relative; min-height: 150px; display: flex; }
  .ficha { position: relative; flex: 1; display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 10px 6px 8px; border-radius: 12px;
    background: #F6F7FB; border: 2px solid transparent; color: var(--tinta); text-decoration: none; font: inherit; cursor: pointer; transition: transform .12s, box-shadow .12s; }
  a.ficha:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(28,42,80,.12); }
  .ficha.observada { background: #EAF0FF; }
  .ficha.convoz { background: #E3F5E8; }
  .ficha.respondiendo { background: #FFE6D3; border-color: #F5B48A; animation: late 1.6s ease-in-out infinite; }
  @keyframes late { 50% { box-shadow: 0 0 0 4px rgba(227,108,51,.18); } }
  .hechas { position: absolute; top: 6px; right: 8px; font-size: 12px; font-weight: 700; color: var(--naranja, #E36C33); font-variant-numeric: tabular-nums; }
  @media (prefers-reduced-motion: reduce) { .ficha.respondiendo { animation: none; } }
  .ficha.atender { border-color: #F2C46B; }
  .num { position: absolute; top: -8px; left: -8px; min-width: 30px; height: 30px; padding: 0 6px; border-radius: 15px; background: var(--marino); color: #FFF; font-size: 15px; font-weight: 700; display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 2px 6px rgba(28,42,80,.25); }
  .av { width: 74px; height: 80px; margin: 4px 0 2px; }
  .nombre { font-size: 13.5px; font-weight: 500; text-align: center; line-height: 1.2; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 2; line-clamp: 2; -webkit-box-orient: vertical; }
  .estado { display: flex; align-items: center; gap: 6px; margin-top: auto; min-height: 24px; align-self: flex-start; padding-left: 4px; }
  .ic { color: #C3C7D4; display: inline-flex; }
  .ic.si { color: var(--azul-jccm); }
  .ic.voz.si { color: var(--naranja); }
  .orientar { font-size: 10.5px; font-weight: 700; color: #8A5A00; background: #FFF1D6; border-radius: 999px; padding: 1px 7px; text-align: center; }
  .alerta-ficha { position: absolute; top: -9px; right: -9px; width: 26px; height: 26px; border-radius: 50%; background: #E8A317; color: #FFF; font-weight: 800; font-size: 16px;
    display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 0 0 3px #FFF, 0 4px 10px rgba(232,163,23,.45); animation: llama-alerta 2s ease-in-out infinite; }
  @keyframes llama-alerta { 50% { transform: scale(1.12); } }
  @media (prefers-reduced-motion: reduce) { .alerta-ficha { animation: none; } }
</style>
