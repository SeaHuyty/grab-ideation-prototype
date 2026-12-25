import { Body, Controller, Post } from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AdminPolicy } from './admin.policy.js';
import { AdminsService } from './admins.service.js';
import { CreateAdminDto } from './dto/create-admin.dto.js';

@ApiTags('Admins')
@ApiBearerAuth()
@Controller('admins')
export class AdminsController {
  constructor(private readonly adminsService: AdminsService) {}

  @Post()
  @Can(AdminPolicy, 'create')
  @ApiOperation({ summary: 'Register an admin (super admin only)' })
  async create(@Body() dto: CreateAdminDto) {
    return {
      success: true,
      message: 'Admin created successfully',
      data: await this.adminsService.create(dto),
    };
  }
}
