import { Module } from '@nestjs/common';
import { createObserveModule } from '@nestjs/observe';
import { ConfigModule } from '@nestjs/config';
import { validateEnvironment } from './core/config/configuration.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { DriversModule } from './modules/drivers/drivers.module.js';
import { LoanApplicationsModule } from './modules/loan-applications/loan-applications.module.js';
import { LoansModule } from './modules/loans/loans.module.js';
import { PartnerCompaniesModule } from './modules/partner-companies/partner-companies.module.js';
import { TestDrivesModule } from './modules/test-drives/test-drives.module.js';

export const { ObserveModule, ObserveInstrument } = createObserveModule();

@Module({
  imports: [
    ObserveModule.forRoot({
      appKey: process.env.OBSERVE_APP_KEY ?? 'YOUR_APP_KEY',
      appSecret: process.env.OBSERVE_APP_SECRET ?? 'YOUR_APP_SECRET',
      serviceId: 'backend',
    }),
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: '.env',
      validate: validateEnvironment,
    }),
    AuthModule,
    DriversModule,
    LoanApplicationsModule,
    LoansModule,
    PartnerCompaniesModule,
    TestDrivesModule,
  ],
})
export class AppModule {}
