import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  UseGuards,
} from '@nestjs/common';
import { CurrentUser, Public } from '@nestjs/authentication';
import { Can } from '@nestjs/authorization';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ThrottlerGuard } from '@nestjs/throttler';
import type { AdminProfile } from '../admins/admins.service.js';
import { AuthService } from './auth.service.js';
import { LoginDto } from './dto/login.dto.js';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Public()
  @UseGuards(ThrottlerGuard)
  @Post('login')
  @HttpCode(200)
  @ApiOperation({ summary: 'Log in an admin and return an access token' })
  async login(@Body() dto: LoginDto) {
    return {
      success: true,
      message: 'Logged in successfully',
      data: await this.authService.login(dto),
    };
  }

  @Get('me')
  @Can.Anyone()
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get the logged-in admin' })
  me(@CurrentUser() admin: AdminProfile) {
    return {
      success: true,
      message: 'Admin retrieved successfully',
      data: admin,
    };
  }
}
