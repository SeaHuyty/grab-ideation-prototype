import {
  Body,
  Controller,
  Delete,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { Can } from '@nestjs/authorization';
import {
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { SaveShowroomDto } from './dto/save-showroom.dto.js';
import { PartnerCompanyPolicy } from './partner-company.policy.js';
import { ShowroomsService } from './showrooms.service.js';

@ApiTags('Partner companies')
@ApiBearerAuth()
@Can(PartnerCompanyPolicy, 'manage')
@Controller()
export class ShowroomsController {
  constructor(private readonly showrooms: ShowroomsService) {}

  @Post('partner-companies/:id/showrooms')
  @ApiOperation({ summary: 'Add a showroom where drivers collect vehicles' })
  @ApiNotFoundResponse({ description: 'Unknown company' })
  async create(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: SaveShowroomDto,
  ) {
    return {
      success: true,
      message: 'Showroom added',
      data: await this.showrooms.create(id, dto),
    };
  }

  @Patch('showrooms/:id')
  @ApiOperation({ summary: "Edit a showroom's name or address" })
  @ApiNotFoundResponse({ description: 'Unknown showroom' })
  async update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: SaveShowroomDto,
  ) {
    return {
      success: true,
      message: 'Showroom saved',
      data: await this.showrooms.update(id, dto),
    };
  }

  @Delete('showrooms/:id')
  @HttpCode(204)
  @ApiOperation({ summary: 'Remove a showroom no application uses' })
  @ApiNotFoundResponse({ description: 'Unknown showroom' })
  @ApiConflictResponse({ description: 'An application uses it' })
  async remove(@Param('id', ParseUUIDPipe) id: string) {
    await this.showrooms.remove(id);
  }
}
