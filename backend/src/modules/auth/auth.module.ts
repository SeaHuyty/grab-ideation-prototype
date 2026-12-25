import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AuthenticationModule } from '@nestjs/authentication';
import { AuthorizationModule } from '@nestjs/authorization';
import { minutes, normalizeIp, ThrottlerModule } from '@nestjs/throttler';
import { normalizeEmail } from '../../common/utils/normalize-email.js';
import type { Environment } from '../../core/config/configuration.js';
import { AdminsModule } from '../admins/admins.module.js';
import { AuthController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
import { JwtAuthProvider } from './jwt-auth.provider.js';

/** The email in a login request, which isn't validated yet when guards run. */
function requestEmail(req: { body?: { email?: unknown } }): string {
  const email = req.body?.email;
  return typeof email === 'string' ? normalizeEmail(email) : '';
}

@Module({
  imports: [
    AdminsModule,
    AuthenticationModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService<Environment, true>) => ({
        accessToken: {
          key: config.get('JWT_SECRET', { infer: true }),
          ttl: '24h',
        },
        refreshToken: false,
      }),
    }),
    AuthorizationModule.forRoot(),
    ThrottlerModule.forRoot([
      { name: 'ip', ttl: minutes(1), limit: 20 },
      {
        name: 'account',
        ttl: minutes(15),
        limit: 5,
        getTracker: (req) => `${requestEmail(req)}|${normalizeIp(req.ip)}`,
      },
    ]),
  ],
  controllers: [AuthController],
  providers: [AuthService, JwtAuthProvider],
})
export class AuthModule {}
