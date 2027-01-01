import {
  Body,
  Controller,
  Get,
  HttpCode,
  Param,
  Patch,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { CurrentUser } from '@nestjs/authentication';
import { Can } from '@nestjs/authorization';
import {
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import type { AdminProfile } from '../admins/admins.service.js';
import { ArrangePickupDto, MarkPickedUpDto } from './dto/arrange-pickup.dto.js';
import { ListLoanApplicationsDto } from './dto/list-loan-applications.dto.js';
import { RejectLoanApplicationDto } from './dto/reject-loan-application.dto.js';
import { LoanApplicationPolicy } from './loan-application.policy.js';
import { LoanApplicationsService } from './loan-applications.service.js';

@ApiTags('Loan applications')
@ApiBearerAuth()
@Can(LoanApplicationPolicy, 'review')
@Controller('loan-applications')
export class LoanApplicationsController {
  constructor(private readonly applications: LoanApplicationsService) {}

  @Get()
  @ApiOperation({ summary: 'Applications, newest first' })
  async list(@Query() query: ListLoanApplicationsDto) {
    return {
      success: true,
      message: 'Applications retrieved successfully',
      data: await this.applications.list(query.status),
    };
  }

  @Get(':id')
  @ApiOperation({
    summary: 'One application, with the driver and their Grab documents',
  })
  @ApiNotFoundResponse({ description: 'Unknown application' })
  async find(@Param('id', ParseUUIDPipe) id: string) {
    return {
      success: true,
      message: 'Application retrieved successfully',
      data: await this.applications.find(id),
    };
  }

  @Post(':id/approve')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Approve a pending application, with when and where to collect it',
  })
  @ApiNotFoundResponse({ description: 'Unknown application' })
  @ApiConflictResponse({ description: 'Already approved or rejected' })
  async approve(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() admin: AdminProfile,
    @Body() dto: ArrangePickupDto,
  ) {
    return {
      success: true,
      message: 'Application approved',
      data: await this.applications.approve(id, admin, dto),
    };
  }

  @Patch(':id/pickup')
  @ApiOperation({ summary: 'Change when and where the driver collects it' })
  @ApiNotFoundResponse({ description: 'Unknown application' })
  @ApiConflictResponse({ description: 'Not approved, or already picked up' })
  async reschedulePickup(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ArrangePickupDto,
  ) {
    return {
      success: true,
      message: 'Pickup changed',
      data: await this.applications.reschedulePickup(id, dto),
    };
  }

  @Post(':id/picked-up')
  @HttpCode(200)
  @ApiOperation({
    summary:
      'Record the day the driver collected it; the loan starts the next day',
  })
  @ApiNotFoundResponse({ description: 'Unknown application' })
  @ApiConflictResponse({ description: 'Not approved, or already picked up' })
  async markPickedUp(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: MarkPickedUpDto,
  ) {
    return {
      success: true,
      message: 'Marked as picked up',
      data: await this.applications.markPickedUp(id, dto.pickedUpOn),
    };
  }

  @Post(':id/reject')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Reject a pending application, with a reason for the driver',
    description:
      'DOCUMENT_EXPIRED and DOCUMENT_NOT_VERIFIED need `document`; OTHER needs `note`.',
  })
  @ApiNotFoundResponse({ description: 'Unknown application' })
  @ApiConflictResponse({ description: 'Already approved or rejected' })
  async reject(
    @Param('id', ParseUUIDPipe) id: string,
    @CurrentUser() admin: AdminProfile,
    @Body() dto: RejectLoanApplicationDto,
  ) {
    return {
      success: true,
      message: 'Application rejected',
      data: await this.applications.reject(id, admin, dto),
    };
  }
}
