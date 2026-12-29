import { randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { TokenService } from '@nestjs/authentication';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PrismaService } from '../../src/core/database/prisma.service.js';
import {
  AdminRole,
  type PartnerCompany,
  Prisma,
  type Vehicle,
} from '../../src/generated/prisma/client.js';

const adminId = 'b3b1c9a4-6c0e-4a55-9c1d-2f1f6b1f0a11';
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

const prismaError = (code: string) =>
  new Prisma.PrismaClientKnownRequestError('Failed', {
    code,
    clientVersion: 'test',
  });
const decimal = (value: unknown) =>
  value === null || value === undefined
    ? null
    : new Prisma.Decimal(value as number);
const byNameKey = (a: { nameKey: string }, b: { nameKey: string }) =>
  a.nameKey < b.nameKey ? -1 : 1;
const defined = (data: object) =>
  Object.fromEntries(
    Object.entries(data).filter(([, value]) => value !== undefined),
  );

describe('Partner companies (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;
  let role: AdminRole;
  let companies: PartnerCompany[];
  let vehicles: Vehicle[];

  type Select = Record<string, unknown>;
  const pick = (row: object, select: Select) =>
    Object.fromEntries(Object.entries(row).filter(([key]) => select[key]));
  const pickCompany = (row: PartnerCompany, select: Select) => ({
    ...pick(row, select),
    vehicles: vehicles
      .filter((v) => v.companyId === row.id)
      .sort(byNameKey)
      .map((v) => pick(v, (select.vehicles as { select: Select }).select)),
  });
  // The unique rules of the database.
  const checkCompany = (row: PartnerCompany) => {
    if (companies.some((c) => c.id !== row.id && c.nameKey === row.nameKey)) {
      throw prismaError('P2002');
    }
  };
  const checkVehicle = (row: Vehicle) => {
    const clash = vehicles.some(
      (v) =>
        v.id !== row.id &&
        (v.code === row.code ||
          (v.companyId === row.companyId && v.nameKey === row.nameKey)),
    );
    if (clash) throw prismaError('P2002');
  };
  const timestamps = () => ({ createdAt: new Date(), updatedAt: new Date() });

  const prisma = {
    admin: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === adminId
          ? { id: adminId, email: 'admin@example.com', name: 'Admin', role }
          : null,
    },
    partnerCompany: {
      findMany: async ({ select }: { select: Select }) =>
        [...companies].sort(byNameKey).map((row) => pickCompany(row, select)),
      findUnique: async ({ where }: { where: { id: string } }) =>
        companies.find((c) => c.id === where.id) ?? null,
      create: async ({
        data,
        select,
      }: {
        data: Pick<PartnerCompany, 'name' | 'nameKey'>;
        select: Select;
      }) => {
        const row = { id: randomUUID(), ...timestamps(), ...data };
        checkCompany(row);
        companies.push(row);
        return pickCompany(row, select);
      },
      update: async ({
        where,
        data,
        select,
      }: {
        where: { id: string };
        data: Partial<PartnerCompany>;
        select: Select;
      }) => {
        const row = companies.find((c) => c.id === where.id);
        if (!row) throw prismaError('P2025');
        checkCompany({ ...row, ...data });
        Object.assign(row, data);
        return pickCompany(row, select);
      },
    },
    vehicle: {
      findMany: async ({
        where,
      }: {
        where?: { code: { startsWith: string } };
      }) =>
        vehicles
          .filter((v) => v.code.startsWith(where?.code.startsWith ?? ''))
          .sort(byNameKey)
          .map((v) => ({
            ...v,
            company: companies.find((c) => c.id === v.companyId),
          })),
      findUnique: async ({
        where,
      }: {
        where: {
          id?: string;
          companyId_nameKey?: { companyId: string; nameKey: string };
        };
      }) => {
        const name = where.companyId_nameKey;
        const row = vehicles.find((v) =>
          name
            ? v.companyId === name.companyId && v.nameKey === name.nameKey
            : v.id === where.id,
        );
        return row ? { ...row } : null;
      },
      create: async ({ data, select }: { data: Vehicle; select: Select }) => {
        const row = {
          ...timestamps(),
          homeChargeHours: null,
          fastChargeMinutes: null,
          ...defined(data),
          id: randomUUID(),
          priceUsd: decimal(data.priceUsd),
          batteryKwh: decimal(data.batteryKwh),
          discountUsd: decimal(data.discountUsd),
          discountEndsOn: data.discountEndsOn ?? null,
        } as Vehicle;
        checkVehicle(row);
        vehicles.push(row);
        return pick(row, select);
      },
      update: async ({
        where,
        data,
        select,
      }: {
        where: { id: string; updatedAt: Date };
        data: Partial<Vehicle>;
        select: Select;
      }) => {
        const row = vehicles.find(
          (v) =>
            v.id === where.id && +v.updatedAt === where.updatedAt.getTime(),
        );
        if (!row) throw prismaError('P2025');
        const changes: Record<string, unknown> = defined(data);
        for (const key of ['priceUsd', 'batteryKwh', 'discountUsd']) {
          if (key in changes) changes[key] = decimal(changes[key]);
        }
        checkVehicle({ ...row, ...changes });
        Object.assign(row, changes, {
          updatedAt: new Date(+row.updatedAt + 1),
        });
        return pick(row, select);
      },
    },
  };

  const send = (method: 'get' | 'post' | 'patch', path: string, body = {}) => {
    const req = request(app.getHttpServer())
      [method](path)
      .set('Authorization', `Bearer ${token}`);
    return method === 'get' ? req : req.send(body);
  };
  const addCompany = async (name: string): Promise<string> =>
    (await send('post', '/partner-companies', { name }).expect(201)).body.data
      .id;

  const m6 = { name: 'BYD M6', type: 'CAR', priceUsd: 32900, rangeKm: 530 };
  const discount = { discountUsd: 500.5, discountEndsOn: '2027-01-31' };
  const addVehicle = async (companyId: string, change: object = {}) =>
    (
      await send('post', `/partner-companies/${companyId}/vehicles`, {
        ...m6,
        ...change,
      }).expect(201)
    ).body.data;

  beforeEach(async () => {
    // 01:00 on 27 December in Phnom Penh.
    vi.setSystemTime('2026-12-26T18:00:00Z');
    role = AdminRole.ADMIN;
    companies = [];
    vehicles = [];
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

  describe('access', () => {
    it('refuses every route without a token', async () => {
      const server = app.getHttpServer();
      const path = '/partner-companies';
      await request(server).get(path).expect(401);
      await request(server).post(path).expect(401);
      await request(server).patch(`${path}/${unknownId}`).expect(401);
      await request(server).post(`${path}/${unknownId}/vehicles`).expect(401);
      await request(server).patch(`/vehicles/${unknownId}`).expect(401);
    });

    it.each([AdminRole.ADMIN, AdminRole.SUPER_ADMIN])(
      'lets %s use every route',
      async (staffRole) => {
        role = staffRole;
        const companyId = await addCompany('BYD');
        const { id } = await addVehicle(companyId);
        await send('get', '/partner-companies').expect(200);
        await send('patch', `/partner-companies/${companyId}`, {
          name: 'BYD Auto',
        }).expect(200);
        await send('patch', `/vehicles/${id}`, { rangeKm: 500 }).expect(200);
      },
    );
  });

  describe('for drivers', () => {
    const getVehicles = () =>
      request(app.getHttpServer()).get('/drivers/vehicles');

    it('lists every vehicle by name, without a token', async () => {
      const wego = await addCompany('WEGO');
      const byd = await addCompany('BYD');
      await addVehicle(wego, {
        name: 'WEGO',
        type: 'TUK_TUK',
        priceUsd: 3900.5,
        rangeKm: 120,
        homeChargeHours: 5,
      });
      await addVehicle(byd, {
        ...discount,
        batteryKwh: 71.8,
        homeChargeHours: 10,
        fastChargeMinutes: 35,
      });
      await addVehicle(wego, { name: 'Moto', type: 'MOTORBIKE' });

      const { body } = await getVehicles().expect(200);
      expect(body).toEqual({
        success: true,
        message: 'Vehicles retrieved successfully',
        data: [
          {
            code: 'byd_m6',
            name: 'BYD M6',
            companyName: 'BYD',
            type: 'car',
            priceUsd: 32900,
            rangeKm: 530,
            batteryKwh: 71.8,
            homeChargeHours: 10,
            fastChargeMinutes: 35,
          },
          {
            code: 'moto',
            name: 'Moto',
            companyName: 'WEGO',
            type: 'motorbike',
            priceUsd: 32900,
            rangeKm: 530,
            batteryKwh: null,
            homeChargeHours: null,
            fastChargeMinutes: null,
          },
          {
            code: 'wego',
            name: 'WEGO',
            companyName: 'WEGO',
            type: 'tukTuk',
            priceUsd: 3900.5,
            rangeKm: 120,
            batteryKwh: null,
            homeChargeHours: 5,
            fastChargeMinutes: null,
          },
        ],
      });
    });

    it('shows edits by staff and keeps the code', async () => {
      const companyId = await addCompany('BYD');
      const { id } = await addVehicle(companyId);
      await send('patch', `/vehicles/${id}`, {
        name: 'BYD M6 Pro',
        priceUsd: 30000,
      }).expect(200);
      await send('patch', `/partner-companies/${companyId}`, {
        name: 'BYD Auto',
      }).expect(200);

      const { body } = await getVehicles().expect(200);
      expect(body.data).toMatchObject([
        {
          code: 'byd_m6',
          name: 'BYD M6 Pro',
          companyName: 'BYD Auto',
          priceUsd: 30000,
        },
      ]);
    });

    it('returns an empty list when there are no vehicles', async () => {
      const { body } = await getVehicles().expect(200);
      expect(body.data).toEqual([]);
    });

    it('can be read from any website', async () => {
      await getVehicles()
        .set('Origin', 'http://localhost:51234')
        .expect(200)
        .expect('Access-Control-Allow-Origin', '*');
    });

    it('is read-only', async () => {
      const server = app.getHttpServer();
      await request(server).post('/drivers/vehicles').expect(404);
      await request(server).patch('/drivers/vehicles').expect(404);
      await request(server).delete('/drivers/vehicles').expect(404);
    });
  });

  describe('companies', () => {
    it('lists companies and their vehicles by name', async () => {
      const wego = await addCompany('WEGO');
      const byd = await addCompany('BYD');
      await addCompany('bajaj');
      await addVehicle(byd, { name: 'BYD Seal' });
      await addVehicle(byd, { ...discount, batteryKwh: 71.8 });
      await addVehicle(wego, { name: 'WEGO' });

      const { body } = await send('get', '/partner-companies').expect(200);
      expect(body).toMatchObject({
        success: true,
        message: 'Partner companies retrieved successfully',
      });
      expect(
        body.data.map((c: { name: string; vehicles: { name: string }[] }) => [
          c.name,
          c.vehicles.map((v) => v.name),
        ]),
      ).toEqual([
        ['bajaj', []],
        ['BYD', ['BYD M6', 'BYD Seal']],
        ['WEGO', ['WEGO']],
      ]);
      expect(body.data[1].vehicles[0]).toEqual({
        id: expect.any(String),
        code: 'byd_m6',
        companyId: byd,
        ...m6,
        ...discount,
        batteryKwh: 71.8,
        homeChargeHours: null,
        fastChargeMinutes: null,
        createdAt: expect.any(String),
        updatedAt: expect.any(String),
      });
    });

    it('adds a company with a clean name', async () => {
      const { body } = await send('post', '/partner-companies', {
        name: '  GAC   Aion ',
      }).expect(201);
      expect(body).toEqual({
        success: true,
        message: 'Partner company created successfully',
        data: {
          id: expect.any(String),
          name: 'GAC Aion',
          createdAt: expect.any(String),
          updatedAt: expect.any(String),
          vehicles: [],
        },
      });
    });

    it('renames a company, also when only the case changes', async () => {
      const id = await addCompany('Byd');
      const { body } = await send('patch', `/partner-companies/${id}`, {
        name: 'BYD',
      }).expect(200);
      expect(body.data).toMatchObject({ id, name: 'BYD' });
    });

    it('refuses a used name, ignoring case and extra spaces', async () => {
      await addCompany('GAC Aion');
      const id = await addCompany('BYD');
      const name = ' gac   AION ';

      const { body } = await send('post', '/partner-companies', {
        name,
      }).expect(409);
      expect(body.message).toBe(
        'A partner company with this name already exists',
      );
      await send('patch', `/partner-companies/${id}`, { name }).expect(409);
      expect(companies).toHaveLength(2);
    });

    it('rejects a bad body', async () => {
      const id = await addCompany('BYD');
      for (const body of [
        {},
        { name: null },
        { name: '   ' },
        { name: 5 },
        { name: 'x'.repeat(101) },
        { name: 'WEGO', id: unknownId },
      ]) {
        await send('post', '/partner-companies', body).expect(400);
        await send('patch', `/partner-companies/${id}`, body).expect(400);
      }
    });

    it('answers 404 for an unknown ID and 400 for a malformed one', async () => {
      const name = 'BYD';
      await send('patch', `/partner-companies/${unknownId}`, { name }).expect(
        404,
      );
      await send('patch', '/partner-companies/nope', { name }).expect(400);
    });
  });

  describe('vehicles', () => {
    let companyId: string;

    beforeEach(async () => {
      companyId = await addCompany('BYD');
    });

    const post = (change: object) =>
      send('post', `/partner-companies/${companyId}/vehicles`, {
        ...m6,
        ...change,
      });
    const patch = (id: string, body: object) =>
      send('patch', `/vehicles/${id}`, body);

    it('numbers a code that is taken', async () => {
      const other = await addCompany('Other');
      expect((await addVehicle(companyId)).code).toBe('byd_m6');
      expect((await addVehicle(other)).code).toBe('byd_m6_2');
      expect((await addVehicle(other, { name: 'BYD-M6' })).code).toBe(
        'byd_m6_3',
      );
    });

    it('tries another code when a request takes it first', async () => {
      const other = await addCompany('Other');
      await addVehicle(other);
      const findMany = vi
        .spyOn(prisma.vehicle, 'findMany')
        .mockResolvedValueOnce([]);
      expect((await addVehicle(companyId)).code).toBe('byd_m6_2');
      expect(findMany).toHaveBeenCalledTimes(2);
      findMany.mockRestore();
    });

    it('edits only the fields sent and keeps the code', async () => {
      const { id } = await addVehicle(companyId, {
        batteryKwh: 71.8,
        homeChargeHours: 10,
      });
      const { body } = await patch(id, {
        name: 'BYD M6 Pro',
        priceUsd: 30000.25,
        batteryKwh: null,
      }).expect(200);
      expect(body).toMatchObject({
        success: true,
        message: 'Vehicle updated successfully',
        data: {
          code: 'byd_m6',
          name: 'BYD M6 Pro',
          priceUsd: 30000.25,
          rangeKm: 530,
          batteryKwh: null,
          homeChargeHours: 10,
        },
      });
    });

    it('does not let the code or the company be chosen', async () => {
      const { id } = await addVehicle(companyId);
      await post({ name: 'Other', code: 'mine' }).expect(400);
      await patch(id, { code: 'mine' }).expect(400);
      await patch(id, { companyId: unknownId }).expect(400);
    });

    it('refuses a name the company already uses, but not another one', async () => {
      await addVehicle(companyId);
      const { id } = await addVehicle(companyId, { name: 'BYD Seal' });

      const { body } = await post({ name: ' byd  m6 ' }).expect(409);
      expect(body.message).toBe(
        'This company already has a vehicle with this name',
      );
      await patch(id, { name: 'byd m6' }).expect(409);
      await patch(id, { name: 'BYD SEAL' }).expect(200);
      await addVehicle(await addCompany('Other'));
    });

    it.each([
      ['name', [null, '', 5]],
      ['type', [null, 'BOAT']],
      ['priceUsd', [null, 0, -1, '100', 1.005, 1e-7, 1e9]],
      ['rangeKm', [null, 0, -1, 1.5, 1e10]],
      ['batteryKwh', [0, -1, '7', 1e-7, 1e5]],
      ['homeChargeHours', [0, -1, 1.5]],
      ['fastChargeMinutes', [0, -1, 1.5]],
      ['discountEndsOn', ['soon', '2027-02-30', '2027-01-31T00:00:00Z', 5]],
      ['discountUsd', [0, -1, '5']],
    ])('rejects a bad %s', async (field, values) => {
      const { id } = await addVehicle(companyId, discount);
      for (const value of values) {
        const body = { ...discount, [field]: value };
        const created = await post({ name: 'New', ...body }).expect(400);
        expect(created.body.message.join()).toContain(field);
        await patch(id, body).expect(400);
      }
      expect(vehicles).toHaveLength(1);
    });

    it('needs the name, type, price and range', async () => {
      const { body } = await send(
        'post',
        `/partner-companies/${companyId}/vehicles`,
      ).expect(400);
      for (const field of ['name', 'type', 'priceUsd', 'rangeKm']) {
        expect(body.message.join()).toContain(field);
      }
    });

    it('answers 404 for an unknown ID and 400 for a malformed one', async () => {
      await send('post', `/partner-companies/${unknownId}/vehicles`, m6).expect(
        404,
      );
      await patch(unknownId, { rangeKm: 5 }).expect(404);
      await send('post', '/partner-companies/nope/vehicles', m6).expect(400);
      await patch('nope', { rangeKm: 5 }).expect(400);
    });

    it('refuses an edit based on values that just changed', async () => {
      const { id } = await addVehicle(companyId);
      const { findUnique } = prisma.vehicle;
      const spy = vi
        .spyOn(prisma.vehicle, 'findUnique')
        .mockImplementationOnce(async (args) => {
          const row = await findUnique(args);
          vehicles[0].updatedAt = new Date(+vehicles[0].updatedAt + 1);
          return row;
        });
      await patch(id, { priceUsd: 100 }).expect(409);
      spy.mockRestore();
      expect(Number(vehicles[0].priceUsd)).toBe(m6.priceUsd);
    });

    describe('discount', () => {
      const { discountUsd, discountEndsOn } = discount;

      it('needs both the amount and the end date', async () => {
        const { body } = await post({ discountUsd }).expect(400);
        expect(body.message).toBe(
          'discountUsd and discountEndsOn must be set or removed together',
        );
        await post({ discountEndsOn }).expect(400);

        const { id } = await addVehicle(companyId);
        await patch(id, { discountUsd }).expect(400);
        await patch(id, { discountEndsOn }).expect(400);
        await patch(id, discount).expect(200);
        await patch(id, { discountUsd: null }).expect(400);
        await patch(id, { discountEndsOn: null }).expect(400);
        await patch(id, { discountUsd: 600 }).expect(200);
      });

      it('is removed by sending null for both', async () => {
        const { id } = await addVehicle(companyId, discount);
        const none = { discountUsd: null, discountEndsOn: null };
        const { body } = await patch(id, none).expect(200);
        expect(body.data).toMatchObject(none);
      });

      it('must be lower than the price, whichever is edited', async () => {
        const message = 'discountUsd must be lower than priceUsd';
        const equal = { ...discount, discountUsd: m6.priceUsd };
        expect((await post(equal).expect(400)).body.message).toBe(message);

        const { id } = await addVehicle(companyId, discount);
        await patch(id, { discountUsd: m6.priceUsd }).expect(400);
        const { body } = await patch(id, { priceUsd: discountUsd }).expect(400);
        expect(body.message).toBe(message);
        await patch(id, { priceUsd: 501 }).expect(200);
      });

      it('cannot end before today in Phnom Penh', async () => {
        // Still 26 December in UTC.
        const yesterday = { ...discount, discountEndsOn: '2026-12-26' };
        const today = { ...discount, discountEndsOn: '2026-12-27' };
        const { body } = await post(yesterday).expect(400);
        expect(body.message).toBe('discountEndsOn cannot be in the past');

        const { id } = await addVehicle(companyId, today);
        await patch(id, yesterday).expect(400);
      });

      it('does not block other edits after it has ended', async () => {
        const { id } = await addVehicle(companyId, discount);
        vehicles[0].discountEndsOn = new Date('2026-12-01');

        await patch(id, { rangeKm: 500 }).expect(200);
        await patch(id, { ...discount, discountEndsOn: '2026-12-01' }).expect(
          200,
        );
        await patch(id, { discountEndsOn: '2026-12-02' }).expect(400);
      });
    });
  });
});
