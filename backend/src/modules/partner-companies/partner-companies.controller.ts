import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { CreateVehicleDto } from './dto/create-vehicle.dto.js';
import { SavePartnerCompanyDto } from './dto/save-partner-company.dto.js';
import { PartnerCompaniesService } from './partner-companies.service.js';
import { PartnerCompanyPolicy } from './partner-company.policy.js';
import { VehiclesService } from './vehicles.service.js';

@ApiTags('Partner companies')
@ApiBearerAuth()
@Can(PartnerCompanyPolicy, 'manage')
@Controller('partner-companies')
export class PartnerCompaniesController {
  constructor(
    private readonly companies: PartnerCompaniesService,
    private readonly vehicles: VehiclesService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'All companies with their vehicles, by name' })
  async findAll() {
    return {
      success: true,
      message: 'Partner companies retrieved successfully',
      data: await this.companies.findAll(),
    };
  }

  @Post()
  @ApiOperation({ summary: 'Add a company' })
  @ApiBadRequestResponse({ description: 'The name is missing or too long' })
  @ApiConflictResponse({ description: 'The name is already used' })
  async create(@Body() dto: SavePartnerCompanyDto) {
    return {
      success: true,
      message: 'Partner company created successfully',
      data: await this.companies.create(dto),
    };
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Rename a company' })
  @ApiBadRequestResponse({ description: 'The name is missing or too long' })
  @ApiNotFoundResponse({ description: 'Unknown company' })
  @ApiConflictResponse({ description: 'The name is already used' })
  async rename(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: SavePartnerCompanyDto,
  ) {
    return {
      success: true,
      message: 'Partner company updated successfully',
      data: await this.companies.rename(id, dto),
    };
  }

  @Post(':id/vehicles')
  @ApiOperation({
    summary: 'Add a vehicle to a company',
    description: 'Its code is made from its name and never changes.',
  })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  @ApiNotFoundResponse({ description: 'Unknown company' })
  @ApiConflictResponse({
    description: 'The company already has a vehicle with this name',
  })
  async createVehicle(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CreateVehicleDto,
  ) {
    return {
      success: true,
      message: 'Vehicle created successfully',
      data: await this.vehicles.create(id, dto),
    };
  }
}
