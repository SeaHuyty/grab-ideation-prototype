import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PrismaService } from '../../src/core/database/prisma.service.js';
import {
  type Driver,
  FuelType,
  VehicleType,
} from '../../src/generated/prisma/client.js';

const driverId = '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60';
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

// Decimal columns come back as Prisma decimals; anything with toString() works.
const decimal = (value: string) => ({ toString: () => value });

const seededDriver = (): Driver =>
  ({
    id: driverId,
    phone: '012345678',
    name: 'Sok Dara',
    khmerName: 'សុខ ដារ៉ា',
    rating: decimal('4.85'),
    isOnline: false,
    vehicleModel: 'TVS',
    vehicleType: VehicleType.TUK_TUK,
    fuelType: FuelType.PETROL,
    kmPerDay: 90,
    fuelSpendPerDay: decimal('6.00'),
    earningsPerDay: decimal('22.00'),
    switchSaveConsentAt: null,
    createdAt: new Date(),
    updatedAt: new Date(),
  }) as unknown as Driver;

describe('Drivers (e2e)', () => {
  let app: INestApplication<App>;
  let rows: Driver[];

  const findUnique = ({ where }: { where: { id: string } }) =>
    Promise.resolve(rows.find((row) => row.id === where.id) ?? null);
  const update = ({
    where,
    data,
  }: {
    where: { id: string };
    data: Partial<Driver>;
  }) => {
    const row = rows.find((r) => r.id === where.id)!;
    Object.assign(row, data);
    return Promise.resolve({ ...row });
  };

  const get = (path: string, id: string | null = driverId) => {
    const req = request(app.getHttpServer()).get(`/drivers/me/${path}`);
    return id === null ? req : req.set('X-Driver-Id', id);
  };
  const consent = () =>
    request(app.getHttpServer())
      .post('/drivers/me/consents/switch-save')
      .set('X-Driver-Id', driverId);

  beforeEach(async () => {
    rows = [seededDriver()];
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PrismaService)
      .useValue({ driver: { findUnique, update } })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  afterEach(() => app.close());

  it('returns the home summary', async () => {
    const { body } = await get('home').expect(200);
    expect(body).toEqual({
      success: true,
      message: 'Home retrieved successfully',
      data: { rating: 4.85, isOnline: false },
    });
  });

  it('returns the Grab info in the names the app uses', async () => {
    const { body } = await get('grab-info').expect(200);
    expect(body.data).toEqual({
      name: 'Sok Dara',
      khmerName: 'សុខ ដារ៉ា',
      vehicleModel: 'TVS',
      vehicleType: 'tukTuk',
      fuelType: 'petrol',
      kmPerDay: 90,
      fuelSpendPerDay: 6,
      earningsPerDay: 22,
    });
  });

  describe('X-Driver-Id', () => {
    it('is required', async () => {
      await get('home', null).expect(401);
    });

    it('must be a UUID', async () => {
      await get('home', 'not-a-uuid').expect(400);
    });

    it('must name a driver who exists', async () => {
      await get('home', unknownId).expect(404);
    });
  });

  describe('savings estimate', () => {
    it('is refused until the driver consents', async () => {
      const { body } = await get('savings-estimate').expect(403);
      expect(body.message).toBe(
        'Allow Switch & Save to use your Grab info first',
      );
    });

    it('is returned after consent', async () => {
      await consent().expect(200);

      const { body } = await get('savings-estimate').expect(200);
      expect(body.data).toEqual({
        vehicleType: 'tukTuk',
        fuelType: 'petrol',
        kmPerDay: 90,
        earnedPerDay: 22,
        fuelPerDay: 6,
        chargingPerDay: 1.5,
      });
    });

    it('is a conflict for a driver who already has an EV', async () => {
      rows[0].fuelType = FuelType.ELECTRIC;
      await consent().expect(200);

      const { body } = await get('savings-estimate').expect(409);
      expect(body.message).toBe('You already drive an EV');
    });
  });

  it('keeps the first consent time when consenting again', async () => {
    const first = await consent().expect(200);
    const second = await consent().expect(200);

    expect(first.body.data.consentedAt).toEqual(expect.any(String));
    expect(second.body.data.consentedAt).toBe(first.body.data.consentedAt);
  });

  describe('PATCH status', () => {
    const setStatus = (body: object) =>
      request(app.getHttpServer())
        .patch('/drivers/me/status')
        .set('X-Driver-Id', driverId)
        .send(body);

    it('goes online and offline', async () => {
      const { body } = await setStatus({ isOnline: true }).expect(200);
      expect(body.data).toEqual({ isOnline: true });
      expect(rows[0].isOnline).toBe(true);

      await setStatus({ isOnline: false }).expect(200);
      expect(rows[0].isOnline).toBe(false);
    });

    it('rejects a bad body', async () => {
      await setStatus({ isOnline: 'yes' }).expect(400);
      await setStatus({}).expect(400);
      await setStatus({ isOnline: true, rating: 5 }).expect(400);
    });
  });

  it('does not let a driver ID open admin routes', async () => {
    await request(app.getHttpServer())
      .get('/auth/me')
      .set('X-Driver-Id', driverId)
      .expect(401);
  });
});
