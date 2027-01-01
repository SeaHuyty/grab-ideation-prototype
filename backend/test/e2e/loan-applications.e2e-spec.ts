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
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

// Decimal columns come back as Prisma decimals; anything with toString() works.
const decimal = (value: string) => ({ toString: () => value });

// Keo Sophea, earning $11 a day, as seeded.
const driver = {
  id: driverId,
  name: 'Keo Sophea',
  khmerName: 'កែវ សោភា',
  phone: '012555111',
  rating: decimal('4.70'),
  earningsPerDay: decimal('11.00'),
  documents: [
    {
      type: 'NATIONAL_ID',
      number: '030405060',
      expiresOn: new Date('2032-01-27'),
      verifiedByGrab: true,
    },
    {
      type: 'DRIVING_LICENCE',
      number: 'PP-331845',
      expiresOn: new Date('2026-10-31'),
      verifiedByGrab: true,
    },
    {
      type: 'VEHICLE_REGISTRATION',
      number: 'PP 3EF-1122',
      expiresOn: null,
      verifiedByGrab: false,
    },
  ],
};

const showroom = {
  id: 'a9d1c3e5-7b2f-4a68-9c0e-000000001001',
  name: 'WEGO shop, Toul Kork',
  address: 'St. 289, Toul Kork, Phnom Penh',
};
const otherShowroomId = 'a9d1c3e5-7b2f-4a68-9c0e-000000001003';
// Approving needs when and where the driver collects the vehicle.
const pickup = { pickupOn: '2027-01-05', showroomId: showroom.id };

const wegoDailyLoan = {
  id: 'wego-daily',
  type: 'DAILY_AUTO_LOAN',
  vehicle: {
    code: 'wego',
    name: 'WEGO',
    companyId: 'wego-company',
    company: { showrooms: [] as object[] },
  },
  depositUsd: decimal('780.00'),
  paymentUsd: decimal('3.00'),
  termMonths: 36,
};

type Application = {
  id: string;
  driverId: string;
  offerId: string;
  depositUsd: unknown;
  dailyPaymentUsd: unknown;
  termMonths: number;
  status: string;
  rejectionCode: string | null;
  rejectionDocument: string | null;
  rejectionNote: string | null;
  pickupOn: Date | null;
  pickupShowroomId: string | null;
  pickedUpOn: Date | null;
  reviewedById: string | null;
  reviewedAt: Date | null;
  createdAt: Date;
};

describe('Loan applications (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;
  let applications: Application[];
  let clock: number;
  let loans: { applicationId: string; startsOn: Date; totalUsd: number }[];

  // Every relation the service asks for, whatever it selects.
  const withRelations = (row: Application) => ({
    ...row,
    offer: {
      vehicle: { ...wegoDailyLoan.vehicle, company: { showrooms: [showroom] } },
    },
    pickupShowroom: row.pickupShowroomId === showroom.id ? showroom : null,
    driver,
    reviewedBy: row.reviewedById ? { name: 'Admin' } : null,
  });
  const matches = (row: Application, where: object = {}) =>
    Object.entries(where).every(([key, value]) => {
      const field = row[key as keyof Application];
      return value && typeof value === 'object' && 'in' in value
        ? (value.in as unknown[]).includes(field)
        : field === value;
    });
  const newestFirst = (a: Application, b: Application) =>
    +b.createdAt - +a.createdAt;

  const loanApplication = {
    findFirst: async ({ where }: { where: Partial<Application> }) => {
      const row = applications
        .filter((r) => matches(r, where))
        .sort(newestFirst)[0];
      return row ? withRelations(row) : null;
    },
    findMany: async ({ where }: { where?: Partial<Application> }) =>
      applications
        .filter((r) => matches(r, where))
        .sort(newestFirst)
        .map(withRelations),
    findUnique: async ({ where }: { where: { id: string } }) => {
      const row = applications.find((r) => r.id === where.id);
      return row ? withRelations(row) : null;
    },
    findUniqueOrThrow: async ({ where }: { where: { id: string } }) => {
      const row = applications.find((r) => r.id === where.id)!;
      return { ...withRelations(row), offer: { vehicleId: 'wego-vehicle' } };
    },
    create: async ({ data }: { data: Partial<Application> }) => {
      const row: Application = {
        id: randomUUID(),
        status: 'PENDING',
        rejectionCode: null,
        rejectionDocument: null,
        rejectionNote: null,
        pickupOn: null,
        pickupShowroomId: null,
        pickedUpOn: null,
        reviewedById: null,
        reviewedAt: null,
        createdAt: new Date(clock++),
        ...data,
      } as Application;
      applications.push(row);
      return withRelations(row);
    },
    updateMany: async ({
      where,
      data,
    }: {
      where: Partial<Application>;
      data: Partial<Application>;
    }) => {
      const rows = applications.filter((r) => matches(r, where));
      rows.forEach((r) => Object.assign(r, data));
      return { count: rows.length };
    },
  };

  const prisma = {
    admin: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === adminId
          ? {
              id: adminId,
              email: 'admin@example.com',
              name: 'Admin',
              role: AdminRole.ADMIN,
            }
          : null,
    },
    driver: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === driverId ? driver : null,
    },
    vehicleOffer: {
      findFirst: async ({
        where,
      }: {
        where: { type: string; vehicle: { code: string } };
      }) =>
        where.type === wegoDailyLoan.type &&
        where.vehicle.code === wegoDailyLoan.vehicle.code
          ? wegoDailyLoan
          : null,
    },
    loanApplication,
    showroom: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === showroom.id
          ? { companyId: 'wego-company' }
          : where.id === otherShowroomId
            ? { companyId: 'byd-company' }
            : null,
    },
    $transaction: <T>(work: (tx: unknown) => Promise<T>) =>
      work({
        loanApplication,
        loan: {
          create: async ({
            data,
          }: {
            data: { applicationId: string; startsOn: Date; totalUsd: number };
          }) => loans.push(data),
        },
      }),
  };

  const asDriver = {
    apply: (body: object) =>
      request(app.getHttpServer())
        .post('/drivers/me/loan-applications')
        .set('X-Driver-Id', driverId)
        .send(body),
    latest: () =>
      request(app.getHttpServer())
        .get('/drivers/me/loan-applications/latest')
        .set('X-Driver-Id', driverId),
  };
  const asAdmin = (
    method: 'get' | 'post' | 'patch',
    path: string,
    body?: object,
  ) => {
    const req = request(app.getHttpServer())
      [method](`/loan-applications${path}`)
      .set('Authorization', `Bearer ${token}`);
    return body ? req.send(body) : req;
  };
  const applyForWego = async (): Promise<string> =>
    (await asDriver.apply({ vehicleId: 'wego' }).expect(201)).body.data.id;

  beforeEach(async () => {
    // 01:00 on 1 January 2027 in Phnom Penh.
    vi.setSystemTime('2026-12-31T18:00:00Z');
    applications = [];
    loans = [];
    clock = Date.now();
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
    it("applies for a vehicle's daily auto-loan with today's terms", async () => {
      const { body } = await asDriver.apply({ vehicleId: 'wego' }).expect(201);

      expect(body).toMatchObject({
        success: true,
        message: 'Application sent',
      });
      expect(body.data).toMatchObject({
        status: 'pending',
        vehicle: { id: 'wego', name: 'WEGO' },
        deposit: 780,
        dailyPayment: 3,
        termMonths: 36,
        rejection: null,
        reviewedAt: null,
      });

      const latest = await asDriver.latest().expect(200);
      expect(latest.body.data.id).toBe(body.data.id);
    });

    it("can't apply again while an application is waiting", async () => {
      await applyForWego();
      const { body } = await asDriver.apply({ vehicleId: 'wego' }).expect(409);
      expect(body.message).toBe(
        'You already have an application waiting for an answer',
      );
      expect(applications).toHaveLength(1);
    });

    it('is refused for a vehicle without a daily auto-loan', async () => {
      await asDriver.apply({ vehicleId: 'no_such_vehicle' }).expect(404);
    });

    it('is refused with a bad body', async () => {
      await asDriver.apply({}).expect(400);
      await asDriver.apply({ vehicleId: '' }).expect(400);
      await asDriver
        .apply({ vehicleId: 'wego', status: 'APPROVED' })
        .expect(400);
    });

    it('has no latest application before applying', async () => {
      await asDriver.latest().expect(404);
    });

    it('sees a rejection with its reason, then can apply again', async () => {
      const id = await applyForWego();
      await asAdmin('post', `/${id}/reject`, {
        code: 'DOCUMENT_EXPIRED',
        document: 'DRIVING_LICENCE',
        note: 'It expired on 31 Oct 2026.',
      }).expect(200);

      const { body } = await asDriver.latest().expect(200);
      expect(body.data.status).toBe('rejected');
      // The names the Flutter app uses.
      expect(body.data.rejection).toEqual({
        reason: 'documentExpired',
        document: 'drivingLicence',
        note: 'It expired on 31 Oct 2026.',
      });

      await asDriver.apply({ vehicleId: 'wego' }).expect(201);
    });
  });

  describe('staff', () => {
    it('must be signed in', async () => {
      const server = app.getHttpServer();
      await request(server).get('/loan-applications').expect(401);
      await request(server).get(`/loan-applications/${unknownId}`).expect(401);
      await request(server)
        .post(`/loan-applications/${unknownId}/approve`)
        .expect(401);
    });

    it('list applications, newest first, by status', async () => {
      const first = await applyForWego();
      await asAdmin('post', `/${first}/reject`, { code: 'NOT_ENOUGH_HISTORY' });
      const second = await applyForWego();

      const all = await asAdmin('get', '').expect(200);
      expect(all.body.data.map((a: { id: string }) => a.id)).toEqual([
        second,
        first,
      ]);
      expect(all.body.data[0]).toMatchObject({
        status: 'PENDING',
        driver: { id: driverId, name: 'Keo Sophea', phone: '012555111' },
        vehicle: { id: 'wego', name: 'WEGO' },
        dailyPayment: 3,
      });

      const pending = await asAdmin('get', '?status=PENDING').expect(200);
      expect(pending.body.data.map((a: { id: string }) => a.id)).toEqual([
        second,
      ]);
      await asAdmin('get', '?status=MAYBE').expect(400);
    });

    it("see the driver's earnings and Grab documents", async () => {
      const id = await applyForWego();

      const { body } = await asAdmin('get', `/${id}`).expect(200);
      expect(body.data).toMatchObject({
        status: 'PENDING',
        driver: { name: 'Keo Sophea', rating: 4.7, earningsPerDay: 11 },
        // $3 of $11 a day.
        sharePercent: 27,
        keepPerDay: 8,
        affordableSharePercent: 25,
        reviewedBy: null,
      });
      expect(body.data.documents).toEqual([
        {
          type: 'NATIONAL_ID',
          number: '030405060',
          expiresOn: '2032-01-27',
          expired: false,
          verifiedByGrab: true,
        },
        {
          type: 'DRIVING_LICENCE',
          number: 'PP-331845',
          expiresOn: '2026-10-31',
          expired: true,
          verifiedByGrab: true,
        },
        {
          type: 'VEHICLE_REGISTRATION',
          number: 'PP 3EF-1122',
          expiresOn: null,
          expired: false,
          verifiedByGrab: false,
        },
      ]);
    });

    it('approve a pending application once', async () => {
      const id = await applyForWego();

      const { body } = await asAdmin('post', `/${id}/approve`, pickup).expect(
        200,
      );
      expect(body.data).toMatchObject({
        status: 'APPROVED',
        reviewedBy: 'Admin',
        rejection: null,
      });
      expect(body.data.reviewedAt).toEqual(expect.any(String));

      expect(body.data.pickup).toEqual({ on: '2027-01-05', showroom });
      expect(body.data.pickedUpOn).toBeNull();
      // The loan starts only once the vehicle is picked up.
      expect(loans).toEqual([]);

      await asAdmin('post', `/${id}/approve`, pickup).expect(409);
      await asAdmin('post', `/${id}/reject`, {
        code: 'PAYMENT_TOO_HIGH',
      }).expect(409);
      expect((await asDriver.latest()).body.data.status).toBe('approved');
    });

    it("need a pickup day from today and one of the partner's showrooms", async () => {
      const id = await applyForWego();
      const approve = (body: object) =>
        asAdmin('post', `/${id}/approve`, body).expect(400);

      await approve({});
      await approve({ ...pickup, pickupOn: '2026-12-31' });
      await approve({ ...pickup, pickupOn: '5 Jan' });
      await approve({ ...pickup, showroomId: otherShowroomId });
      expect(applications[0].status).toBe('PENDING');
    });

    it('change the pickup until it happens', async () => {
      const id = await applyForWego();
      await asAdmin('patch', `/${id}/pickup`, pickup).expect(409);
      await asAdmin('post', `/${id}/approve`, pickup).expect(200);

      const { body } = await asAdmin('patch', `/${id}/pickup`, {
        ...pickup,
        pickupOn: '2027-01-08',
      }).expect(200);
      expect(body.data.pickup.on).toBe('2027-01-08');
      expect((await asDriver.latest()).body.data.pickup).toEqual({
        on: '2027-01-08',
        showroom,
      });
    });

    it('mark the vehicle picked up, which starts the loan the next day', async () => {
      const id = await applyForWego();
      await asAdmin('post', `/${id}/picked-up`, {
        pickedUpOn: '2027-01-01',
      }).expect(409);
      await asAdmin('post', `/${id}/approve`, pickup).expect(200);

      await asAdmin('post', `/${id}/picked-up`, {
        pickedUpOn: '2027-01-02',
      }).expect(400);
      await asAdmin('post', `/${id}/picked-up`, {
        pickedUpOn: '2026-12-30',
      }).expect(400);

      const { body } = await asAdmin('post', `/${id}/picked-up`, {
        pickedUpOn: '2027-01-01',
      }).expect(200);
      expect(body.data.pickedUpOn).toBe('2027-01-01');
      // $3 × 36 months of 30 days, from the day after the pickup.
      expect(loans).toEqual([
        expect.objectContaining({
          applicationId: id,
          startsOn: new Date('2027-01-02T00:00:00Z'),
          totalUsd: 3240,
        }),
      ]);

      await asAdmin('post', `/${id}/picked-up`, {
        pickedUpOn: '2027-01-01',
      }).expect(409);
      await asAdmin('patch', `/${id}/pickup`, pickup).expect(409);
    });

    it('stop the driver applying again once approved', async () => {
      const id = await applyForWego();
      await asAdmin('post', `/${id}/approve`, pickup).expect(200);

      const { body } = await asDriver.apply({ vehicleId: 'wego' }).expect(409);
      expect(body.message).toBe('You already have an approved daily auto-loan');
      expect(applications).toHaveLength(1);
    });

    it('reject only with a reason the app knows', async () => {
      const id = await applyForWego();
      const reject = (body: object) =>
        asAdmin('post', `/${id}/reject`, body).expect(400);

      await reject({});
      await reject({ code: 'TOO_RICH' });
      await reject({ reason: 'Free text' });
      expect(applications[0].status).toBe('PENDING');
    });

    it('need the document for a document reason, and only then', async () => {
      const id = await applyForWego();
      const reject = (body: object) => asAdmin('post', `/${id}/reject`, body);

      expect(
        (await reject({ code: 'DOCUMENT_EXPIRED' }).expect(400)).body.message,
      ).toBe('Choose the document this reason is about');
      await reject({ code: 'DOCUMENT_EXPIRED', document: 'PASSPORT' }).expect(
        400,
      );
      await reject({
        code: 'PAYMENT_TOO_HIGH',
        document: 'NATIONAL_ID',
      }).expect(400);
      expect(applications[0].status).toBe('PENDING');

      const { body } = await reject({
        code: 'DOCUMENT_NOT_VERIFIED',
        document: 'VEHICLE_REGISTRATION',
      }).expect(200);
      expect(body.data).toMatchObject({
        status: 'REJECTED',
        rejection: {
          code: 'DOCUMENT_NOT_VERIFIED',
          document: 'VEHICLE_REGISTRATION',
          note: null,
        },
      });
    });

    it('need a note to explain OTHER, and keep it trimmed', async () => {
      const id = await applyForWego();
      const reject = (body: object) => asAdmin('post', `/${id}/reject`, body);

      expect((await reject({ code: 'OTHER' }).expect(400)).body.message).toBe(
        'Add a note to explain the reason',
      );
      await reject({ code: 'OTHER', note: '   ' }).expect(400);
      await reject({ code: 'OTHER', note: 'x'.repeat(501) }).expect(400);

      const { body } = await reject({
        code: 'OTHER',
        note: '  Please visit the Grab office first.  ',
      }).expect(200);
      expect(body.data.rejection).toEqual({
        code: 'OTHER',
        document: null,
        note: 'Please visit the Grab office first.',
      });
    });

    it('get 404 for an unknown application and 400 for a bad ID', async () => {
      await asAdmin('get', `/${unknownId}`).expect(404);
      await asAdmin('post', `/${unknownId}/approve`, pickup).expect(404);
      await asAdmin('get', '/not-a-uuid').expect(400);
    });
  });
});
