import { VehicleType } from '../../generated/prisma/client.js';

/** The names the Flutter app uses. */
export const vehicleTypeNames = {
  [VehicleType.TUK_TUK]: 'tukTuk',
  [VehicleType.MOTORBIKE]: 'motorbike',
  [VehicleType.CAR]: 'car',
} as const;
