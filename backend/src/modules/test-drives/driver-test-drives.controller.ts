import { Controller, Get, Header } from '@nestjs/common';
import { Public } from '@nestjs/authentication';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { EvVideosService } from './ev-videos.service.js';
import { TestDriveEventsService } from './test-drive-events.service.js';

/**
 * What the driver app shows. It is the same for every driver and not secret,
 * so no sign-in is needed and any website may read it. The latter lets the
 * driver app run in a browser during development.
 */
@ApiTags('Test drives for drivers')
@Public()
@Controller('drivers')
export class DriverTestDrivesController {
  constructor(
    private readonly events: TestDriveEventsService,
    private readonly videos: EvVideosService,
  ) {}

  @Get('test-drive-events')
  @Header('Access-Control-Allow-Origin', '*')
  @ApiOperation({
    summary: 'Events that are not closed or ended, the first to end first',
  })
  async findEvents() {
    return {
      success: true,
      message: 'Test drive events retrieved successfully',
      data: await this.events.findOpen(),
    };
  }

  @Get('ev-videos')
  @Header('Access-Control-Allow-Origin', '*')
  @ApiOperation({ summary: 'All videos, the newest first' })
  async findVideos() {
    return {
      success: true,
      message: 'EV videos retrieved successfully',
      data: await this.videos.findAll(),
    };
  }
}
