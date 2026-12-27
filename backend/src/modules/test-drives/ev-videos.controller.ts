import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { CreateEvVideoDto } from './dto/create-ev-video.dto.js';
import { UpdateEvVideoDto } from './dto/update-ev-video.dto.js';
import { EvVideosService } from './ev-videos.service.js';
import { TestDrivePolicy } from './test-drive.policy.js';

@ApiTags('EV videos')
@ApiBearerAuth()
@Can(TestDrivePolicy, 'manage')
@Controller('ev-videos')
export class EvVideosController {
  constructor(private readonly videos: EvVideosService) {}

  @Get()
  @ApiOperation({ summary: 'All videos, the newest first' })
  async findAll() {
    return {
      success: true,
      message: 'EV videos retrieved successfully',
      data: await this.videos.findAll(),
    };
  }

  @Post()
  @ApiOperation({ summary: 'Add a video' })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  async create(@Body() dto: CreateEvVideoDto) {
    return {
      success: true,
      message: 'EV video created successfully',
      data: await this.videos.create(dto),
    };
  }

  @Patch(':id')
  @ApiOperation({
    summary: 'Edit a video',
    description: 'Send only the fields to change. Null clears videoUrl.',
  })
  @ApiBadRequestResponse({ description: 'A value breaks a rule' })
  @ApiNotFoundResponse({ description: 'Unknown video' })
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateEvVideoDto,
  ) {
    return {
      success: true,
      message: 'EV video updated successfully',
      data: await this.videos.update(id, dto),
    };
  }

  @Delete(':id')
  @HttpCode(204)
  @ApiOperation({ summary: 'Delete a video' })
  @ApiNotFoundResponse({ description: 'Unknown video' })
  async remove(@Param('id', ParseUUIDPipe) id: string) {
    await this.videos.remove(id);
  }
}
