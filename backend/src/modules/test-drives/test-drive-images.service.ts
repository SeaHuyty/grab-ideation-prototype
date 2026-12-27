import { randomUUID } from 'node:crypto';
import { PutObjectCommand } from '@aws-sdk/client-s3';
import {
  BadGatewayException,
  BadRequestException,
  Injectable,
  Logger,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Environment } from '../../core/config/configuration.js';
import { createS3Client } from '../../core/config/s3-client.js';
import { detectImageType } from './image-type.js';

@Injectable()
export class TestDriveImagesService {
  private readonly logger = new Logger(TestDriveImagesService.name);
  private readonly s3;
  private readonly bucket: string;
  private readonly bucketUrl: string;

  constructor(config: ConfigService<Environment, true>) {
    this.s3 = createS3Client(config);
    this.bucket = config.get('S3_PUBLIC_BUCKET', { infer: true });
    const endpoint = config.get('AWS_ENDPOINT_URL_S3', { infer: true });
    this.bucketUrl = `${endpoint.replace(/\/+$/, '')}/${this.bucket}`;
  }

  /** Stores an image and returns its permanent public link. */
  async upload(image: Buffer): Promise<{ url: string }> {
    // The name and type the browser sends can't be trusted.
    const type = detectImageType(image);
    if (!type) {
      throw new BadRequestException('The image must be a JPEG, PNG or WebP');
    }

    const key = `test-drives/${randomUUID()}.${type.extension}`;
    try {
      await this.s3.send(
        new PutObjectCommand({
          Bucket: this.bucket,
          Key: key,
          Body: image,
          ContentType: type.contentType,
          // Every upload gets a new key, so an image never changes.
          CacheControl: 'public, max-age=31536000, immutable',
        }),
      );
    } catch (error) {
      this.logger.error(`Could not upload to bucket "${this.bucket}"`, error);
      throw new BadGatewayException('Could not store the image. Try again');
    }
    return { url: `${this.bucketUrl}/${key}` };
  }
}
