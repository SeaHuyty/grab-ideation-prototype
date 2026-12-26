import {
  ConflictException,
  ForbiddenException,
  Injectable,
} from '@nestjs/common';
import { PrismaService } from '../../core/database/prisma.service.js';
import {
  type Driver,
  FuelType,
  VehicleType,
} from '../../generated/prisma/client.js';
import { CHARGING_COST_PER_KM } from './charging-costs.js';

// The names the Flutter app uses.
const vehicleTypeNames = {
  [VehicleType.TUK_TUK]: 'tukTuk',
  [VehicleType.MOTORBIKE]: 'motorbike',
  [VehicleType.CAR]: 'car',
} as const;

const fuelTypeNames = {
  [FuelType.PETROL]: 'petrol',
  [FuelType.DIESEL]: 'diesel',
  [FuelType.LPG]: 'lpg',
  [FuelType.ELECTRIC]: 'electric',
} as const;

/** Prisma decimals to dollars, rounded to cents. */
const dollars = (value: { toString(): string } | number) =>
  Math.round(Number(value.toString()) * 100) / 100;

@Injectable()
export class DriversService {
  constructor(private readonly prisma: PrismaService) {}

  findById(id: string): Promise<Driver | null> {
    return this.prisma.driver.findUnique({ where: { id } });
  }

  home(driver: Driver) {
    return {
      rating: Number(driver.rating.toString()),
      isOnline: driver.isOnline,
    };
  }

  grabInfo(driver: Driver) {
    return {
      name: driver.name,
      khmerName: driver.khmerName,
      vehicleModel: driver.vehicleModel,
      vehicleType: vehicleTypeNames[driver.vehicleType],
      fuelType: fuelTypeNames[driver.fuelType],
      kmPerDay: driver.kmPerDay,
      fuelSpendPerDay: dollars(driver.fuelSpendPerDay),
      earningsPerDay: dollars(driver.earningsPerDay),
    };
  }

  /** Records consent once; asking again keeps the first time. */
  async consentToSwitchSave(driver: Driver) {
    if (driver.switchSaveConsentAt) {
      return { consentedAt: driver.switchSaveConsentAt };
    }
    const updated = await this.prisma.driver.update({
      where: { id: driver.id },
      data: { switchSaveConsentAt: new Date() },
      select: { switchSaveConsentAt: true },
    });
    return { consentedAt: updated.switchSaveConsentAt };
  }

  savingsEstimate(driver: Driver) {
    if (!driver.switchSaveConsentAt) {
      throw new ForbiddenException(
        'Allow Switch & Save to use your Grab info first',
      );
    }
    if (driver.fuelType === FuelType.ELECTRIC) {
      throw new ConflictException('You already drive an EV');
    }
    return {
      vehicleType: vehicleTypeNames[driver.vehicleType],
      fuelType: fuelTypeNames[driver.fuelType],
      kmPerDay: driver.kmPerDay,
      earnedPerDay: dollars(driver.earningsPerDay),
      fuelPerDay: dollars(driver.fuelSpendPerDay),
      chargingPerDay: dollars(
        driver.kmPerDay * CHARGING_COST_PER_KM[driver.vehicleType],
      ),
    };
  }

  async setOnline(driver: Driver, isOnline: boolean) {
    const updated = await this.prisma.driver.update({
      where: { id: driver.id },
      data: { isOnline },
      select: { isOnline: true },
    });
    return { isOnline: updated.isOnline };
  }
}
