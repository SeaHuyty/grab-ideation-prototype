import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PasswordHasher, TokenService } from '@nestjs/authentication';
import { AdminsService } from '../admins/admins.service.js';
import { LoginDto } from './dto/login.dto.js';

@Injectable()
export class AuthService {
  constructor(
    private readonly admins: AdminsService,
    private readonly passwordHasher: PasswordHasher,
    private readonly tokens: TokenService,
  ) {}

  async login({ email, password }: LoginDto) {
    const found = await this.admins.findCredentials(email);

    const valid = await this.passwordHasher.verify(
      password,
      found?.passwordHash,
    );
    if (!found || !valid) {
      throw new UnauthorizedException('Invalid email or password');
    }

    const { accessToken, expiresIn } = await this.tokens.issue(found.admin.id, {
      method: 'password',
    });
    return { accessToken, expiresIn, admin: found.admin };
  }
}
