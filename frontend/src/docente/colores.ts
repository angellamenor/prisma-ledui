// Pinceladas de la campaña #Inclusiónerestú: un color por dimensión, solo como acento visual.
const DIM = ['var(--magenta)', 'var(--azul-jccm)', 'var(--naranja)', 'var(--cian)', 'var(--lima)', '#8E6BBF'];
export const colorDim = (d: number) => DIM[(d - 1 + DIM.length) % DIM.length]!;
