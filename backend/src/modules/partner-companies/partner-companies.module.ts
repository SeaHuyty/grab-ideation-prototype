import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriverVehiclesController } from './driver-vehicles.controller.js';
import { PartnerCompaniesController } from './partner-companies.controller.js';
import { PartnerCompaniesService } from './partner-companies.service.js';
import { PartnerCompanyPolicy } from './partner-company.policy.js';
import { ShowroomsController } from './showrooms.controller.js';
import { ShowroomsService } from './showrooms.service.js';
import { VehiclesController } from './vehicles.controller.js';
import { VehiclesService } from './vehicles.service.js';

@Module({
  imports: [PrismaModule],
  controllers: [
    PartnerCompaniesController,
    VehiclesController,
    DriverVehiclesController,
    ShowroomsController,
  ],
  providers: [
    PartnerCompaniesService,
    VehiclesService,
    ShowroomsService,
    PartnerCompanyPolicy,
  ],
})
export class PartnerCompaniesModule {}
