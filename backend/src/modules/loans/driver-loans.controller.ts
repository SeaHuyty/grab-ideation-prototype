import { Controller, Get, HttpCode, Post, UseGuards } from '@nestjs/common';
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
import { LoansService } from './loans.service.js';

// Drivers don't use admin sign-in: the Grab Driver app names the driver.
@ApiTags('Loans for drivers')
@ApiHeader({
  name: 'X-Driver-Id',
  required: true,
  description: 'The driver, from the Grab Driver app (prototype only)',
})
@Public()
@UseGuards(DriverGuard)
@Controller('drivers/me/loan')
export class DriverLoansController {
  constructor(private readonly loans: LoansService) {}

  @Get()
  @ApiOperation({
    summary:
      "The driver's loan: paid, missed and paused days, and what to pay now",
  })
  @ApiNotFoundResponse({ description: 'The driver has no loan' })
  async find(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Loan retrieved successfully',
      data: await this.loans.forDriver(driver),
    };
  }

  @Post('payments')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Pay today and the oldest missed day (simulated, from earnings)',
  })
  @ApiNotFoundResponse({ description: 'The driver has no loan' })
  @ApiConflictResponse({ description: 'Nothing to pay now, or paid off' })
  async pay(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Payment made',
      data: await this.loans.pay(driver),
    };
  }
}
