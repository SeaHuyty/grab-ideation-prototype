import { firstFreeCode, toVehicleCode } from './vehicle-code.js';

describe('vehicle codes', () => {
  it.each([
    ['BYD M6', 'byd_m6'],
    ['TVS iQube 3.5 kWh', 'tvs_iqube_3_5_kwh'],
    [' (Citroën) ë-C3! ', 'citroen_e_c3'],
    ['រ៉ឺម៉ក', 'vehicle'],
  ])('makes a code from %s', (name, code) => {
    expect(toVehicleCode(name)).toBe(code);
  });

  it('adds the first free number to a taken code', () => {
    expect(firstFreeCode('byd_m6', new Set(['byd_m6_pro']))).toBe('byd_m6');
    expect(firstFreeCode('byd_m6', new Set(['byd_m6']))).toBe('byd_m6_2');
    expect(firstFreeCode('byd_m6', new Set(['byd_m6', 'byd_m6_2']))).toBe(
      'byd_m6_3',
    );
  });
});
