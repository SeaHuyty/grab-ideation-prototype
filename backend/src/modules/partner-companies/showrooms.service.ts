import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { isRecordNotFound } from '../../common/utils/prisma-errors.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import { Prisma } from '../../generated/prisma/client.js';
import type { SaveShowroomDto } from './dto/save-showroom.dto.js';

export const showroomFields = {
  id: true,
  name: true,
  address: true,
} satisfies Prisma.ShowroomSelect;

/** A foreign key that stops a delete, such as an application's showroom. */
const isStillUsed = (error: unknown) =>
  error instanceof Prisma.PrismaClientKnownRequestError &&
  error.code === 'P2003';

@Injectable()
export class ShowroomsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(companyId: string, dto: SaveShowroomDto) {
    const company = await this.prisma.partnerCompany.findUnique({
      where: { id: companyId },
      select: { id: true },
    });
    if (!company) throw new NotFoundException('Partner company not found');
    return this.prisma.showroom.create({
      data: { companyId, name: dto.name, address: dto.address },
      select: showroomFields,
    });
  }

  async update(id: string, dto: SaveShowroomDto) {
    try {
      return await this.prisma.showroom.update({
        where: { id },
        data: { name: dto.name, address: dto.address },
        select: showroomFields,
      });
    } catch (error) {
      if (isRecordNotFound(error)) {
        throw new NotFoundException('Showroom not found');
      }
      throw error;
    }
  }

  /** Refused while an application is collected there. */
  async remove(id: string) {
    try {
      await this.prisma.showroom.delete({ where: { id } });
    } catch (error) {
      if (isRecordNotFound(error)) {
        throw new NotFoundException('Showroom not found');
      }
      if (isStillUsed(error)) {
        throw new ConflictException(
          'A loan application uses this showroom for its pickup',
        );
      }
      throw error;
    }
  }
}
