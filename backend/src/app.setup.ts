import { type INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import helmet from 'helmet';
import type { Environment } from './core/config/configuration.js';

/** HTTP settings shared by main.ts and the e2e tests. */
export function configureApp(app: INestApplication) {
  const config = app.get<ConfigService<Environment, true>>(ConfigService);

  app.use(helmet());
  app.enableCors({
    // A list, so the admin portal and the Flutter web app can both call it.
    origin: config.get('FRONTEND_URL', { infer: true }),
    credentials: true,
  });
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
}
