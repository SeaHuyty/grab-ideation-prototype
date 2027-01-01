import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriversModule } from '../drivers/drivers.module.js';
import { DriverLoansController } from './driver-loans.controller.js';
import { LoanPolicy } from './loan.policy.js';
import { LoansController } from './loans.controller.js';
import { LoansService } from './loans.service.js';

@Module({
  imports: [PrismaModule, DriversModule],
  controllers: [LoansController, DriverLoansController],
  providers: [LoansService, LoanPolicy],
  // Approving an application starts its loan.
  exports: [LoansService],
})
export class LoansModule {}
