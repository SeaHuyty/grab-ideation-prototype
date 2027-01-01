import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { Public } from '@nestjs/authentication';
import {
  ApiConflictResponse,
  ApiHeader,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import type { Driver } from '../../generated/prisma/client.js';
import { CurrentDriver, DriverGuard } from '../drivers/driver.guard.js';
import { ApplyForLoanDto } from './dto/apply-for-loan.dto.js';
import { LoanApplicationsService } from './loan-applications.service.js';

// Drivers don't use admin sign-in: the Grab Driver app names the driver.
@ApiTags('Loan applications for drivers')
@ApiHeader({
  name: 'X-Driver-Id',
  required: true,
  description: 'The driver, from the Grab Driver app (prototype only)',
})
@Public()
@UseGuards(DriverGuard)
@Controller('drivers/me/loan-applications')
export class DriverLoanApplicationsController {
  constructor(private readonly applications: LoanApplicationsService) {}

  @Post()
  @ApiOperation({ summary: "Apply for a vehicle's daily auto-loan" })
  @ApiNotFoundResponse({ description: 'The vehicle has no daily auto-loan' })
  @ApiConflictResponse({ description: 'An application is already waiting' })
  async apply(@CurrentDriver() driver: Driver, @Body() dto: ApplyForLoanDto) {
    return {
      success: true,
      message: 'Application sent',
      data: await this.applications.apply(driver, dto.vehicleId),
    };
  }

  @Get('latest')
  @ApiOperation({ summary: "The driver's newest application and its status" })
  @ApiNotFoundResponse({ description: 'The driver has not applied yet' })
  async latest(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Application retrieved successfully',
      data: await this.applications.latest(driver),
    };
  }
}
