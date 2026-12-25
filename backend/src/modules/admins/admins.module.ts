import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { AdminPolicy } from './admin.policy.js';
import { AdminsController } from './admins.controller.js';
import { AdminsService } from './admins.service.js';
import { SuperAdminBootstrap } from './super-admin.bootstrap.js';

@Module({
  imports: [PrismaModule],
  controllers: [AdminsController],
  providers: [AdminsService, AdminPolicy, SuperAdminBootstrap],
  exports: [AdminsService],
})
export class AdminsModule {}
