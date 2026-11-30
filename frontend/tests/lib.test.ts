import { describe, expect, it } from 'vitest';
import { parseClassList, titleCase } from '../src/lib/parse';
import { decrypt, encryptFor, roomCode, teacherKeyPair } from '../src/lib/crypto';

describe('Lector de listas de clase', () => {
  it('lee filas completas del listado oficial y descarta el resto de columnas', () => {
    const t = 'Nº\tApellidos y Nombre\tExpediente\tDNI\tFecha Nac.\tTutor 1\tDNI Tutor 1\n' +
      '1.0\tFERNÁNDEZ GIL, LUCÍA\t2025/00001\t00000001A\t01/01/10\tGIL PÉREZ, ANA\t00000002B\n' +
      '2.0\tMARTÍN DÍAZ, HUGO\t2025/00002\t00000003C\t02/02/10\tDÍAZ RUIZ, LUIS\t00000004D';
    const r = parseClassList(t);
    expect(r.names.map(n => n.nombre)).toEqual(['Fernández Gil, Lucía', 'Martín Díaz, Hugo']);
    expect(r.discardedColumns).toBe(6);
    expect(JSON.stringify(r)).not.toContain('00000001A'); // ningún DNI se conserva
    expect(JSON.stringify(r)).not.toContain('Gil Pérez');  // ni los tutores legales
  });

  it('sin cabecera, elige la primera columna con formato «Apellidos, Nombre»', () => {
    const r = parseClassList('3\tLÓPEZ SANZ, ADRIÁN\t2025/00003\tSANZ MORA, EVA');
    expect(r.names).toEqual([{ nombre: 'López Sanz, Adrián', aviso: '' }]);
  });

  it('acepta listas a mano, columnas separadas, repetidos y líneas sin coma', () => {
    const r = parseClassList('Moreno Ortega\tSara\nruiz prieto, daniel\nRuiz Prieto, Daniel\nCarmen Navarro Vela\n\n');
    expect(r.names).toEqual([
      { nombre: 'Moreno Ortega, Sara', aviso: '' },
      { nombre: 'Ruiz Prieto, Daniel', aviso: '' },
      { nombre: 'Ruiz Prieto, Daniel', aviso: 'repetido' },
      { nombre: 'Carmen Navarro Vela', aviso: 'sin_coma' },
    ]);
  });

  it('respeta las partículas en minúscula', () => {
    expect(titleCase('GARCÍA DE LA TORRE')).toBe('García de la Torre');
    expect(titleCase('PÉREZ-REVERTE')).toBe('Pérez-Reverte');
  });
});

describe('Cifrado de extremo a extremo', () => {
  it('solo el tutor puede leer las respuestas', async () => {
    const t = await teacherKeyPair();
    const payload = await encryptFor(t.publicJwk, { num: 7, answers: { 'P-LIN-1': 2 } });
    expect(payload).not.toContain('P-LIN-1');
    expect(await decrypt(t.privateKey, payload)).toEqual({ num: 7, answers: { 'P-LIN-1': 2 } });
    const otro = await teacherKeyPair();
    await expect(decrypt(otro.privateKey, payload)).rejects.toThrow();
  });

  it('genera códigos de sala de 8 caracteres sin letras confusas', () => {
    const c = roomCode();
    expect(c).toMatch(/^[A-HJ-KMNP-Z2-9]{8}$/);
  });
});
