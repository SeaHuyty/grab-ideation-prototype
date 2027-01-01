import { z } from 'zod';
import {
  MAX_PASSWORD_LENGTH,
  MIN_PASSWORD_LENGTH,
} from '../../common/utils/password-rules.js';

const environmentSchema = z
  .object({
    DATABASE_URL: z.url(),

    JWT_SECRET: z.string().refine((value) => Buffer.byteLength(value) >= 32, {
      error: 'must be at least 32 bytes',
    }),
    // One or more browser origins allowed by CORS, separated by commas.
    FRONTEND_URL: z
      .string()
      .transform((value) =>
        value
          .split(',')
          .map((url) => url.trim())
          .filter(Boolean),
      )
      .pipe(z.array(z.url()).min(1)),

    // S3-compatible storage
    AWS_ENDPOINT_URL_S3: z.url(),
    AWS_REGION: z.string().min(1),
    AWS_ACCESS_KEY_ID: z.string().min(1),
    AWS_SECRET_ACCESS_KEY: z.string().min(1),

    S3_PUBLIC_BUCKET: z.string().min(1).default('public-images'),

    PORT: z.coerce.number().int().positive().default(3000),

    // A way to pay fits a driver when it costs at most this share of their
    // earnings a day.
    AFFORDABLE_SHARE_PERCENT: z.coerce.number().positive().max(100).default(25),

    SUPER_ADMIN_EMAIL: z.union([z.literal(''), z.email()]).default(''),
    SUPER_ADMIN_PASSWORD: z
      .union([
        z.literal(''),
        z.string().min(MIN_PASSWORD_LENGTH).max(MAX_PASSWORD_LENGTH),
      ])
      .default(''),
  })
  .refine((env) => !env.SUPER_ADMIN_EMAIL === !env.SUPER_ADMIN_PASSWORD, {
    error: 'Set both SUPER_ADMIN_EMAIL and SUPER_ADMIN_PASSWORD, or neither',
  });

export type Environment = z.infer<typeof environmentSchema>;

/** Stops the app at startup when a required variable is missing or invalid. */
export function validateEnvironment(
  config: Record<string, unknown>,
): Environment {
  const result = environmentSchema.safeParse(config);
  if (!result.success) {
    throw new Error(
      `Invalid environment variables:\n${z.prettifyError(result.error)}`,
    );
  }
  return result.data;
}
