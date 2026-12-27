import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';
import { IsDateOnly } from '../../../common/decorators/is-date-only.decorator.js';
import { IsHttpsUrl } from '../../../common/decorators/is-https-url.decorator.js';
import { NormalizeName } from '../../../common/decorators/normalize-name.decorator.js';
import {
  IsLocalizedText,
  LocalizedTextDto,
} from '../../../common/dto/localized-text.dto.js';

const TIME = /^([01]\d|2[0-3]):[0-5]\d$/;
const timeMessage = { message: '$property must be a time like 08:00' };

export class CreateTestDriveEventDto {
  @IsLocalizedText()
  title: LocalizedTextDto;

  @ApiProperty({
    example: 'https://example.com/poster.jpg',
    description: 'The banner drivers see: a link to a square image',
  })
  @IsHttpsUrl()
  posterUrl: string;

  @IsLocalizedText()
  place: LocalizedTextDto;

  @ApiProperty({
    example: 'Grab office Phsar Sorya Phnom Penh',
    maxLength: 200,
    description: 'What to search for in Google Maps',
  })
  @NormalizeName()
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  mapsQuery: string;

  @ApiPropertyOptional({
    type: String,
    format: 'date',
    nullable: true,
    example: '2027-01-09',
    description: 'First day. Leave out when only the last day is known',
  })
  @IsOptional()
  @IsDateOnly()
  startsOn?: string | null;

  @ApiProperty({
    format: 'date',
    example: '2027-01-10',
    description: 'Last day in Phnom Penh, today or later',
  })
  @IsDateOnly()
  endsOn: string;

  @ApiProperty({ example: '08:00', description: 'Opening time each day' })
  @Matches(TIME, timeMessage)
  opensAt: string;

  @ApiProperty({ example: '17:00', description: 'Later than opensAt' })
  @Matches(TIME, timeMessage)
  closesAt: string;

  @IsLocalizedText()
  models: LocalizedTextDto;

  @ApiProperty({ example: false })
  @IsBoolean()
  bookingNeeded: boolean;

  @IsLocalizedText()
  bring: LocalizedTextDto;
}
