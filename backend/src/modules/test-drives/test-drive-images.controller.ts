import {
  BadRequestException,
  Controller,
  Post,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import { FileInterceptor } from '@nestjs/platform-express';
import {
  ApiBadGatewayResponse,
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiOperation,
  ApiPayloadTooLargeResponse,
  ApiTags,
} from '@nestjs/swagger';
import { TestDriveImagesService } from './test-drive-images.service.js';
import { TestDrivePolicy } from './test-drive.policy.js';

const MAX_IMAGE_BYTES = 5 * 1024 * 1024;

@ApiTags('Test drive images')
@ApiBearerAuth()
@Can(TestDrivePolicy, 'manage')
@Controller('test-drive-images')
export class TestDriveImagesController {
  constructor(private readonly images: TestDriveImagesService) {}

  @Post()
  @UseInterceptors(
    FileInterceptor('file', {
      limits: { fileSize: MAX_IMAGE_BYTES, files: 1 },
    }),
  )
  @ApiOperation({
    summary: 'Upload an event poster or a video cover',
    description:
      'JPEG, PNG or WebP, up to 5 MB. Save the returned link as posterUrl or thumbnailUrl.',
  })
  @ApiConsumes('multipart/form-data')
  @ApiBody({
    schema: {
      type: 'object',
      required: ['file'],
      properties: { file: { type: 'string', format: 'binary' } },
    },
  })
  @ApiBadRequestResponse({ description: 'No file, or not a supported image' })
  @ApiPayloadTooLargeResponse({ description: 'The file is over 5 MB' })
  @ApiBadGatewayResponse({ description: 'The storage did not accept it' })
  async upload(@UploadedFile() file?: { buffer: Buffer }) {
    if (!file) throw new BadRequestException('file is required');
    return {
      success: true,
      message: 'Image uploaded successfully',
      data: await this.images.upload(file.buffer),
    };
  }
}
