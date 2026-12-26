/** "BYD M6" to "byd_m6". Names without Latin letters or digits get "vehicle". */
export function toVehicleCode(name: string): string {
  const code = name
    .normalize('NFKD')
    .replace(/\p{M}/gu, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/^_|_$/g, '');
  return code || 'vehicle';
}

/** The code itself when it is free, or else with the first free number. */
export function firstFreeCode(code: string, taken: Set<string>): string {
  if (!taken.has(code)) return code;
  let number = 2;
  while (taken.has(`${code}_${number}`)) number++;
  return `${code}_${number}`;
}
