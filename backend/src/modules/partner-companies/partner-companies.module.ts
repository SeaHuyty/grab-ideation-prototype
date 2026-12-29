import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriverVehiclesController } from './driver-vehicles.controller.js';
import { PartnerCompaniesController } from './partner-companies.controller.js';
import { PartnerCompaniesService } from './partner-companies.service.js';
import { PartnerCompanyPolicy } from './partner-company.policy.js';
import { VehiclesController } from './vehicles.controller.js';
import { VehiclesService } from './vehicles.service.js';

@Module({
  imports: [PrismaModule],
  controllers: [
    PartnerCompaniesController,
    VehiclesController,
    DriverVehiclesController,
  ],
  providers: [PartnerCompaniesService, VehiclesService, PartnerCompanyPolicy],
})
export class PartnerCompaniesModule {}
