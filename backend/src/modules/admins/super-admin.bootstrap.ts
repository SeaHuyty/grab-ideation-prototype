import { Injectable, Logger, OnApplicationBootstrap } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Environment } from '../../core/config/configuration.js';
import { AdminRole } from '../../generated/prisma/client.js';
import { AdminsService } from './admins.service.js';

/** Only a super admin can create admins, so the first one comes from .env. */
@Injectable()
export class SuperAdminBootstrap implements OnApplicationBootstrap {
  private readonly logger = new Logger(SuperAdminBootstrap.name);

  constructor(
    private readonly config: ConfigService<Environment, true>,
    private readonly admins: AdminsService,
  ) {}

  async onApplicationBootstrap() {
    const email = this.config.get('SUPER_ADMIN_EMAIL', { infer: true });
    const password = this.config.get('SUPER_ADMIN_PASSWORD', { infer: true });
    if (!email || !password || (await this.admins.hasSuperAdmin())) return;

    await this.admins.create(
      { email, name: 'Super Admin', password },
      AdminRole.SUPER_ADMIN,
    );
    this.logger.log(
      'Created the first super admin. Clear SUPER_ADMIN_PASSWORD from .env.',
    );
  }
}
