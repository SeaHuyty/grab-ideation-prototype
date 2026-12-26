import {
  Body,
  Controller,
  Get,
  HttpCode,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { Public } from '@nestjs/authentication';
import { ApiHeader, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Driver } from '../../generated/prisma/client.js';
import { CurrentDriver, DriverGuard } from './driver.guard.js';
import { DriversService } from './drivers.service.js';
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
  @ApiOperation({ summary: 'Grab account info shown before consent' })
  grabInfo(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Grab info retrieved successfully',
      data: this.drivers.grabInfo(driver),
    };
  }

  @Post('consents/switch-save')
  @HttpCode(200)
  @ApiOperation({ summary: 'Allow Switch & Save to use the Grab info' })
  async consent(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Consent recorded',
      data: await this.drivers.consentToSwitchSave(driver),
    };
  }

  @Get('savings-estimate')
  @ApiOperation({
    summary: 'Daily figures with the current vehicle and with an EV',
    description: '403 before consent; 409 when the driver already has an EV.',
  })
  savingsEstimate(@CurrentDriver() driver: Driver) {
    return {
      success: true,
      message: 'Savings estimate retrieved successfully',
      data: this.drivers.savingsEstimate(driver),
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
