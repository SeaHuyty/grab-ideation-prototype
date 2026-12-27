import { S3Client } from '@aws-sdk/client-s3';
import type { ConfigService } from '@nestjs/config';
import type { Environment } from './configuration.js';

/** S3-compatible storage */
export const createS3Client = (config: ConfigService<Environment, true>) =>
  new S3Client({
    endpoint: config.get('AWS_ENDPOINT_URL_S3', { infer: true }),
    region: config.get('AWS_REGION', { infer: true }),
    credentials: {
      accessKeyId: config.get('AWS_ACCESS_KEY_ID', { infer: true }),
      secretAccessKey: config.get('AWS_SECRET_ACCESS_KEY', { infer: true }),
    },

    forcePathStyle: true,
  });
