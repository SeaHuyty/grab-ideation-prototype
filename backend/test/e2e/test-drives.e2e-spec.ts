import { randomUUID } from 'node:crypto';
import { PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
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
  type EvVideo,
  Prisma,
  type TestDriveEvent,
} from '../../src/generated/prisma/client.js';

const adminId = 'b3b1c9a4-6c0e-4a55-9c1d-2f1f6b1f0a11';
const unknownId = '9d2f7a1c-3b4e-4c5d-8e6f-7a8b9c0d1e2f';

const notFound = () =>
  new Prisma.PrismaClientKnownRequestError('Failed', {
    code: 'P2025',
    clientVersion: 'test',
  });
const defined = (data: object) =>
  Object.fromEntries(
    Object.entries(data).filter(([, value]) => value !== undefined),
  );

type Row = { id: string; createdAt: Date; updatedAt: Date };
type Where = { id: string; updatedAt?: Date };

/** The parts of a Prisma table that events and videos both use. */
function fakeTable<T extends Row>(rows: () => T[], empty: object) {
  const find = (where: Where) =>
    rows().find(
      (row) =>
        row.id === where.id &&
        (!where.updatedAt || +row.updatedAt === +where.updatedAt),
    );
  return {
    findUnique: async ({ where }: { where: Where }) => {
      const row = find(where);
      return row ? { ...row } : null;
    },
    create: async ({ data }: { data: object }) => {
      const now = new Date();
      const row = {
        ...empty,
        id: randomUUID(),
        createdAt: now,
        updatedAt: now,
        ...defined(data),
      } as unknown as T;
      rows().push(row);
      return row;
    },
    update: async ({ where, data }: { where: Where; data: object }) => {
      const row = find(where);
      if (!row) throw notFound();
      const updatedAt = new Date(+row.updatedAt + 1);
      return Object.assign(row, defined(data), { updatedAt });
    },
    delete: async ({ where }: { where: Where }) => {
      const row = find(where);
      if (!row) throw notFound();
      rows().splice(rows().indexOf(row), 1);
      return row;
    },
  };
}

const text = (en: string) => ({ en, km: `${en} ខ្មែរ` });
const newEvent = {
  title: text('YADEA test drive'),
  posterUrl: 'https://example.com/yadea.jpg',
  place: text('Grab head office'),
  mapsQuery: 'Grab office Phsar Sorya Phnom Penh',
  startsOn: '2027-01-09',
  endsOn: '2027-01-10',
  opensAt: '08:00',
  closesAt: '17:00',
  models: text('YADEA E8'),
  bookingNeeded: false,
  bring: text('Driving licence'),
};
const newVideo = {
  title: { en: 'YADEA E8: up to 200 km\non one charge', km: 'YADEA E8' },
  source: text('Business Cambodia · EV moto'),
  duration: '12:32',
  thumbnailUrl: 'https://i.ytimg.com/vi/Ai7UUW4wOAw/mqdefault.jpg',
  videoUrl: 'https://youtu.be/Ai7UUW4wOAw',
};

describe('Test drives (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;
  let role: AdminRole;
  let events: TestDriveEvent[];
  let videos: EvVideo[];

  const prisma = {
    admin: {
      findUnique: async ({ where }: { where: { id: string } }) =>
        where.id === adminId
          ? { id: adminId, email: 'admin@example.com', name: 'Admin', role }
          : null,
    },
    testDriveEvent: {
      ...fakeTable(() => events, { startsOn: null, closedAt: null }),
      findMany: async ({
        where,
        orderBy,
      }: {
        where?: { closedAt: null; endsOn: { gte: Date } };
        orderBy: [{ endsOn: 'asc' | 'desc' }, object];
      }) =>
        events
          .filter(
            (e) => !where || (!e.closedAt && e.endsOn >= where.endsOn.gte),
          )
          .sort(
            (a, b) =>
              (+a.endsOn - +b.endsOn) * (orderBy[0].endsOn === 'asc' ? 1 : -1),
          ),
    },
    evVideo: {
      ...fakeTable(() => videos, { videoUrl: null }),
      findMany: async () =>
        [...videos].sort((a, b) => +b.createdAt - +a.createdAt),
    },
  };

  const send = (
    method: 'get' | 'post' | 'patch' | 'delete',
    path: string,
    body?: object,
  ) =>
    request(app.getHttpServer())
      [method](path)
      .set('Authorization', `Bearer ${token}`)
      .send(body);
  const addEvent = async (change: object = {}) =>
    (
      await send('post', '/test-drive-events', {
        ...newEvent,
        ...change,
      }).expect(201)
    ).body.data;
  const addVideo = async (change: object = {}) =>
    (await send('post', '/ev-videos', { ...newVideo, ...change }).expect(201))
      .body.data;
  const forDrivers = async (path: string) =>
    (await request(app.getHttpServer()).get(`/drivers/${path}`).expect(200))
      .body.data;

  beforeEach(async () => {
    // 01:00 on 27 December in Phnom Penh, still 26 December in UTC.
    vi.setSystemTime('2026-12-26T18:00:00Z');
    role = AdminRole.ADMIN;
    events = [];
    videos = [];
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
    it('refuses every staff route without a token', async () => {
      const server = app.getHttpServer();
      for (const path of ['/test-drive-events', '/ev-videos']) {
        await request(server).get(path).expect(401);
        await request(server).post(path).expect(401);
        await request(server).patch(`${path}/${unknownId}`).expect(401);
      }
      await request(server).delete(`/ev-videos/${unknownId}`).expect(401);
      await request(server).post('/test-drive-images').expect(401);
    });

    it.each([AdminRole.ADMIN, AdminRole.SUPER_ADMIN])(
      'lets %s use every staff route',
      async (staffRole) => {
        role = staffRole;
        const event = await addEvent();
        const video = await addVideo();
        await send('get', '/test-drive-events').expect(200);
        await send('get', '/ev-videos').expect(200);
        await send('patch', `/test-drive-events/${event.id}`, {}).expect(200);
        await send('patch', `/ev-videos/${video.id}`, {}).expect(200);
        await send('delete', `/ev-videos/${video.id}`).expect(204);
      },
    );

    it('lets the driver app read from any website', async () => {
      for (const path of ['test-drive-events', 'ev-videos']) {
        await request(app.getHttpServer())
          .get(`/drivers/${path}`)
          .set('Origin', 'http://localhost:51234')
          .expect(200)
          .expect('Access-Control-Allow-Origin', '*');
      }
    });
  });

  describe('events', () => {
    const patch = (id: string, body: object) =>
      send('patch', `/test-drive-events/${id}`, body);

    it('adds an event and shows it to drivers', async () => {
      expect(await addEvent()).toEqual({
        ...newEvent,
        id: expect.any(String),
        status: 'OPEN',
        closedAt: null,
        createdAt: expect.any(String),
        updatedAt: expect.any(String),
      });
      expect(await forDrivers('test-drive-events')).toEqual([
        { ...newEvent, id: events[0].id },
      ]);
    });

    it('works without a start date', async () => {
      const { startsOn: _, ...body } = newEvent;
      const { body: created } = await send(
        'post',
        '/test-drive-events',
        body,
      ).expect(201);
      expect(created.data.startsOn).toBeNull();
    });

    it('edits only the fields sent', async () => {
      const { id } = await addEvent();
      const place = text('Phsar Thmei');
      const { body } = await patch(id, { place, startsOn: null }).expect(200);
      expect(body.data).toMatchObject({ ...newEvent, place, startsOn: null });
    });

    it('closes and reopens an event', async () => {
      const { id } = await addEvent();
      const closed = await patch(id, { isClosed: true }).expect(200);
      expect(closed.body.data).toMatchObject({
        status: 'CLOSED',
        closedAt: '2026-12-26T18:00:00.000Z',
      });
      expect(await forDrivers('test-drive-events')).toEqual([]);

      const reopened = await patch(id, { isClosed: false }).expect(200);
      expect(reopened.body.data).toMatchObject({
        status: 'OPEN',
        closedAt: null,
      });
      expect(await forDrivers('test-drive-events')).toHaveLength(1);
    });

    it('hides an event from drivers after its last day in Phnom Penh', async () => {
      await addEvent({ endsOn: '2027-01-12' });
      await addEvent({ startsOn: null, endsOn: '2026-12-27' });
      const ends = (rows: { endsOn: string }[]) => rows.map((e) => e.endsOn);
      expect(ends(await forDrivers('test-drive-events'))).toEqual([
        '2026-12-27',
        '2027-01-12',
      ]);

      vi.setSystemTime('2026-12-27T17:00:00Z');
      expect(ends(await forDrivers('test-drive-events'))).toEqual([
        '2027-01-12',
      ]);
    });

    it('checks the dates and times, whichever is edited', async () => {
      const { id } = await addEvent();
      for (const [change, message] of [
        [{ startsOn: '2027-01-11' }, 'startsOn cannot be after endsOn'],
        [{ closesAt: '08:00' }, 'closesAt must be later than opensAt'],
        [{ opensAt: '18:00' }, 'closesAt must be later than opensAt'],
        [
          { startsOn: null, endsOn: '2026-12-26' },
          'endsOn cannot be in the past',
        ],
      ] as const) {
        const created = await send('post', '/test-drive-events', {
          ...newEvent,
          ...change,
        }).expect(400);
        expect(created.body.message).toBe(message);
        const edited = await patch(id, change).expect(400);
        expect(edited.body.message).toBe(message);
      }
    });

    it('allows other edits after an event has ended', async () => {
      const { id } = await addEvent({ startsOn: null });
      events[0].endsOn = new Date('2026-12-01');
      const { body } = await patch(id, {
        endsOn: '2026-12-01',
        bookingNeeded: true,
      }).expect(200);
      expect(body.data).toMatchObject({ status: 'ENDED', bookingNeeded: true });
    });

    it.each([
      ['title', [null, 'Hi', [], {}, { en: 'Hi' }, { en: 'Hi', km: ' ' }]],
      ['place', [null, { en: 'x'.repeat(201), km: 'x' }]],
      ['models', [null, { en: 5, km: 'x' }]],
      ['bring', [null, { en: 'x', km: 'x', fr: 'x' }]],
      ['posterUrl', [null, '', 'poster.jpg', 'http://example.com/a.jpg']],
      ['mapsQuery', [null, ' ', 5]],
      ['startsOn', ['soon', '2027-02-30', '2027-01-09T00:00:00Z']],
      ['endsOn', [null, 'soon', '2027-02-30']],
      ['opensAt', [null, '8:00', '24:00', '08:60']],
      ['closesAt', [null, '5pm']],
      ['bookingNeeded', [null, 'no']],
    ])('rejects a bad %s', async (field, values) => {
      const { id } = await addEvent();
      for (const value of values) {
        const created = await send('post', '/test-drive-events', {
          ...newEvent,
          [field]: value,
        }).expect(400);
        expect(created.body.message.join()).toContain(field);
        await patch(id, { [field]: value }).expect(400);
      }
      await patch(id, { isClosed: null }).expect(400);
      expect(events).toHaveLength(1);
    });

    it('answers 404 for an unknown ID and 400 for a malformed one', async () => {
      await patch(unknownId, { isClosed: true }).expect(404);
      await patch('nope', { isClosed: true }).expect(400);
    });

    it('refuses an edit based on values that just changed', async () => {
      const { id } = await addEvent();
      const { findUnique } = prisma.testDriveEvent;
      const spy = vi
        .spyOn(prisma.testDriveEvent, 'findUnique')
        .mockImplementationOnce(async (args) => {
          const row = await findUnique(args);
          events[0].updatedAt = new Date(+events[0].updatedAt + 1);
          return row;
        });
      await patch(id, { isClosed: true }).expect(409);
      spy.mockRestore();
      expect(events[0].closedAt).toBeNull();
    });
  });

  describe('images', () => {
    const png = Buffer.from('\x89PNG\r\n\x1a\nrest', 'latin1');
    const upload = (file: Buffer, name = 'poster.png') =>
      request(app.getHttpServer())
        .post('/test-drive-images')
        .set('Authorization', `Bearer ${token}`)
        .attach('file', file, name);
    let storage: ReturnType<typeof mockStorage>;
    const mockStorage = () =>
      vi.spyOn(S3Client.prototype, 'send').mockImplementation(async () => ({}));

    beforeEach(() => {
      storage = mockStorage();
    });
    afterEach(() => storage.mockRestore());

    it.each([
      ['png', 'image/png', png],
      ['jpg', 'image/jpeg', Buffer.from('\xff\xd8\xff\xe0', 'latin1')],
      ['webp', 'image/webp', Buffer.from('RIFF1234WEBPVP8 ', 'latin1')],
    ])('stores a %s and returns its link', async (extension, type, file) => {
      const { body } = await upload(file, 'any.name').expect(201);
      const { input } = storage.mock.calls[0][0] as PutObjectCommand;
      expect(input).toMatchObject({
        Bucket: 'public-images',
        Body: file,
        ContentType: type,
      });
      expect(input.Key).toMatch(
        new RegExp(`^test-drives/[0-9a-f-]{36}\\.${extension}$`),
      );
      expect(body.data).toEqual({
        url: `https://storage.test/public-images/${input.Key}`,
      });
      await addEvent({ posterUrl: body.data.url });
    });

    it('refuses other files, whatever their name', async () => {
      await upload(Buffer.from('<svg onload="alert(1)"/>')).expect(400);
      await upload(Buffer.alloc(0)).expect(400);
      await send('post', '/test-drive-images').expect(400);
      expect(storage).not.toHaveBeenCalled();
    });

    it('refuses files over 5 MB', async () => {
      const large = Buffer.concat([png, Buffer.alloc(5 * 1024 * 1024)]);
      await upload(large).expect(413);
      expect(storage).not.toHaveBeenCalled();
    });

    it('answers 502 without details when the storage fails', async () => {
      storage.mockRejectedValueOnce(new Error('secret detail') as never);
      const { body } = await upload(png).expect(502);
      expect(body.message).toBe('Could not store the image. Try again');
    });
  });

  describe('videos', () => {
    it('adds a video, keeps line breaks and shows it to drivers', async () => {
      const video = await addVideo({
        title: { en: ' YADEA  E8: up to 200 km \r\n on one charge ', km: 'E8' },
      });
      expect(video).toEqual({
        ...newVideo,
        id: expect.any(String),
        title: { en: newVideo.title.en, km: 'E8' },
      });
      expect(await forDrivers('ev-videos')).toEqual([video]);
    });

    it('lists the newest first', async () => {
      await addVideo({ duration: '0:46' });
      vi.setSystemTime('2026-12-26T18:01:00Z');
      await addVideo({ duration: '1:02:45' });
      const { body } = await send('get', '/ev-videos').expect(200);
      expect(body.data.map((v: EvVideo) => v.duration)).toEqual([
        '1:02:45',
        '0:46',
      ]);
    });

    it('edits only the fields sent', async () => {
      const { id } = await addVideo();
      const { body } = await send('patch', `/ev-videos/${id}`, {
        videoUrl: null,
      }).expect(200);
      expect(body.data).toEqual({ ...newVideo, id, videoUrl: null });
    });

    it('deletes a video', async () => {
      const { id } = await addVideo();
      await send('delete', `/ev-videos/${id}`).expect(204);
      expect(await forDrivers('ev-videos')).toEqual([]);
      await send('delete', `/ev-videos/${id}`).expect(404);
    });

    it.each([
      ['title', [null, []]],
      ['source', [null, { en: 'x' }]],
      ['duration', [null, '12', '1:5', '1:60', '1:2:03', '75:00']],
      ['thumbnailUrl', [null, 'cover.jpg']],
      ['videoUrl', ['', 'javascript:alert(1)']],
    ])('rejects a bad %s', async (field, values) => {
      const { id } = await addVideo();
      for (const value of values) {
        const body = { ...newVideo, [field]: value };
        const created = await send('post', '/ev-videos', body).expect(400);
        expect(created.body.message.join()).toContain(field);
        await send('patch', `/ev-videos/${id}`, { [field]: value }).expect(400);
      }
    });

    it('answers 404 for an unknown ID and 400 for a malformed one', async () => {
      await send('patch', `/ev-videos/${unknownId}`, {}).expect(404);
      await send('patch', '/ev-videos/nope', {}).expect(400);
      await send('delete', '/ev-videos/nope').expect(400);
    });
  });
});
