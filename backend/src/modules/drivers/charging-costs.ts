import { VehicleType } from '../../generated/prisma/client.js';

/**
 * Estimated US dollars of electricity per km for an EV of each type, at
 * Phnom Penh prices. Prototype figures: replace with real tariffs.
 */
export const CHARGING_COST_PER_KM: Record<VehicleType, number> = {
  [VehicleType.TUK_TUK]: 1.5 / 90,
  [VehicleType.MOTORBIKE]: 0.006,
  [VehicleType.CAR]: 0.03,
};
