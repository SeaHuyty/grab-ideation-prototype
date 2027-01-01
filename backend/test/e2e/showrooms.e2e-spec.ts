import { randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { TokenService } from '@nestjs/authentication';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PrismaService } from '../../src/core/database/prisma.service.js';
import { AdminRole, Prisma } from '../../src/generated/prisma/client.js';

const adminId = 'b3b1c9a4-6c0e-4a55-9c1d-2f1f6b1f0a11';
const companyId = '5a0c7e10-3b1d-4c52-8f01-6d2e9b7a1001';
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

type Showroom = {
  id: string;
  companyId: string;
  name: string;
  address: string;
};

const notFound = () =>
  new Prisma.PrismaClientKnownRequestError('Not found', {
    code: 'P2025',
    clientVersion: 'test',
  });

describe('Showrooms (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;
  let showrooms: Showroom[];
  /** Showrooms an application collects from. */
  let inUse: Set<string>;

  const view = ({ id, name, address }: Showroom) => ({ id, name, address });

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
    partnerCompany: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === companyId ? { id: companyId } : null,
    },
    showroom: {
      create: async ({ data }: { data: Omit<Showroom, 'id'> }) => {
        const row = { id: randomUUID(), ...data };
        showrooms.push(row);
        return view(row);
      },
      update: async ({
        where,
        data,
      }: {
        where: { id: string };
        data: Partial<Showroom>;
      }) => {
        const row = showrooms.find((s) => s.id === where.id);
        if (!row) throw notFound();
        Object.assign(row, data);
        return view(row);
      },
      delete: async ({ where }: { where: { id: string } }) => {
        const row = showrooms.find((s) => s.id === where.id);
        if (!row) throw notFound();
        if (inUse.has(row.id)) {
          throw new Prisma.PrismaClientKnownRequestError('Foreign key', {
            code: 'P2003',
            clientVersion: 'test',
          });
        }
        showrooms = showrooms.filter((s) => s !== row);
      },
    },
  };

  const send = (
    method: 'post' | 'patch' | 'delete',
    path: string,
    body?: object,
  ) => {
    const req = request(app.getHttpServer())
      [method](path)
      .set('Authorization', `Bearer ${token}`);
    return body ? req.send(body) : req;
  };
  const wego = {
    name: '  WEGO shop, Toul Kork ',
    address: 'St. 289, Phnom Penh',
  };

  beforeEach(async () => {
    showrooms = [];
    inUse = new Set();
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

  afterEach(() => app.close());

  it('must be signed in', async () => {
    await request(app.getHttpServer())
      .post(`/partner-companies/${companyId}/showrooms`)
      .send(wego)
      .expect(401);
  });

  it('adds a showroom to a company, trimmed', async () => {
    const { body } = await send(
      'post',
      `/partner-companies/${companyId}/showrooms`,
      wego,
    ).expect(201);

    expect(body.data).toEqual({
      id: expect.any(String),
      name: 'WEGO shop, Toul Kork',
      address: 'St. 289, Phnom Penh',
    });
    expect(showrooms[0].companyId).toBe(companyId);
  });

  it('refuses a missing name or address, and an unknown company', async () => {
    const path = `/partner-companies/${companyId}/showrooms`;
    await send('post', path, { address: 'x' }).expect(400);
    await send('post', path, { name: 'x', address: '   ' }).expect(400);
    await send(
      'post',
      `/partner-companies/${unknownId}/showrooms`,
      wego,
    ).expect(404);
  });

  it('edits a showroom', async () => {
    const { body } = await send(
      'post',
      `/partner-companies/${companyId}/showrooms`,
      wego,
    );
    const edited = await send('patch', `/showrooms/${body.data.id}`, {
      name: 'WEGO shop, Sen Sok',
      address: 'Russian Blvd',
    }).expect(200);

    expect(edited.body.data.name).toBe('WEGO shop, Sen Sok');
    await send('patch', `/showrooms/${unknownId}`, wego).expect(404);
  });

  it('removes a showroom no application uses', async () => {
    const { body } = await send(
      'post',
      `/partner-companies/${companyId}/showrooms`,
      wego,
    );
    const id = body.data.id as string;

    inUse.add(id);
    const refused = await send('delete', `/showrooms/${id}`).expect(409);
    expect(refused.body.message).toBe(
      'A loan application uses this showroom for its pickup',
    );

    inUse.clear();
    await send('delete', `/showrooms/${id}`).expect(204);
    expect(showrooms).toEqual([]);
    await send('delete', `/showrooms/${id}`).expect(404);
  });
});
