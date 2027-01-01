import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
} from '@nestjs/common';
import { CurrentUser } from '@nestjs/authentication';
import { Can } from '@nestjs/authorization';
import {
  ApiBearerAuth,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import type { AdminProfile } from '../admins/admins.service.js';
import { SaveCallDto } from './dto/save-call.dto.js';
import { LoanPolicy } from './loan.policy.js';
import { LoansService } from './loans.service.js';

@ApiTags('Loan repayments')
@ApiBearerAuth()
@Can(LoanPolicy, 'manage')
@Controller('loans')
export class LoansController {
  constructor(private readonly loans: LoansService) {}

  @Get()
  @ApiOperation({ summary: 'Every loan with its paid and missed days' })
  async list() {
    return {
      success: true,
      message: 'Loans retrieved successfully',
      data: await this.loans.list(),
    };
  }

  @Post(':id/calls')
  @ApiOperation({
    summary: 'Save a call; with REACHED, the plan agreed (catch-up or pause)',
  })
  @ApiNotFoundResponse({ description: 'Unknown loan' })
  async saveCall(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() admin: AdminProfile,
    @Body() dto: SaveCallDto,
  ) {
    return {
      success: true,
      message: 'Call saved',
      data: await this.loans.saveCall(id, admin, dto),
    };
  }

  @Post(':id/reminders')
  @ApiOperation({ summary: 'Remind the driver in the app (once a day)' })
  @ApiNotFoundResponse({ description: 'Unknown loan' })
  async sendReminder(@Param('id', ParseUUIDPipe) id: string) {
    return {
      success: true,
      message: 'Reminder sent',
      data: await this.loans.sendReminder(id),
    };
  }
}
