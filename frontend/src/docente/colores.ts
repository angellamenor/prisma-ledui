// Pinceladas de la campaña #Inclusiónerestú: un color por dimensión, el mismo en toda la aplicación
// (observación, perfil, hexágono y plan), para que cada dimensión se asocie a su color.
export const DIM_HEX = ['#C145A9', '#4683BD', '#E36C33', '#3FB3D3', '#6DB83A', '#8E6BBF'];
export const colorDim = (d: number) => DIM_HEX[(d - 1 + DIM_HEX.length) % DIM_HEX.length]!;
