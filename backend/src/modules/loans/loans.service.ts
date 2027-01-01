import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { todayInPhnomPenh } from '../../common/utils/phnom-penh-date.js';
import { vehicleTypeNames } from '../../common/utils/vehicle-type-names.js';
import { PrismaService } from '../../core/database/prisma.service.js';
import {
  CallResult,
  type Driver,
  LoanPlanType,
  Prisma,
} from '../../generated/prisma/client.js';
import type { AdminProfile } from '../admins/admins.service.js';
import type { SaveCallDto } from './dto/save-call.dto.js';
import {
  addDays,
  DAYS_PER_MONTH,
  MAX_PAYMENTS_PER_DAY,
  type LoanDays,
  loanDays,
  autoPayDays,
} from './loan-days.js';

const PHNOM_PENH_OFFSET_MS = 7 * 60 * 60 * 1000;

/** A `@db.Date` as YYYY-MM-DD. */
const dateOf = (date: Date) => date.toISOString().slice(0, 10);

/** YYYY-MM-DD as a `@db.Date`. */
const toDate = (date: string) => new Date(`${date}T00:00:00Z`);

/** The day in Phnom Penh of a moment, as YYYY-MM-DD. */
const dayInPhnomPenh = (moment: Date) =>
  new Date(moment.getTime() + PHNOM_PENH_OFFSET_MS).toISOString().slice(0, 10);

/** Prisma decimals to dollars, rounded to cents. */
const dollars = (value: { toString(): string } | number) =>
  Math.round(Number(value.toString()) * 100) / 100;

const loanFields = {
  driver: { select: { id: true, name: true, phone: true } },
  vehicle: {
    select: {
      code: true,
      name: true,
      type: true,
      priceUsd: true,
      company: { select: { name: true } },
    },
  },
  payments: { select: { dueOn: true, paidAt: true } },
  calls: { orderBy: { createdAt: 'asc' } },
  reminders: { select: { sentOn: true }, orderBy: { sentOn: 'asc' } },
} satisfies Prisma.LoanInclude;

type LoanRow = Prisma.LoanGetPayload<{ include: typeof loanFields }>;

/** A transaction, or the client itself. */
type Db = Prisma.TransactionClient;

@Injectable()
export class LoansService {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Starts the loan of an application whose vehicle was collected on
   * [pickedUpOn]: payments are due from the next day. Called inside the
   * pickup's transaction.
   */
  async createForApplication(
    db: Db,
    application: {
      id: string;
      driverId: string;
      dailyPaymentUsd: Prisma.Decimal | number;
      termMonths: number;
      offer: { vehicleId: string };
    },
    pickedUpOn: string,
  ) {
    const startsOn = toDate(addDays(pickedUpOn, 1));
    const dailyPayment = dollars(application.dailyPaymentUsd);
    await db.loan.create({
      data: {
        applicationId: application.id,
        driverId: application.driverId,
        vehicleId: application.offer.vehicleId,
        dailyPaymentUsd: dailyPayment,
        totalUsd:
          Math.round(
            dailyPayment * application.termMonths * DAYS_PER_MONTH * 100,
          ) / 100,
        startsOn,
        autoPay: true,
        autoPaySince: startsOn,
      },
    });
  }

  /** The driver's newest loan. */
  async forDriver(driver: Driver) {
    return this.driverView(await this.driversLoan(this.prisma, driver));
  }

  /** Pays today and the oldest missed day, as far as the rules allow. */
  async pay(driver: Driver) {
    await this.prisma.$transaction(async (tx) => {
      const row = await this.driversLoan(tx, driver);
      const days = this.days(row);
      if (days.paidOff) throw new ConflictException('Your loan is paid off');
      if (days.payNowDays.length === 0) {
        throw new ConflictException('There is nothing to pay now');
      }
      await tx.loanPayment.createMany({
        data: days.payNowDays.map((day) => ({
          loanId: row.id,
          dueOn: toDate(day),
          amountUsd: row.dailyPaymentUsd,
        })),
      });
    });
    return this.forDriver(driver);
  }

  /** Turns auto-pay on (from today) or off, and returns the loan. */
  async setAutoPay(driver: Driver, on: boolean) {
    const row = await this.driversLoan(this.prisma, driver);
    await this.prisma.loan.update({
      where: { id: row.id },
      data: on
        ? { autoPay: true, autoPaySince: toDate(todayInPhnomPenh()) }
        : { autoPay: false },
    });
    return this.forDriver(driver);
  }

  /** Every loan, with what staff need to follow missed payments. */
  async list() {
    const rows = await this.prisma.loan.findMany({
      orderBy: { createdAt: 'desc' },
      include: loanFields,
    });
    const settled = await Promise.all(
      rows.map((row) => this.settleAutoPay(this.prisma, row)),
    );
    return settled.map((row) => this.staffView(row));
  }

  /** Saves a call and, if the driver was reached, the plan agreed. */
  async saveCall(id: string, admin: AdminProfile, dto: SaveCallDto) {
    const row = await this.find(id);
    const today = todayInPhnomPenh();
    let plan: Pick<
      Prisma.LoanCallUncheckedCreateInput,
      'planType' | 'planEndsOn' | 'pauseReason'
    > = {};

    if (dto.result === CallResult.NO_ANSWER) {
      if (dto.plan) {
        throw new BadRequestException('A plan needs the driver to be reached');
      }
    } else {
      if (!dto.plan) {
        throw new BadRequestException('Choose the plan agreed with the driver');
      }
      if (dto.plan.type === LoanPlanType.PAUSE) {
        if (!dto.plan.days || !dto.plan.reason) {
          throw new BadRequestException('A pause needs its days and reason');
        }
        plan = {
          planType: LoanPlanType.PAUSE,
          planEndsOn: toDate(addDays(today, dto.plan.days - 1)),
          pauseReason: dto.plan.reason,
        };
      } else {
        // Twice the daily payment pays one missed day a day.
        const missed = this.days(row).missedDays.length;
        plan = {
          planType: LoanPlanType.CATCH_UP,
          planEndsOn: toDate(
            addDays(today, Math.ceil(missed / (MAX_PAYMENTS_PER_DAY - 1))),
          ),
        };
      }
    }

    await this.prisma.loanCall.create({
      data: {
        loanId: id,
        calledOn: toDate(today),
        result: dto.result,
        note: dto.note?.trim() ?? '',
        adminId: admin.id,
        ...plan,
      },
    });
    return this.staffView(await this.find(id));
  }

  /** Reminds the driver in the app. Once a day at most. */
  async sendReminder(id: string) {
    await this.find(id);
    await this.prisma.loanReminder.upsert({
      where: {
        loanId_sentOn: { loanId: id, sentOn: toDate(todayInPhnomPenh()) },
      },
      create: { loanId: id, sentOn: toDate(todayInPhnomPenh()) },
      update: {},
    });
    return this.staffView(await this.find(id));
  }

  private async find(id: string) {
    const row = await this.prisma.loan.findUnique({
      where: { id },
      include: loanFields,
    });
    if (!row) throw new NotFoundException('Loan not found');
    return this.settleAutoPay(this.prisma, row);
  }

  private async driversLoan(db: Db | PrismaService, driver: Driver) {
    const row = await db.loan.findFirst({
      where: { driverId: driver.id },
      orderBy: { createdAt: 'desc' },
      include: loanFields,
    });
    if (!row) throw new NotFoundException('No loan yet');
    return this.settleAutoPay(db, row);
  }

  /**
   * Takes the payments auto-pay is due, from the driver's earnings
   * (simulated: it always succeeds), so a loan is always read up to date.
   */
  private async settleAutoPay(
    db: Db | PrismaService,
    row: LoanRow,
  ): Promise<LoanRow> {
    if (!row.autoPay || !row.autoPaySince) return row;
    const today = todayInPhnomPenh();
    const days = autoPayDays({
      startsOn: dateOf(row.startsOn),
      today,
      autoPaySince: dateOf(row.autoPaySince),
      dailyPayment: dollars(row.dailyPaymentUsd),
      total: dollars(row.totalUsd),
      paidDays: row.payments.map(({ dueOn }) => dateOf(dueOn)),
      pauses: this.pauses(row),
    });
    if (days.length === 0) return row;

    await db.loanPayment.createMany({
      data: days.map((day) => ({
        loanId: row.id,
        dueOn: toDate(day),
        amountUsd: row.dailyPaymentUsd,
        // Past days were taken in the evening of that day.
        paidAt: day === today ? new Date() : new Date(`${day}T13:00:00Z`),
      })),
      skipDuplicates: true,
    });
    const settled = await db.loan.findUnique({
      where: { id: row.id },
      include: loanFields,
    });
    return settled ?? row;
  }

  private pauses(row: LoanRow) {
    return row.calls
      .filter((call) => call.planType === LoanPlanType.PAUSE && call.planEndsOn)
      .map((call) => ({
        from: dateOf(call.calledOn),
        to: dateOf(call.planEndsOn!),
      }));
  }

  private days(row: LoanRow): LoanDays {
    const today = todayInPhnomPenh();
    return loanDays({
      startsOn: dateOf(row.startsOn),
      today,
      dailyPayment: dollars(row.dailyPaymentUsd),
      total: dollars(row.totalUsd),
      paidDays: row.payments.map(({ dueOn }) => dateOf(dueOn)),
      paymentsMadeToday: row.payments.filter(
        ({ paidAt }) => dayInPhnomPenh(paidAt) === today,
      ).length,
      pauses: this.pauses(row),
    });
  }

  /** The plan of the newest call that agreed one, if it hasn't ended. */
  private activePlan(row: LoanRow) {
    const call = row.calls.findLast((c) => c.planType && c.planEndsOn);
    if (!call || dateOf(call.planEndsOn!) < todayInPhnomPenh()) return null;
    return {
      type: call.planType === LoanPlanType.PAUSE ? 'pause' : 'catchUp',
      endsOn: dateOf(call.planEndsOn!),
      reason: call.pauseReason?.toLowerCase() ?? null,
    };
  }

  /** What the driver app's My loan screens show. */
  private driverView(row: LoanRow) {
    const days = this.days(row);
    return {
      id: row.id,
      vehicle: {
        id: row.vehicle.code,
        name: row.vehicle.name,
        brand: row.vehicle.company.name,
        type: vehicleTypeNames[row.vehicle.type],
        price: dollars(row.vehicle.priceUsd),
      },
      dailyPayment: dollars(row.dailyPaymentUsd),
      totalAmount: dollars(row.totalUsd),
      startsOn: dateOf(row.startsOn),
      today: todayInPhnomPenh(),
      paidDays: days.paidDays,
      missedDays: days.missedDays,
      pausedDays: days.pausedDays,
      payNowAmount: days.payNowAmount,
      paidOff: days.paidOff,
      autoPay: row.autoPay,
      // What staff agreed on a call, while it lasts.
      plan: this.activePlan(row),
      lastReminderOn: row.reminders.at(-1)
        ? dateOf(row.reminders.at(-1)!.sentOn)
        : null,
    };
  }

  /** What the admin portal's Loan repayments page shows. */
  private staffView(row: LoanRow) {
    const days = this.days(row);
    const statusOfDay: Record<string, 'PAID' | 'MISSED'> = {};
    for (const day of days.paidDays) statusOfDay[day] = 'PAID';
    for (const day of days.missedDays) statusOfDay[day] = 'MISSED';

    // The plan of the newest call that agreed one.
    const planCall = row.calls.findLast(
      (call) => call.planType && call.planEndsOn,
    );
    const lastCall = row.calls.at(-1);

    return {
      id: row.id,
      driver: row.driver.name,
      phone: row.driver.phone,
      vehicle: row.vehicle.name,
      autoPay: row.autoPay,
      dailyPaymentUsd: dollars(row.dailyPaymentUsd),
      totalUsd: dollars(row.totalUsd),
      startedOn: dateOf(row.startsOn),
      days: statusOfDay,
      remindersOn: row.reminders.map(({ sentOn }) => dateOf(sentOn)),
      plan: planCall
        ? planCall.planType === LoanPlanType.PAUSE
          ? {
              type: 'PAUSE' as const,
              endsOn: dateOf(planCall.planEndsOn!),
              reason: planCall.pauseReason!,
            }
          : { type: 'CATCH_UP' as const, endsOn: dateOf(planCall.planEndsOn!) }
        : null,
      lastCall: lastCall
        ? {
            calledOn: dateOf(lastCall.calledOn),
            result: lastCall.result,
            note: lastCall.note,
          }
        : null,
    };
  }
}
