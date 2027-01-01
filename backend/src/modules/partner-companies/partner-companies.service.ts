import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { toNameKey } from '../../common/utils/normalize-name.js';
import {
  isRecordNotFound,
  isUniqueConflict,
} from '../../common/utils/prisma-errors.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import { Prisma } from '../../generated/prisma/client.js';
import type { SavePartnerCompanyDto } from './dto/save-partner-company.dto.js';
import { showroomFields } from './showrooms.service.js';
import { toVehicle, vehicleFields } from './vehicles.service.js';

const companyFields = {
  id: true,
  name: true,
  createdAt: true,
  updatedAt: true,
  vehicles: { select: vehicleFields, orderBy: { nameKey: 'asc' } },
  showrooms: { select: showroomFields, orderBy: { name: 'asc' } },
} satisfies Prisma.PartnerCompanySelect;

type CompanyRow = Prisma.PartnerCompanyGetPayload<{
  select: typeof companyFields;
}>;

const toCompany = (row: CompanyRow) => ({
  ...row,
  vehicles: row.vehicles.map(toVehicle),
});

@Injectable()
export class PartnerCompaniesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const rows = await this.prisma.partnerCompany.findMany({
      select: companyFields,
      orderBy: { nameKey: 'asc' },
    });
    return rows.map(toCompany);
  }

  create({ name }: SavePartnerCompanyDto) {
    return this.save(() =>
      this.prisma.partnerCompany.create({
        data: { name, nameKey: toNameKey(name) },
        select: companyFields,
      }),
    );
  }

  rename(id: string, { name }: SavePartnerCompanyDto) {
    return this.save(() =>
      this.prisma.partnerCompany.update({
        where: { id },
        data: { name, nameKey: toNameKey(name) },
        select: companyFields,
      }),
    );
  }

  private async save(write: () => Promise<CompanyRow>) {
    try {
      return toCompany(await write());
    } catch (error) {
      if (isUniqueConflict(error)) {
        throw new ConflictException(
          'A partner company with this name already exists',
        );
      }
      if (isRecordNotFound(error)) {
        throw new NotFoundException('Partner company not found');
      }
      throw error;
    }
  }
}
