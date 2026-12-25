import type { ConfigService } from '@nestjs/config';
import type { Environment } from '../../core/config/configuration.js';
import type { AdminsService } from './admins.service.js';
import { SuperAdminBootstrap } from './super-admin.bootstrap.js';

describe('SuperAdminBootstrap', () => {
  const setup = (env: Record<string, string>, hasSuperAdmin: boolean) => {
    const create = vi.fn();
    const bootstrap = new SuperAdminBootstrap(
      { get: (key: string) => env[key] } as unknown as ConfigService<
        Environment,
        true
      >,
      {
        create,
        hasSuperAdmin: () => Promise.resolve(hasSuperAdmin),
      } as unknown as AdminsService,
    );
    return { bootstrap, create };
  };
  const env = {
    SUPER_ADMIN_EMAIL: 'root@example.com',
    SUPER_ADMIN_PASSWORD: 'correct horse battery',
  };

  it('creates a super admin when there is none', async () => {
    const { bootstrap, create } = setup(env, false);
    await bootstrap.onApplicationBootstrap();
    expect(create).toHaveBeenCalledExactlyOnceWith(
      {
        email: env.SUPER_ADMIN_EMAIL,
        name: 'Super Admin',
        password: env.SUPER_ADMIN_PASSWORD,
      },
      'SUPER_ADMIN',
    );
  });

  it('does nothing when one exists or the variables are empty', async () => {
    const existing = setup(env, true);
    await existing.bootstrap.onApplicationBootstrap();
    expect(existing.create).not.toHaveBeenCalled();

    const unset = setup(
      { SUPER_ADMIN_EMAIL: '', SUPER_ADMIN_PASSWORD: '' },
      false,
    );
    await unset.bootstrap.onApplicationBootstrap();
    expect(unset.create).not.toHaveBeenCalled();
  });
});
