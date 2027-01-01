import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriversModule } from '../drivers/drivers.module.js';
import { LoansModule } from '../loans/loans.module.js';
import { DriverLoanApplicationsController } from './driver-loan-applications.controller.js';
import { LoanApplicationPolicy } from './loan-application.policy.js';
import { LoanApplicationsController } from './loan-applications.controller.js';
import { LoanApplicationsService } from './loan-applications.service.js';

@Module({
  imports: [PrismaModule, DriversModule, LoansModule],
  controllers: [LoanApplicationsController, DriverLoanApplicationsController],
  providers: [LoanApplicationsService, LoanApplicationPolicy],
})
export class LoanApplicationsModule {}
