import { Module } from '@nestjs/common';
import { PrismaModule } from '../../core/database/prisma.module.js';
import { DriverTestDrivesController } from './driver-test-drives.controller.js';
import { EvVideosController } from './ev-videos.controller.js';
import { EvVideosService } from './ev-videos.service.js';
import { TestDriveEventsController } from './test-drive-events.controller.js';
import { TestDriveEventsService } from './test-drive-events.service.js';
import { TestDriveImagesController } from './test-drive-images.controller.js';
import { TestDriveImagesService } from './test-drive-images.service.js';
import { TestDrivePolicy } from './test-drive.policy.js';

@Module({
  imports: [PrismaModule],
  controllers: [
    TestDriveEventsController,
    EvVideosController,
    TestDriveImagesController,
    DriverTestDrivesController,
  ],
  providers: [
    TestDriveEventsService,
    EvVideosService,
    TestDriveImagesService,
    TestDrivePolicy,
  ],
})
export class TestDrivesModule {}
