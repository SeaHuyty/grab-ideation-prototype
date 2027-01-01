import { randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { TokenService } from '@nestjs/authentication';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PrismaService } from '../../src/core/database/prisma.service.js';
import { AdminRole } from '../../src/generated/prisma/client.js';

const adminId = 'b3b1c9a4-6c0e-4a55-9c1d-2f1f6b1f0a11';
const driverId = '5e1a9c42-7b3d-4f6e-9a8c-2d4f6b8a0c13';
const otherDriverId = '8d2b4f61-3a5c-4e7d-8b9f-6c1e3a5d7f24';
const loanId = 'e5c3a7b9-4d6f-4e8a-9b3c-000000000001';
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

const decimal = (value: string) => ({ toString: () => value });
const date = (day: string) => new Date(`${day}T00:00:00Z`);

const drivers = {
  [driverId]: { id: driverId, name: 'Keo Sophea', phone: '012555111' },
  [otherDriverId]: { id: otherDriverId, name: 'Mao Rithy', phone: '012555222' },
};

type Payment = { dueOn: Date; paidAt: Date };
type Call = {
  id: string;
  calledOn: Date;
  result: string;
  note: string;
  planType: string | null;
  planEndsOn: Date | null;
  pauseReason: string | null;
  createdAt: Date;
};

describe('Loans (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;
  let payments: Payment[];
  let calls: Call[];
  let reminders: { sentOn: Date }[];
  let autoPay: { on: boolean; since: Date | null };

  // A WEGO loan that started on 5 January; today is 10 January.
  const loan = () => ({
    id: loanId,
    driverId,
    dailyPaymentUsd: decimal('3.00'),
    totalUsd: decimal('3240.00'),
    startsOn: date('2027-01-05'),
    autoPay: autoPay.on,
    autoPaySince: autoPay.since,
    createdAt: new Date(),
    driver: drivers[driverId],
    vehicle: {
      code: 'wego',
      name: 'WEGO',
      type: 'TUK_TUK',
      priceUsd: decimal('3900.00'),
      company: { name: 'WEGO' },
    },
    payments,
    calls: [...calls].sort((a, b) => +a.createdAt - +b.createdAt),
    reminders: [...reminders].sort((a, b) => +a.sentOn - +b.sentOn),
  });

  const loanDb = {
    findFirst: async ({ where }: { where: { driverId: string } }) =>
      where.driverId === driverId ? loan() : null,
    findUnique: async ({ where }: { where: { id: string } }) =>
      where.id === loanId ? loan() : null,
    findMany: async () => [loan()],
    update: async ({
      data,
    }: {
      data: { autoPay: boolean; autoPaySince?: Date };
    }) => {
      autoPay = { on: data.autoPay, since: data.autoPaySince ?? autoPay.since };
    },
  };
  const loanPayment = {
    createMany: async ({
      data,
    }: {
      data: { dueOn: Date; paidAt?: Date }[];
    }) => {
      for (const row of data) {
        if (payments.some((p) => +p.dueOn === +row.dueOn)) continue;
        payments.push({ dueOn: row.dueOn, paidAt: row.paidAt ?? new Date() });
      }
      return { count: data.length };
    },
  };

  const prisma = {
    admin: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === adminId
          ? {
              id: adminId,
              email: 'a@example.com',
              name: 'Admin',
              role: AdminRole.ADMIN,
            }
          : null,
    },
    driver: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        drivers[where.id as keyof typeof drivers] ?? null,
    },
    loan: loanDb,
    loanPayment,
    loanCall: {
      create: async ({ data }: { data: Partial<Call> }) => {
        calls.push({
          id: randomUUID(),
          planType: null,
          planEndsOn: null,
          pauseReason: null,
          note: '',
          createdAt: new Date(Date.now() + calls.length),
          ...data,
        } as Call);
      },
    },
    loanReminder: {
      upsert: async ({ create }: { create: { sentOn: Date } }) => {
        if (!reminders.some((r) => +r.sentOn === +create.sentOn))
          reminders.push(create);
      },
    },
    $transaction: <T>(work: (tx: unknown) => Promise<T>) =>
      work({ loan: loanDb, loanPayment }),
  };

  const asDriver = (id = driverId) => ({
    loan: () =>
      request(app.getHttpServer())
        .get('/drivers/me/loan')
        .set('X-Driver-Id', id),
    pay: () =>
      request(app.getHttpServer())
        .post('/drivers/me/loan/payments')
        .set('X-Driver-Id', id),
  });
  const asAdmin = (method: 'get' | 'post', path: string, body?: object) => {
    const req = request(app.getHttpServer())
      [method](path)
      .set('Authorization', `Bearer ${token}`);
    return body ? req.send(body) : req;
  };

  beforeEach(async () => {
    // 01:00 on 10 January 2027 in Phnom Penh.
    vi.setSystemTime('2027-01-09T18:00:00Z');
    // Paid 5, 6 and 7 January; missed 8 and 9.
    payments = ['2027-01-05', '2027-01-06', '2027-01-07'].map((day) => ({
      dueOn: date(day),
      paidAt: new Date(`${day}T05:00:00Z`),
    }));
    calls = [];
    reminders = [];
    // This driver pays by hand, so missed days can happen.
    autoPay = { on: false, since: null };
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PrismaService)
      .useValue(prisma)
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
    ({ accessToken: token } = await moduleRef
      .get(TokenService, { strict: false })
      .issue(adminId, { method: 'password' }));
  });

  afterEach(async () => {
    vi.useRealTimers();
    await app.close();
  });

  describe('the driver', () => {
    it('sees their loan with paid and missed days and what to pay now', async () => {
      const { body } = await asDriver().loan().expect(200);

      expect(body.data).toMatchObject({
        id: loanId,
        vehicle: {
          id: 'wego',
          name: 'WEGO',
          brand: 'WEGO',
          type: 'tukTuk',
          price: 3900,
        },
        dailyPayment: 3,
        totalAmount: 3240,
        startsOn: '2027-01-05',
        today: '2027-01-10',
        paidDays: ['2027-01-05', '2027-01-06', '2027-01-07'],
        missedDays: ['2027-01-08', '2027-01-09'],
        pausedDays: [],
        plan: null,
        lastReminderOn: null,
        // Today and the oldest missed day.
        payNowAmount: 6,
        paidOff: false,
      });
    });

    it('pays today and the oldest missed day, then at most twice a day', async () => {
      const { body } = await asDriver().pay().expect(200);

      expect(body.data.paidDays).toEqual([
        '2027-01-05',
        '2027-01-06',
        '2027-01-07',
        '2027-01-08',
        '2027-01-10',
      ]);
      expect(body.data.missedDays).toEqual(['2027-01-09']);
      expect(body.data.payNowAmount).toBe(0);

      const again = await asDriver().pay().expect(409);
      expect(again.body.message).toBe('There is nothing to pay now');
    });

    it('turns auto-pay on from today, which pays today but not missed days', async () => {
      const { body } = await request(app.getHttpServer())
        .patch('/drivers/me/loan/auto-pay')
        .set('X-Driver-Id', driverId)
        .send({ on: true })
        .expect(200);

      expect(body.data.autoPay).toBe(true);
      expect(body.data.paidDays).toContain('2027-01-10');
      expect(body.data.missedDays).toEqual(['2027-01-08', '2027-01-09']);
      // Today is paid; one missed day can still be caught up by hand.
      expect(body.data.payNowAmount).toBe(3);
    });

    it('with auto-pay, pays every day since it was turned on', async () => {
      autoPay = { on: true, since: date('2027-01-08') };

      const { body } = await asDriver().loan().expect(200);

      expect(body.data.missedDays).toEqual([]);
      expect(body.data.paidDays).toEqual([
        '2027-01-05',
        '2027-01-06',
        '2027-01-07',
        '2027-01-08',
        '2027-01-09',
        '2027-01-10',
      ]);
      expect(body.data.payNowAmount).toBe(0);
    });

    it('turns auto-pay off', async () => {
      autoPay = { on: true, since: date('2027-01-05') };
      const setAutoPay = (body: object) =>
        request(app.getHttpServer())
          .patch('/drivers/me/loan/auto-pay')
          .set('X-Driver-Id', driverId)
          .send(body);

      const { body } = await setAutoPay({ on: false }).expect(200);
      expect(body.data.autoPay).toBe(false);
      await setAutoPay({ on: 'yes' }).expect(400);
    });

    it('has no loan before one is approved', async () => {
      await asDriver(otherDriverId).loan().expect(404);
      await asDriver(otherDriverId).pay().expect(404);
    });
  });

  describe('staff', () => {
    it('must be signed in', async () => {
      await request(app.getHttpServer()).get('/loans').expect(401);
      await request(app.getHttpServer())
        .post(`/loans/${loanId}/reminders`)
        .expect(401);
    });

    it('see every loan with its days, in the shape of the page', async () => {
      const { body } = await asAdmin('get', '/loans').expect(200);

      expect(body.data).toEqual([
        {
          id: loanId,
          driver: 'Keo Sophea',
          phone: '012555111',
          vehicle: 'WEGO',
          dailyPaymentUsd: 3,
          totalUsd: 3240,
          startedOn: '2027-01-05',
          days: {
            '2027-01-05': 'PAID',
            '2027-01-06': 'PAID',
            '2027-01-07': 'PAID',
            '2027-01-08': 'MISSED',
            '2027-01-09': 'MISSED',
          },
          remindersOn: [],
          plan: null,
          lastCall: null,
          autoPay: false,
        },
      ]);
    });

    it('agree a catch-up that lasts as many days as were missed', async () => {
      const { body } = await asAdmin('post', `/loans/${loanId}/calls`, {
        result: 'REACHED',
        note: 'Will pay double.',
        plan: { type: 'CATCH_UP' },
      }).expect(201);

      expect(body.data.plan).toEqual({
        type: 'CATCH_UP',
        endsOn: '2027-01-12',
      });
      expect(body.data.lastCall).toEqual({
        calledOn: '2027-01-10',
        result: 'REACHED',
        note: 'Will pay double.',
      });
    });

    it('agree a pause from today, whose days are never missed', async () => {
      const { body } = await asAdmin('post', `/loans/${loanId}/calls`, {
        result: 'REACHED',
        note: 'Tuk-tuk is in the garage.',
        plan: { type: 'PAUSE', days: 3, reason: 'REPAIR' },
      }).expect(201);
      expect(body.data.plan).toEqual({
        type: 'PAUSE',
        endsOn: '2027-01-12',
        reason: 'REPAIR',
      });

      const driver = await asDriver().loan().expect(200);
      // The driver sees the pause staff agreed.
      expect(driver.body.data.plan).toEqual({
        type: 'pause',
        endsOn: '2027-01-12',
        reason: 'repair',
      });
      expect(driver.body.data.pausedDays).toEqual([
        '2027-01-10',
        '2027-01-11',
        '2027-01-12',
      ]);
      // Nothing is due today, but the oldest missed day can still be paid.
      expect(driver.body.data.payNowAmount).toBe(3);
    });

    it('keep an earlier plan when the driver does not answer', async () => {
      await asAdmin('post', `/loans/${loanId}/calls`, {
        result: 'REACHED',
        plan: { type: 'CATCH_UP' },
      }).expect(201);
      const { body } = await asAdmin('post', `/loans/${loanId}/calls`, {
        result: 'NO_ANSWER',
        note: 'No answer.',
      }).expect(201);

      expect(body.data.plan).toEqual({
        type: 'CATCH_UP',
        endsOn: '2027-01-12',
      });
      expect(body.data.lastCall.result).toBe('NO_ANSWER');
    });

    it('get a clear error for a call that breaks the rules', async () => {
      const call = (body: object) =>
        asAdmin('post', `/loans/${loanId}/calls`, body).expect(400);

      await call({});
      await call({ result: 'NO_ANSWER', plan: { type: 'CATCH_UP' } });
      await call({ result: 'REACHED' });
      await call({
        result: 'REACHED',
        plan: { type: 'PAUSE', reason: 'REPAIR' },
      });
      await call({
        result: 'REACHED',
        plan: { type: 'PAUSE', days: 8, reason: 'REPAIR' },
      });
      await call({ result: 'REACHED', plan: { type: 'HOLIDAY' } });
      expect(calls).toHaveLength(0);
    });

    it('send one reminder a day at most', async () => {
      await asAdmin('post', `/loans/${loanId}/reminders`).expect(201);
      const { body } = await asAdmin(
        'post',
        `/loans/${loanId}/reminders`,
      ).expect(201);

      expect(body.data.remindersOn).toEqual(['2027-01-10']);
      const driver = await asDriver().loan().expect(200);
      expect(driver.body.data.lastReminderOn).toBe('2027-01-10');
    });

    it('get 404 for an unknown loan', async () => {
      await asAdmin('post', `/loans/${unknownId}/reminders`).expect(404);
      await asAdmin('post', `/loans/${unknownId}/calls`, {
        result: 'NO_ANSWER',
      }).expect(404);
    });
  });
});
