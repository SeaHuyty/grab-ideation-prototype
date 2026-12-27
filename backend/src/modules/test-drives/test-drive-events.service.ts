import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { toDate, toDateString } from '../../common/utils/date-column.js';
import { todayInPhnomPenh } from '../../common/utils/phnom-penh-date.js';
import { isRecordNotFound } from '../../common/utils/prisma-errors.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import type { TestDriveEvent } from '../../generated/prisma/client.js';
import type { CreateTestDriveEventDto } from './dto/create-test-drive-event.dto.js';
import type { UpdateTestDriveEventDto } from './dto/update-test-drive-event.dto.js';

/** An event as drivers see it. */
const toDriverEvent = (row: TestDriveEvent) => ({
  id: row.id,
  title: { en: row.titleEn, km: row.titleKm },
  posterUrl: row.posterUrl,
  place: { en: row.placeEn, km: row.placeKm },
  mapsQuery: row.mapsQuery,
  startsOn: row.startsOn && toDateString(row.startsOn),
  endsOn: toDateString(row.endsOn),
  opensAt: row.opensAt,
  closesAt: row.closesAt,
  models: { en: row.modelsEn, km: row.modelsKm },
  bookingNeeded: row.bookingNeeded,
  bring: { en: row.bringEn, km: row.bringKm },
});

/** An event as staff see it. Drivers only see the OPEN ones. */
function toStaffEvent(row: TestDriveEvent) {
  const event = toDriverEvent(row);
  const ended = event.endsOn < todayInPhnomPenh();
  return {
    ...event,
    status: row.closedAt ? 'CLOSED' : ended ? 'ENDED' : 'OPEN',
    closedAt: row.closedAt,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  };
}

type Schedule = Pick<
  ReturnType<typeof toDriverEvent>,
  'startsOn' | 'endsOn' | 'opensAt' | 'closesAt'
>;

/** Checks the dates and times as they would be saved. */
function checkSchedule(next: Schedule, currentEndsOn?: string) {
  if (next.startsOn !== null && next.startsOn > next.endsOn) {
    throw new BadRequestException('startsOn cannot be after endsOn');
  }
  if (next.opensAt >= next.closesAt) {
    throw new BadRequestException('closesAt must be later than opensAt');
  }
  // An event may have ended, and must not block other edits.
  if (next.endsOn !== currentEndsOn && next.endsOn < todayInPhnomPenh()) {
    throw new BadRequestException('endsOn cannot be in the past');
  }
}

@Injectable()
export class TestDriveEventsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const rows = await this.prisma.testDriveEvent.findMany({
      orderBy: [{ endsOn: 'desc' }, { id: 'asc' }],
    });
    return rows.map(toStaffEvent);
  }

  /** The events a driver can still go to, the first to end first. */
  async findOpen() {
    const rows = await this.prisma.testDriveEvent.findMany({
      where: { closedAt: null, endsOn: { gte: new Date(todayInPhnomPenh()) } },
      orderBy: [{ endsOn: 'asc' }, { id: 'asc' }],
    });
    return rows.map(toDriverEvent);
  }

  async create(dto: CreateTestDriveEventDto) {
    const { title, place, models, bring, startsOn = null, ...fields } = dto;
    checkSchedule({ ...fields, startsOn });

    const row = await this.prisma.testDriveEvent.create({
      data: {
        ...fields,
        startsOn: toDate(startsOn),
        endsOn: new Date(dto.endsOn),
        titleEn: title.en,
        titleKm: title.km,
        placeEn: place.en,
        placeKm: place.km,
        modelsEn: models.en,
        modelsKm: models.km,
        bringEn: bring.en,
        bringKm: bring.km,
      },
    });
    return toStaffEvent(row);
  }

  async update(id: string, dto: UpdateTestDriveEventDto) {
    const row = await this.prisma.testDriveEvent.findUnique({ where: { id } });
    if (!row) throw new NotFoundException('Test drive event not found');

    const current = toDriverEvent(row);
    const { title, place, models, bring, isClosed, ...fields } = dto;
    const { startsOn, endsOn, opensAt, closesAt } = fields;
    checkSchedule(
      {
        startsOn: startsOn === undefined ? current.startsOn : startsOn,
        endsOn: endsOn ?? current.endsOn,
        opensAt: opensAt ?? current.opensAt,
        closesAt: closesAt ?? current.closesAt,
      },
      current.endsOn,
    );

    try {
      const updated = await this.prisma.testDriveEvent.update({
        // Matching updatedAt means the values checked above are still current.
        where: { id, updatedAt: row.updatedAt },
        data: {
          ...fields,
          startsOn: toDate(startsOn),
          endsOn: endsOn === undefined ? undefined : new Date(endsOn),
          titleEn: title?.en,
          titleKm: title?.km,
          placeEn: place?.en,
          placeKm: place?.km,
          modelsEn: models?.en,
          modelsKm: models?.km,
          bringEn: bring?.en,
          bringKm: bring?.km,
          closedAt:
            isClosed === undefined
              ? undefined
              : isClosed
                ? (row.closedAt ?? new Date())
                : null,
        },
      });
      return toStaffEvent(updated);
    } catch (error) {
      if (isRecordNotFound(error)) {
        throw new ConflictException(
          'Someone else just changed this event. Reload it and try again',
        );
      }
      throw error;
    }
  }
}
