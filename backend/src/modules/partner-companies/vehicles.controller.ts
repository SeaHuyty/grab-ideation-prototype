import { Body, Controller, Param, ParseUUIDPipe, Patch } from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { UpdateVehicleDto } from './dto/update-vehicle.dto.js';
import { PartnerCompanyPolicy } from './partner-company.policy.js';
import { VehiclesService } from './vehicles.service.js';

@ApiTags('Vehicles')
@ApiBearerAuth()
@Can(PartnerCompanyPolicy, 'manage')
@Controller('vehicles')
export class VehiclesController {
  constructor(private readonly vehicles: VehiclesService) {}

  @Patch(':id')
  @ApiOperation({
    summary: 'Edit a vehicle',
    description:
      'Send only the fields to change. Null clears an optional field; null for both discountUsd and discountEndsOn removes the discount.',
  })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  @ApiNotFoundResponse({ description: 'Unknown vehicle' })
  @ApiConflictResponse({
    description:
      'The company already has a vehicle with this name, or someone else changed the vehicle at the same time',
  })
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateVehicleDto,
  ) {
    return {
      success: true,
      message: 'Vehicle updated successfully',
      data: await this.vehicles.update(id, dto),
    };
  }
}
