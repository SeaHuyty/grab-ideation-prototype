import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriverGuard } from './driver.guard.js';
import { DriversController } from './drivers.controller.js';
import { DriversService } from './drivers.service.js';

@Module({
  imports: [PrismaModule],
  controllers: [DriversController],
  providers: [DriversService, DriverGuard],
  // Other modules' driver routes use the same guard.
  exports: [DriversService, DriverGuard],
})
export class DriversModule {}
