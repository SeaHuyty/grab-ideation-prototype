import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { todayInPhnomPenh } from '../../common/utils/phnom-penh-date.js';
import type { Environment } from '../../core/config/configuration.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import {
  type Driver,
  type DriverDocumentType,
  LoanApplicationStatus,
  OfferType,
  Prisma,
  RejectionReason,
} from '../../generated/prisma/client.js';
import type { AdminProfile } from '../admins/admins.service.js';
import { LoansService } from '../loans/loans.service.js';
import type { ArrangePickupDto } from './dto/arrange-pickup.dto.js';

/** The reasons about one of the driver's documents. */
const DOCUMENT_REASONS: RejectionReason[] = [
  RejectionReason.DOCUMENT_EXPIRED,
  RejectionReason.DOCUMENT_NOT_VERIFIED,
];

/** A rejection as the driver app names it, such as "documentExpired". */
const camel = (value: string) =>
  value
    .toLowerCase()
    .replace(/_([a-z])/g, (_, letter: string) => letter.toUpperCase());

export interface Rejection {
  code: RejectionReason;
  document?: DriverDocumentType;
  note?: string;
}

/** Prisma decimals to dollars, rounded to cents. */
const dollars = (value: { toString(): string } | number) =>
  Math.round(Number(value.toString()) * 100) / 100;

const vehicleFields = {
  offer: {
    select: {
      vehicle: { select: { code: true, name: true, companyId: true } },
    },
  },
  pickupShowroom: { select: { id: true, name: true, address: true } },
} satisfies Prisma.LoanApplicationInclude;

/** A `@db.Date` as YYYY-MM-DD. */
const dateOf = (date: Date) => date.toISOString().slice(0, 10);

/** YYYY-MM-DD as a `@db.Date`. */
const toDate = (date: string) => new Date(`${date}T00:00:00Z`);

const PHNOM_PENH_OFFSET_MS = 7 * 60 * 60 * 1000;

const listFields = {
  ...vehicleFields,
  driver: { select: { id: true, name: true, phone: true } },
} satisfies Prisma.LoanApplicationInclude;

const detailFields = {
  ...vehicleFields,
  driver: {
    select: {
      id: true,
      name: true,
      khmerName: true,
      phone: true,
      rating: true,
      earningsPerDay: true,
      documents: { orderBy: { type: 'asc' } },
    },
  },
  reviewedBy: { select: { name: true } },
  offer: {
    select: {
      vehicle: {
        select: {
          code: true,
          name: true,
          companyId: true,
          // Where staff can arrange the pickup.
          company: {
            select: {
              showrooms: {
                select: { id: true, name: true, address: true },
                orderBy: { name: 'asc' },
              },
            },
          },
        },
      },
    },
  },
} satisfies Prisma.LoanApplicationInclude;

type WithVehicle = Prisma.LoanApplicationGetPayload<{
  include: typeof vehicleFields;
}>;
type ListRow = Prisma.LoanApplicationGetPayload<{ include: typeof listFields }>;
type DetailRow = Prisma.LoanApplicationGetPayload<{
  include: typeof detailFields;
}>;

/** What both the driver and staff see about an application. */
function basics(row: WithVehicle) {
  return {
    id: row.id,
    appliedAt: row.createdAt,
    reviewedAt: row.reviewedAt,
    vehicle: { id: row.offer.vehicle.code, name: row.offer.vehicle.name },
    deposit: dollars(row.depositUsd),
    dailyPayment: dollars(row.dailyPaymentUsd),
    termMonths: row.termMonths,
    pickup: row.pickupOn
      ? { on: dateOf(row.pickupOn), showroom: row.pickupShowroom }
      : null,
    pickedUpOn: row.pickedUpOn ? dateOf(row.pickedUpOn) : null,
  };
}

@Injectable()
export class LoanApplicationsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService<Environment, true>,
    private readonly loans: LoansService,
  ) {}

  /**
   * Applies for [vehicleCode]'s daily auto-loan, with its terms of today.
   * A driver can't apply while an application waits for an answer, or once
   * one is approved; after a rejection, they can apply again.
   */
  async apply(driver: Driver, vehicleCode: string) {
    const offer = await this.prisma.vehicleOffer.findFirst({
      where: {
        type: OfferType.DAILY_AUTO_LOAN,
        vehicle: { code: vehicleCode },
      },
    });
    if (!offer) {
      throw new NotFoundException('This vehicle has no daily auto-loan');
    }

    const created = await this.prisma.$transaction(async (tx) => {
      // One daily auto-loan per driver: none while one waits or is approved.
      const open = await tx.loanApplication.findFirst({
        where: {
          driverId: driver.id,
          status: {
            in: [LoanApplicationStatus.PENDING, LoanApplicationStatus.APPROVED],
          },
        },
        select: { status: true },
      });
      if (open?.status === LoanApplicationStatus.PENDING) {
        throw new ConflictException(
          'You already have an application waiting for an answer',
        );
      }
      if (open?.status === LoanApplicationStatus.APPROVED) {
        throw new ConflictException(
          'You already have an approved daily auto-loan',
        );
      }
      return tx.loanApplication.create({
        data: {
          driverId: driver.id,
          offerId: offer.id,
          depositUsd: offer.depositUsd ?? 0,
          dailyPaymentUsd: offer.paymentUsd,
          termMonths: offer.termMonths,
        },
        include: vehicleFields,
      });
    });
    return this.forDriver(created);
  }

  /** The driver's newest application. */
  async latest(driver: Driver) {
    const row = await this.prisma.loanApplication.findFirst({
      where: { driverId: driver.id },
      orderBy: { createdAt: 'desc' },
      include: vehicleFields,
    });
    if (!row) throw new NotFoundException('No application yet');
    return this.forDriver(row);
  }

  /** Newest first, optionally only those with [status]. */
  async list(status?: LoanApplicationStatus) {
    const rows = await this.prisma.loanApplication.findMany({
      where: status ? { status } : undefined,
      orderBy: { createdAt: 'desc' },
      include: listFields,
    });
    return rows.map((row) => this.forList(row));
  }

  async find(id: string) {
    const row = await this.prisma.loanApplication.findUnique({
      where: { id },
      include: detailFields,
    });
    if (!row) throw new NotFoundException('Application not found');
    return this.forStaff(row);
  }

  /**
   * Approves a waiting application, with when and where the driver collects
   * the vehicle. The loan starts once staff mark it picked up.
   */
  async approve(id: string, admin: AdminProfile, pickup: ArrangePickupDto) {
    await this.checkPickup(id, pickup);
    await this.decide(id, admin, {
      status: LoanApplicationStatus.APPROVED,
      pickupOn: toDate(pickup.pickupOn),
      pickupShowroomId: pickup.showroomId,
    });
    return this.find(id);
  }

  /** Changes the pickup of an approved application, until it happens. */
  async reschedulePickup(id: string, pickup: ArrangePickupDto) {
    await this.checkPickup(id, pickup);
    const { count } = await this.prisma.loanApplication.updateMany({
      where: { id, status: LoanApplicationStatus.APPROVED, pickedUpOn: null },
      data: {
        pickupOn: toDate(pickup.pickupOn),
        pickupShowroomId: pickup.showroomId,
      },
    });
    if (count === 0) {
      throw new ConflictException(
        'Only an approved application not yet picked up can be rescheduled',
      );
    }
    return this.find(id);
  }

  /** Records the day the driver collected the vehicle, and starts the loan. */
  async markPickedUp(id: string, pickedUpOn: string) {
    const row = await this.prisma.loanApplication.findUnique({
      where: { id },
      select: { status: true, pickedUpOn: true, reviewedAt: true },
    });
    if (!row) throw new NotFoundException('Application not found');
    if (row.status !== LoanApplicationStatus.APPROVED || row.pickedUpOn) {
      throw new ConflictException(
        'Only an approved application not yet picked up can be marked',
      );
    }
    const approvedOn = new Date(
      row.reviewedAt!.getTime() + PHNOM_PENH_OFFSET_MS,
    )
      .toISOString()
      .slice(0, 10);
    if (pickedUpOn < approvedOn || pickedUpOn > todayInPhnomPenh()) {
      throw new BadRequestException(
        'The pickup day must be between the approval and today',
      );
    }

    await this.prisma.$transaction(async (tx) => {
      const { count } = await tx.loanApplication.updateMany({
        where: { id, pickedUpOn: null },
        data: { pickedUpOn: toDate(pickedUpOn) },
      });
      if (count === 0) {
        throw new ConflictException('This vehicle was already picked up');
      }
      const application = await tx.loanApplication.findUniqueOrThrow({
        where: { id },
        include: { offer: { select: { vehicleId: true } } },
      });
      await this.loans.createForApplication(tx, application, pickedUpOn);
    });
    return this.find(id);
  }

  /** The day is today or later, and the showroom sells the vehicle. */
  private async checkPickup(id: string, pickup: ArrangePickupDto) {
    if (pickup.pickupOn < todayInPhnomPenh()) {
      throw new BadRequestException('The pickup day must be today or later');
    }
    const application = await this.prisma.loanApplication.findUnique({
      where: { id },
      select: {
        offer: { select: { vehicle: { select: { companyId: true } } } },
      },
    });
    if (!application) throw new NotFoundException('Application not found');
    const showroom = await this.prisma.showroom.findUnique({
      where: { id: pickup.showroomId },
      select: { companyId: true },
    });
    if (showroom?.companyId !== application.offer.vehicle.companyId) {
      throw new BadRequestException(
        "Choose one of the vehicle's partner showrooms",
      );
    }
  }

  async reject(id: string, admin: AdminProfile, rejection: Rejection) {
    const needsDocument = DOCUMENT_REASONS.includes(rejection.code);
    if (needsDocument && !rejection.document) {
      throw new BadRequestException('Choose the document this reason is about');
    }
    if (!needsDocument && rejection.document) {
      throw new BadRequestException(
        'Only the document reasons are about a document',
      );
    }
    if (rejection.code === RejectionReason.OTHER && !rejection.note) {
      throw new BadRequestException('Add a note to explain the reason');
    }
    await this.decide(id, admin, {
      status: LoanApplicationStatus.REJECTED,
      rejectionCode: rejection.code,
      rejectionDocument: rejection.document ?? null,
      rejectionNote: rejection.note ?? null,
    });
    return this.find(id);
  }

  /** Only a pending application can be decided, and only once. */
  private async decide(
    id: string,
    admin: AdminProfile,
    decision: Pick<
      Prisma.LoanApplicationUncheckedUpdateManyInput,
      | 'status'
      | 'rejectionCode'
      | 'rejectionDocument'
      | 'rejectionNote'
      | 'pickupOn'
      | 'pickupShowroomId'
    >,
    db: Prisma.TransactionClient | PrismaService = this.prisma,
  ) {
    const { count } = await db.loanApplication.updateMany({
      where: { id, status: LoanApplicationStatus.PENDING },
      data: { ...decision, reviewedById: admin.id, reviewedAt: new Date() },
    });
    if (count === 0) {
      const exists = await db.loanApplication.findUnique({
        where: { id },
        select: { id: true },
      });
      if (!exists) throw new NotFoundException('Application not found');
      throw new ConflictException('This application has already been decided');
    }
  }

  private forDriver(row: WithVehicle) {
    return {
      ...basics(row),
      // The names the Flutter app uses.
      status: row.status.toLowerCase() as 'pending' | 'approved' | 'rejected',
      rejection: row.rejectionCode
        ? {
            reason: camel(row.rejectionCode),
            document: row.rejectionDocument && camel(row.rejectionDocument),
            note: row.rejectionNote,
          }
        : null,
    };
  }

  private forList(row: ListRow) {
    return {
      ...basics(row),
      status: row.status,
      driver: row.driver,
    };
  }

  private forStaff(row: DetailRow) {
    const earningsPerDay = dollars(row.driver.earningsPerDay);
    const dailyPayment = dollars(row.dailyPaymentUsd);
    const today = todayInPhnomPenh();

    return {
      ...basics(row),
      status: row.status,
      rejection: row.rejectionCode
        ? {
            code: row.rejectionCode,
            document: row.rejectionDocument,
            note: row.rejectionNote,
          }
        : null,
      reviewedBy: row.reviewedBy?.name ?? null,
      // Where staff can arrange the pickup: the partner's showrooms.
      showrooms: row.offer.vehicle.company.showrooms,
      driver: {
        id: row.driver.id,
        name: row.driver.name,
        khmerName: row.driver.khmerName,
        phone: row.driver.phone,
        rating: Number(row.driver.rating.toString()),
        earningsPerDay,
      },
      // What the loan takes from the driver's earnings each day.
      sharePercent:
        earningsPerDay > 0
          ? Math.round((dailyPayment / earningsPerDay) * 100)
          : null,
      keepPerDay: Math.round((earningsPerDay - dailyPayment) * 100) / 100,
      // The share above which a way to pay isn't suggested to drivers.
      affordableSharePercent: this.config.get('AFFORDABLE_SHARE_PERCENT', {
        infer: true,
      }),
      documents: row.driver.documents.map((document) => {
        const expiresOn =
          document.expiresOn?.toISOString().slice(0, 10) ?? null;
        return {
          type: document.type,
          number: document.number,
          expiresOn,
          expired: expiresOn !== null && expiresOn < today,
          verifiedByGrab: document.verifiedByGrab,
        };
      }),
    };
  }
}
