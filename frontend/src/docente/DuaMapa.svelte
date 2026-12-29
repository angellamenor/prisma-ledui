<script lang="ts">
  // Del DUA a las orientaciones: 3 principios del DUA → 10 reglas de LEdui → 6 dimensiones de Prisma → orientaciones.
  import { colorDim } from './colores';

  const REGLAS: [number, string][] = [
    [1, 'Claridad lingüística'], [3, 'Coherencia expositiva'], [2, 'Estructura guiada'], [5, 'Aprendizaje autónomo'],
    [6, 'Intención pedagógica'], [4, 'Tono y regulación emocional'], [10, 'Recursos multimodales'],
    [7, 'Aprendizaje colaborativo'], [8, 'Pensamiento crítico'], [9, 'Conexión con el entorno'],
  ];
  const PRINCIPIOS = [
    { t: 'Representación', s: 'El qué del aprendizaje', y0: 20, y1: 160, reglas: [1, 3, 10] },
    { t: 'Acción y expresión', s: 'El cómo', y0: 175, y1: 315, reglas: [2, 5, 6] },
    { t: 'Implicación', s: 'El porqué', y0: 330, y1: 470, reglas: [4, 7, 8, 9] },
  ];
  const DIMS = [
    { n: 1, t: 'Lingüística', filas: [0, 1] }, { n: 2, t: 'Estructura y autonomía', filas: [2, 3, 4] },
    { n: 3, t: 'Regulación', filas: [5] }, { n: 4, t: 'Multimodal', filas: [6] },
    { n: 5, t: 'Social', filas: [7] }, { n: 6, t: 'Implicación', filas: [8, 9] },
  ];
  const fy = (i: number) => 34 + i * 46;             // centro de la fila de cada regla
  const fila = (r: number) => REGLAS.findIndex(([n]) => n === r);
  const curva = (x1: number, y1: number, x2: number, y2: number) => {
    const m = (x1 + x2) / 2;
    return `M${x1} ${y1} C${m} ${y1} ${m} ${y2} ${x2} ${y2}`;
  };
  // Orientaciones: de cada dimensión salen orientaciones de aula y con IA, individuales y para toda la clase
  const ORIENT = [
    { g: 'Dónde', items: ['En el aula', 'Con IA'] },
    { g: 'Para quién', items: ['Individuales', 'Para toda la clase'] },
  ];
  const OX = 1300, OY0 = 12, OY1 = 478, OMID = (OY0 + OY1) / 2;
  const LINEAS_IZQ = PRINCIPIOS.flatMap(p => p.reglas.map((r, k) => {
    const y1 = p.y0 + 34 + (k + 1) * ((p.y1 - p.y0 - 34) / (p.reglas.length + 1));
    return curva(262, y1, 452, fy(fila(r)));
  }));
</script>

<div class="mapa">
  <svg viewBox="0 0 1560 490" role="img" aria-labelledby="dua-titulo dua-desc">
    <title id="dua-titulo">Del DUA a las orientaciones</title>
    <desc id="dua-desc">Representación se concreta en las reglas 1, 3 y 10; Acción y expresión en las reglas 2, 5 y 6; Implicación en las reglas 4, 7, 8 y 9.
      Las reglas 1 y 3 forman la dimensión Lingüística; 2, 5 y 6, Estructura y autonomía; 4, Regulación; 10, Multimodal; 7, Social; 8 y 9, Implicación.
      Cada dimensión se transforma en orientaciones: en el aula y con IA, individuales y para toda la clase.</desc>
    <g class="cab">
      <text x="0" y="-2">PUNTO DE PARTIDA · DUA</text>
      <text x="452" y="-2">LEDUI · EL DUA EN 10 REGLAS</text>
      <text x="1180" y="-2" text-anchor="end">PRISMA LEDUI · 6 DIMENSIONES</text>
      <text x="1560" y="-2" text-anchor="end">ORIENTACIONES</text>
    </g>
    {#each LINEAS_IZQ as d (d)}<path class="enlace" d={d} />{/each}
    {#each DIMS as dm (dm.n)}
      {#each dm.filas as f (f)}<path class="enlace" style:stroke={colorDim(dm.n)} d={curva(750, fy(f), 880, (fy(dm.filas[0]!) + fy(dm.filas.at(-1)!)) / 2)} />{/each}
    {/each}
    {#each PRINCIPIOS as p (p.t)}
      <g>
        <rect x="4" y={p.y0} width="258" height={p.y1 - p.y0} rx="8" class="principio" />
        <text x="26" y={p.y0 + 56} class="pt">{p.t}</text>
        <text x="26" y={p.y0 + 82} class="ps">{p.s}</text>
      </g>
    {/each}
    {#each REGLAS as [n, t], i (n)}
      <rect x="452" y={fy(i) - 15} width="4" height="30" rx="2" class="marca" />
      <text x="470" y={fy(i) + 6} class="regla">{n} · {t}</text>
    {/each}
    {#each DIMS as dm (dm.n)}
      {@const y0 = fy(dm.filas[0]!) - 20}
      {@const y1 = fy(dm.filas.at(-1)!) + 20}
      <rect x="880" y={y0} width="300" height={y1 - y0} rx="6" fill={colorDim(dm.n)} />
      <text x="898" y={(y0 + y1) / 2 + 6} class="dim">{dm.n} · {dm.t}</text>
    {/each}
    {#each DIMS as dm (dm.n)}
      <path class="enlace" style:stroke={colorDim(dm.n)} d={curva(1180, (fy(dm.filas[0]!) + fy(dm.filas.at(-1)!)) / 2, OX, OMID)} />
    {/each}
    <rect x={OX} y={OY0} width={1560 - OX} height={OY1 - OY0} rx="8" class="orient" />
    <text x={OX + 24} y={OY0 + 46} class="ot">Orientaciones</text>
    <text x={OX + 24} y={OY0 + 70} class="os">para cada nivel de apoyo</text>
    {#each ORIENT as o, gi (o.g)}
      {@const gy = OY0 + 110 + gi * 170}
      <text x={OX + 24} y={gy} class="og">{o.g.toUpperCase()}</text>
      {#each o.items as it, k (it)}
        <rect x={OX + 24} y={gy + 14 + k * 62} width={1560 - OX - 48} height="48" rx="24" class="chip" />
        <text x={OX + 46} y={gy + 45 + k * 62} class="ct">{it}</text>
      {/each}
    {/each}
  </svg>
  <!-- En pantallas estrechas, la misma relación en forma de lista -->
  <ol class="lista">
    {#each PRINCIPIOS as p (p.t)}
      <li>
        <span class="lp">{p.t} <small>{p.s}</small></span>
        <ul>
          {#each p.reglas as r (r)}
            {@const dm = DIMS.find(d => d.filas.includes(fila(r)))!}
            <li><span>{r} · {REGLAS[fila(r)]![1]}</span><span class="ld" style:background={colorDim(dm.n)}>{dm.t}</span></li>
          {/each}
        </ul>
      </li>
    {/each}
    <li class="lo">→ <b>Orientaciones</b> para cada nivel: en el aula y con IA, individuales y para toda la clase.</li>
  </ol>
</div>

<style>
  .mapa { overflow-x: auto; }
  svg { display: block; width: 100%; min-width: 900px; height: auto; overflow: visible; padding-top: 22px; font-family: inherit; }
  .cab text { font-size: 15px; font-weight: 500; letter-spacing: .08em; fill: #3D5AD6; }
  .enlace { fill: none; stroke: #B9C4F1; stroke-width: 4.5; stroke-linecap: round; opacity: .9; }
  .principio { fill: #2B3156; stroke: #B9C4F1; stroke-width: 4; }
  .pt { font-size: 23px; font-weight: 500; fill: #FFF; }
  .ps { font-size: 16px; fill: #B9C4F1; }
  .marca { fill: #8A9BE6; }
  .regla { font-size: 17px; fill: #2C3140; }
  .dim { font-size: 17px; font-weight: 500; fill: #FFF; }
  .orient { fill: #2B3156; }
  .ot { font-size: 23px; font-weight: 500; fill: #FFF; }
  .os { font-size: 16px; fill: #B9C4F1; }
  .og { font-size: 13px; font-weight: 500; letter-spacing: .12em; fill: #9FB0F0; }
  .chip { fill: #FFF; }
  .ct { font-size: 18px; font-weight: 500; fill: #2B3156; }
  .lista { display: none; list-style: none; margin: 0; padding: 0; }
  @media (max-width: 700px) {
    svg { display: none; }
    .lista { display: flex; flex-direction: column; gap: 14px; }
    .lp { display: block; background: #2B3156; color: #FFF; font-weight: 500; padding: 10px 14px; border-radius: 6px 6px 0 0; }
    .lp small { color: #B9C4F1; font-weight: 400; margin-left: 6px; }
    .lista ul { list-style: none; margin: 0; padding: 6px 12px 10px; border: 2px solid #B9C4F1; border-top: 0; border-radius: 0 0 6px 6px; }
    .lista ul li { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 6px 0; font-size: 14.5px; border-bottom: 1px solid #E3E7F5; }
    .lista ul li:last-child { border-bottom: 0; }
    .lo { background: #2B3156; color: #FFF; padding: 10px 14px; border-radius: 6px; font-size: 14.5px; }
    .ld { color: #FFF; font-size: 12px; font-weight: 500; padding: 2px 9px; border-radius: 999px; white-space: nowrap; }
  }
</style>
