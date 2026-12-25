import { Injectable } from '@nestjs/common';
import {
  AuthenticationRegistry,
  JwtBearerProvider,
  type JwtClaims,
} from '@nestjs/authentication';
import { AdminsService, type AdminProfile } from '../admins/admins.service.js';

declare module '@nestjs/authentication' {
  interface AuthenticationTypes {
    user: AdminProfile;
    refreshTokens: false;
  }
}

@Injectable()
export class JwtAuthProvider extends JwtBearerProvider<AdminProfile> {
  constructor(
    private readonly admins: AdminsService,
    registry: AuthenticationRegistry,
  ) {
    super();
    registry.registerProvider(this);
  }

  /** Loads the admin on every request */
  validate({ sub }: JwtClaims) {
    return sub ? this.admins.findById(sub) : null;
  }
}
