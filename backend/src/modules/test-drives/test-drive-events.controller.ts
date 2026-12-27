import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { CreateTestDriveEventDto } from './dto/create-test-drive-event.dto.js';
import { UpdateTestDriveEventDto } from './dto/update-test-drive-event.dto.js';
import { TestDriveEventsService } from './test-drive-events.service.js';
import { TestDrivePolicy } from './test-drive.policy.js';

@ApiTags('Test drive events')
@ApiBearerAuth()
@Can(TestDrivePolicy, 'manage')
@Controller('test-drive-events')
export class TestDriveEventsController {
  constructor(private readonly events: TestDriveEventsService) {}

  @Get()
  @ApiOperation({ summary: 'All events, also closed and ended ones' })
  async findAll() {
    return {
      success: true,
      message: 'Test drive events retrieved successfully',
      data: await this.events.findAll(),
    };
  }

  @Post()
  @ApiOperation({ summary: 'Add an event' })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  async create(@Body() dto: CreateTestDriveEventDto) {
    return {
      success: true,
      message: 'Test drive event created successfully',
      data: await this.events.create(dto),
    };
  }

  @Patch(':id')
  @ApiOperation({
    summary: 'Edit, close or reopen an event',
    description:
      'Send only the fields to change. Null clears startsOn. isClosed closes or reopens the event.',
  })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  @ApiNotFoundResponse({ description: 'Unknown event' })
  @ApiConflictResponse({
    description: 'Someone else changed the event at the same time',
  })
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateTestDriveEventDto,
  ) {
    return {
      success: true,
      message: 'Test drive event updated successfully',
      data: await this.events.update(id, dto),
    };
  }
}
