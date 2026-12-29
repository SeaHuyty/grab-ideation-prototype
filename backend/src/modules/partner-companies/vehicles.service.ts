import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { toDate, toDateString } from '../../common/utils/date-column.js';
import { toNameKey } from '../../common/utils/normalize-name.js';
import { todayInPhnomPenh } from '../../common/utils/phnom-penh-date.js';
import {
  isRecordNotFound,
  isUniqueConflict,
} from '../../common/utils/prisma-errors.js';
import { vehicleTypeNames } from '../../common/utils/vehicle-type-names.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import { Prisma } from '../../generated/prisma/client.js';
import type { CreateVehicleDto } from './dto/create-vehicle.dto.js';
import type { UpdateVehicleDto } from './dto/update-vehicle.dto.js';
import { firstFreeCode, toVehicleCode } from './vehicle-code.js';

const MAX_CODE_ATTEMPTS = 3;

export const vehicleFields = {
  id: true,
  code: true,
  companyId: true,
  name: true,
  type: true,
  priceUsd: true,
  rangeKm: true,
  batteryKwh: true,
  homeChargeHours: true,
  fastChargeMinutes: true,
  discountUsd: true,
  discountEndsOn: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.VehicleSelect;

type VehicleRow = Prisma.VehicleGetPayload<{ select: typeof vehicleFields }>;

const toNumber = (value: Prisma.Decimal | null) =>
  value === null ? null : Number(value.toString());

/** A vehicle as the API returns it: plain numbers, and a date without a time. */
export const toVehicle = (row: VehicleRow) => ({
  ...row,
  priceUsd: Number(row.priceUsd.toString()),
  batteryKwh: toNumber(row.batteryKwh),
  discountUsd: toNumber(row.discountUsd),
  discountEndsOn: row.discountEndsOn && toDateString(row.discountEndsOn),
});

const driverVehicleFields = {
  code: true,
  name: true,
  company: { select: { name: true } },
  type: true,
  priceUsd: true,
  rangeKm: true,
  batteryKwh: true,
  homeChargeHours: true,
  fastChargeMinutes: true,
} satisfies Prisma.VehicleSelect;

type DriverVehicleRow = Prisma.VehicleGetPayload<{
  select: typeof driverVehicleFields;
}>;

/** A vehicle as the driver app reads it. The code is its ID there. */
const toDriverVehicle = (row: DriverVehicleRow) => ({
  code: row.code,
  name: row.name,
  companyName: row.company.name,
  type: vehicleTypeNames[row.type],
  priceUsd: Number(row.priceUsd.toString()),
  rangeKm: row.rangeKm,
  batteryKwh: toNumber(row.batteryKwh),
  homeChargeHours: row.homeChargeHours,
  fastChargeMinutes: row.fastChargeMinutes,
});

type Pricing = {
  priceUsd: number;
  discountUsd: number | null;
  discountEndsOn: string | null;
};

/** Checks the price and discount as they would be saved. */
function checkDiscount(next: Pricing, currentEndsOn: string | null = null) {
  const { priceUsd, discountUsd, discountEndsOn } = next;
  if ((discountUsd === null) !== (discountEndsOn === null)) {
    throw new BadRequestException(
      'discountUsd and discountEndsOn must be set or removed together',
    );
  }
  if (discountUsd === null || discountEndsOn === null) return;

  if (discountUsd >= priceUsd) {
    throw new BadRequestException('discountUsd must be lower than priceUsd');
  }
  // An old discount may have ended, and must not block other edits.
  if (discountEndsOn !== currentEndsOn && discountEndsOn < todayInPhnomPenh()) {
    throw new BadRequestException('discountEndsOn cannot be in the past');
  }
}

const duplicateName = () =>
  new ConflictException('This company already has a vehicle with this name');

@Injectable()
export class VehiclesService {
  constructor(private readonly prisma: PrismaService) {}

  /** Every vehicle a driver can choose, by name. */
  async findForDrivers() {
    const rows = await this.prisma.vehicle.findMany({
      select: driverVehicleFields,
      orderBy: [{ nameKey: 'asc' }, { code: 'asc' }],
    });
    return rows.map(toDriverVehicle);
  }

  async create(companyId: string, dto: CreateVehicleDto) {
    const company = await this.prisma.partnerCompany.findUnique({
      where: { id: companyId },
      select: { id: true },
    });
    if (!company) throw new NotFoundException('Partner company not found');

    const { discountEndsOn = null, ...fields } = dto;
    checkDiscount({
      priceUsd: dto.priceUsd,
      discountUsd: dto.discountUsd ?? null,
      discountEndsOn,
    });

    const nameKey = toNameKey(dto.name);
    // Another request can take the code between finding it and saving it.
    for (let attempt = 0; attempt < MAX_CODE_ATTEMPTS; attempt++) {
      const code = await this.findFreeCode(dto.name);
      try {
        const row = await this.prisma.vehicle.create({
          data: {
            ...fields,
            discountEndsOn: toDate(discountEndsOn),
            nameKey,
            code,
            companyId,
          },
          select: vehicleFields,
        });
        return toVehicle(row);
      } catch (error) {
        if (!isUniqueConflict(error)) throw error;
        const sameName = await this.prisma.vehicle.findUnique({
          where: { companyId_nameKey: { companyId, nameKey } },
          select: { id: true },
        });
        if (sameName) throw duplicateName();
      }
    }
    throw new ConflictException('Could not save the vehicle. Try again');
  }

  async update(id: string, dto: UpdateVehicleDto) {
    const row = await this.prisma.vehicle.findUnique({
      where: { id },
      select: vehicleFields,
    });
    if (!row) throw new NotFoundException('Vehicle not found');

    const current = toVehicle(row);
    const { discountEndsOn, ...fields } = dto;
    const { priceUsd, discountUsd } = fields;
    checkDiscount(
      {
        priceUsd: priceUsd ?? current.priceUsd,
        discountUsd:
          discountUsd === undefined ? current.discountUsd : discountUsd,
        discountEndsOn:
          discountEndsOn === undefined
            ? current.discountEndsOn
            : discountEndsOn,
      },
      current.discountEndsOn,
    );

    try {
      const updated = await this.prisma.vehicle.update({
        // Matching updatedAt means the values checked above are still current.
        where: { id, updatedAt: row.updatedAt },
        data: {
          ...fields,
          discountEndsOn: toDate(discountEndsOn),
          nameKey: dto.name === undefined ? undefined : toNameKey(dto.name),
        },
        select: vehicleFields,
      });
      return toVehicle(updated);
    } catch (error) {
      if (isUniqueConflict(error)) throw duplicateName();
      if (isRecordNotFound(error)) {
        throw new ConflictException(
          'Someone else just changed this vehicle. Reload it and try again',
        );
      }
      throw error;
    }
  }

  private async findFreeCode(name: string): Promise<string> {
    const code = toVehicleCode(name);
    const similar = await this.prisma.vehicle.findMany({
      where: { code: { startsWith: code } },
      select: { code: true },
    });
    return firstFreeCode(code, new Set(similar.map((row) => row.code)));
  }
}
