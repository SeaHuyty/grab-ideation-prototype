import { Controller, Get, Header } from '@nestjs/common';
import { Public } from '@nestjs/authentication';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { VehiclesService } from './vehicles.service.js';

/**
 * What the driver app shows. It is the same for every driver and not secret,
 * so no sign-in is needed and any website may read it. The latter lets the
 * driver app run in a browser during development.
 */
@ApiTags('Vehicles for drivers')
@Public()
@Controller('drivers')
export class DriverVehiclesController {
  constructor(private readonly vehicles: VehiclesService) {}

  @Get('vehicles')
  @Header('Access-Control-Allow-Origin', '*')
  @ApiOperation({ summary: 'All vehicles of every company, by name' })
  async findAll() {
    return {
      success: true,
      message: 'Vehicles retrieved successfully',
      data: await this.vehicles.findForDrivers(),
    };
  }
}
