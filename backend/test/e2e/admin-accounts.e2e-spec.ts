import { randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { PasswordHasher } from '@nestjs/authentication';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from '../../src/app.module.js';
import { configureApp } from '../../src/app.setup.js';
import { PrismaService } from '../../src/core/database/prisma.service.js';
import { AdminRole, Prisma } from '../../src/generated/prisma/client.js';

type Row = {
  id: string;
  email: string;
  name: string;
  passwordHash: string;
  role: AdminRole;
};
type Select = Partial<Record<keyof Row, boolean>>;
type FindArgs = {
  where: { id?: string; email?: string };
  select: Select;
};

const email = 'admin@example.com';
const password = 'correct horse battery';

describe('Admin accounts (e2e)', () => {
  let app: INestApplication<App>;
  let rows: Row[];

  // Honours `select` like Prisma does, so a leaked password hash would show.
  const pick = (row: Row, select: Select) =>
    Object.fromEntries(
      Object.entries(row).filter(([key]) => select[key as keyof Row]),
    );
  const findUnique = ({ where, select }: FindArgs) => {
    const row = rows.find((r) => r.id === where.id || r.email === where.email);
    return Promise.resolve(row ? pick(row, select) : null);
  };
  const create = ({
    data,
    select,
  }: {
    data: Omit<Row, 'id'>;
    select: Select;
  }) => {
    if (rows.some((r) => r.email === data.email)) {
      return Promise.reject(
        new Prisma.PrismaClientKnownRequestError('Unique constraint failed', {
          code: 'P2002',
          clientVersion: 'test',
        }),
      );
    }
    const row = { id: randomUUID(), ...data };
    rows.push(row);
    return Promise.resolve(pick(row, select));
  };

  const login = (body: object) =>
    request(app.getHttpServer()).post('/auth/login').send(body);
  const me = (token: string) =>
    request(app.getHttpServer())
      .get('/auth/me')
      .set('Authorization', `Bearer ${token}`);

  beforeEach(async () => {
    const hasher = new PasswordHasher({ logN: 10 }); // cheap, for tests only
    rows = [
      {
        id: 'b3b1c9a4-6c0e-4a55-9c1d-2f1f6b1f0a11',
        email,
        name: 'Test Admin',
        passwordHash: await hasher.hash(password),
        role: AdminRole.ADMIN,
      },
    ];
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PrismaService)
      .useValue({ admin: { findUnique, create } })
      .overrideProvider(PasswordHasher)
      .useValue(hasher)
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  afterEach(() => app.close());

  it('logs in, whatever the case of the email, and accepts the token', async () => {
    const { body } = await login({
      email: ' Admin@Example.com ',
      password,
    }).expect(200);

    const admin = { id: rows[0].id, email, name: 'Test Admin', role: 'ADMIN' };
    expect(body).toEqual({
      success: true,
      message: 'Logged in successfully',
      data: { accessToken: expect.any(String), expiresIn: 86_400, admin },
    });

    const response = await me(body.data.accessToken).expect(200);
    expect(response.body.data).toEqual(admin);
  });

  it('answers a wrong password and an unknown email identically', async () => {
    const wrong = await login({ email, password: 'wrong' }).expect(401);
    const unknown = await login({
      email: 'nobody@example.com',
      password,
    }).expect(401);

    expect(wrong.body.message).toBe('Invalid email or password');
    expect(unknown.body).toEqual(wrong.body);
  });

  it('rejects an invalid body', async () => {
    await login({ email: 'not-an-email', password }).expect(400);
    await login({ email }).expect(400);
    await login({ email, password, role: 'owner' }).expect(400);
  });

  it('refuses requests without a valid token', async () => {
    await request(app.getHttpServer()).get('/auth/me').expect(401);
    await me('not-a-token').expect(401);
  });

  it('refuses the token of a deleted admin', async () => {
    const { body } = await login({ email, password }).expect(200);
    rows = [];
    await me(body.data.accessToken).expect(401);
  });

  it('blocks an account after 5 attempts, but not other accounts', async () => {
    for (let attempt = 0; attempt < 5; attempt++) {
      await login({ email, password: 'wrong' }).expect(401);
    }
    await login({ email: 'ADMIN@example.com', password }).expect(429);
    await login({ email: 'nobody@example.com', password }).expect(401);
  });

  describe('POST /admins', () => {
    const newAdmin = {
      email: 'New@Example.com',
      name: 'New Admin',
      password: 'another long password',
    };
    const createAdmin = async (body: object) => {
      const response = await login({ email, password }).expect(200);
      return request(app.getHttpServer())
        .post('/admins')
        .set('Authorization', `Bearer ${response.body.data.accessToken}`)
        .send(body);
    };

    it('lets a super admin create an admin, who can then log in', async () => {
      rows[0].role = AdminRole.SUPER_ADMIN;
      const { status, body } = await createAdmin(newAdmin);

      expect(status).toBe(201);
      expect(body.data).toEqual({
        id: expect.any(String),
        email: 'new@example.com',
        name: 'New Admin',
        role: 'ADMIN',
      });
      await login({
        email: newAdmin.email,
        password: newAdmin.password,
      }).expect(200);
    });

    it('refuses normal admins and callers without a token', async () => {
      expect((await createAdmin(newAdmin)).status).toBe(403);
      await request(app.getHttpServer())
        .post('/admins')
        .send(newAdmin)
        .expect(401);
      expect(rows).toHaveLength(1);
    });

    it('rejects a chosen role, a short password and a used email', async () => {
      rows[0].role = AdminRole.SUPER_ADMIN;
      const statusOf = async (change: object) =>
        (await createAdmin({ ...newAdmin, ...change })).status;

      expect(await statusOf({ role: 'SUPER_ADMIN' })).toBe(400);
      expect(await statusOf({ password: 'short' })).toBe(400);
      expect(await statusOf({ email })).toBe(409);
      expect(rows).toHaveLength(1);
    });
  });
});
