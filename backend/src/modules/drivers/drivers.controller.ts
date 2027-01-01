import { Body, Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import { Public } from '@nestjs/authentication';
import { ApiHeader, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Driver } from '../../generated/prisma/client.js';
import { CurrentDriver, DriverGuard } from './driver.guard.js';
import { DriversService } from './drivers.service.js';
import { UpdateFuelSpendDto } from './dto/update-fuel-spend.dto.js';
import { UpdateStatusDto } from './dto/update-status.dto.js';

// Drivers don't use admin sign-in: the Grab Driver app names the driver.
@ApiTags('Drivers')
@ApiHeader({
  name: 'X-Driver-Id',
  required: true,
  description: 'The driver, from the Grab Driver app (prototype only)',
})
@Public()
@UseGuards(DriverGuard)
@Controller('drivers/me')
export class DriversController {
  constructor(private readonly drivers: DriversService) {}

  @Get('home')
  @ApiOperation({ summary: 'Rating and online status for the home screen' })
  home(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Home retrieved successfully',
      data: this.drivers.home(driver),
    };
  }

  @Get('grab-info')
  @ApiOperation({ summary: "The driver's Grab account info" })
  grabInfo(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Grab info retrieved successfully',
      data: this.drivers.grabInfo(driver),
    };
  }

  @Get('savings-estimate')
  @ApiOperation({
    summary: 'Daily figures with the current vehicle and with an EV',
    description: '409 when the driver already has an EV.',
  })
  savingsEstimate(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Savings estimate retrieved successfully',
      data: this.drivers.savingsEstimate(driver),
    };
  }

  @Get('vehicles/:vehicleId/payment-options')
  @ApiOperation({
    summary: 'Ways to pay for a vehicle, with the one that suits the driver',
    description:
      'Compares the daily auto-loan, auto-loans and rent by cost per working day. ' +
      "`suggested` is the cheapest loan that fits the driver's earnings, else rent, else null.",
  })
  async paymentOptions(
    @CurrentDriver() driver: Driver,
    @Param('vehicleId') vehicleId: string,
  ) {
    return {
      success: true,
      message: 'Payment options retrieved successfully',
      data: await this.drivers.paymentOptions(driver, vehicleId),
    };
  }

  @Patch('fuel-spend')
  @ApiOperation({
    summary: "Correct the driver's daily fuel spend",
    description: 'Returns the new savings estimate. 409 for an EV driver.',
  })
  async setFuelSpend(
    @CurrentDriver() driver: Driver,
    @Body() dto: UpdateFuelSpendDto,
  ) {
    return {
      success: true,
      message: 'Fuel spend updated',
      data: await this.drivers.setFuelSpend(driver, dto.fuelSpendPerDay),
    };
  }

  @Patch('status')
  @ApiOperation({ summary: 'Go online or offline' })
  async setStatus(
    @CurrentDriver() driver: Driver,
    @Body() dto: UpdateStatusDto,
  ) {
    return {
      success: true,
      message: 'Status updated',
      data: await this.drivers.setOnline(driver, dto.isOnline),
    };
  }
}
