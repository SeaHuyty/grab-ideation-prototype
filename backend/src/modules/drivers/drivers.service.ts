import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { vehicleTypeNames } from '../../common/utils/vehicle-type-names.js';
import type { Environment } from '../../core/config/configuration.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import {
  type Driver,
  FuelType,
  OfferType,
  PaymentPeriod,
} from '../../generated/prisma/client.js';
import { CHARGING_COST_PER_KM } from './charging-costs.js';
import { type OfferKind, suggestPaymentOption } from './payment-options.js';

// The names the Flutter app uses.
const offerKinds: Record<OfferType, OfferKind> = {
  [OfferType.DAILY_AUTO_LOAN]: 'dailyAutoLoan',
  [OfferType.AUTO_LOAN]: 'autoLoan',
  [OfferType.RENT]: 'rent',
};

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
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService<Environment, true>,
  ) {}

  findById(id: string): Promise<Driver | null> {
    return this.prisma.driver.findUnique({ where: { id } });
  }

  home(driver: Driver) {
    return {
      rating: Number(driver.rating.toString()),
      isOnline: driver.isOnline,
      vehicleType: vehicleTypeNames[driver.vehicleType],
      fuelType: fuelTypeNames[driver.fuelType],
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

  // The driver's Grab data is used without a separate consent: Grab's own
  // terms cover sharing it with Switch & Save.
  savingsEstimate(driver: Driver) {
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

  /**
   * Saves what the driver says they spend on fuel a day, and returns the
   * savings estimate worked out with it.
   */
  async setFuelSpend(driver: Driver, fuelSpendPerDay: number) {
    if (driver.fuelType === FuelType.ELECTRIC) {
      throw new ConflictException('You already drive an EV');
    }
    const updated = await this.prisma.driver.update({
      where: { id: driver.id },
      data: { fuelSpendPerDay },
    });
    return this.savingsEstimate(updated);
  }

  /**
   * The ways to pay for a vehicle, worked out for this driver, with the one
   * that suits them best. [vehicleCode] is the ID the driver app uses.
   */
  async paymentOptions(driver: Driver, vehicleCode: string) {
    const vehicle = await this.prisma.vehicle.findUnique({
      where: { code: vehicleCode },
      include: { offers: true },
    });
    if (!vehicle) throw new NotFoundException('Vehicle not found');

    return suggestPaymentOption(
      vehicle.offers.map((offer) => ({
        id: offer.id,
        type: offerKinds[offer.type],
        lender: offer.lenderName,
        deposit: offer.depositUsd === null ? null : dollars(offer.depositUsd),
        payment: dollars(offer.paymentUsd),
        paymentPeriod:
          offer.paymentPeriod === PaymentPeriod.DAY ? 'day' : 'month',
        termMonths: offer.termMonths,
      })),
      dollars(driver.earningsPerDay),
      this.config.get('AFFORDABLE_SHARE_PERCENT', { infer: true }),
    );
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
