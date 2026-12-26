import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsEnum,
  IsISO8601,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';
import { IsPositiveDecimal } from '../../../common/decorators/is-positive-decimal.decorator.js';
import { IsPositiveInteger } from '../../../common/decorators/is-positive-integer.decorator.js';
import { NormalizeName } from '../../../common/decorators/normalize-name.decorator.js';
import { VehicleType } from '../../../generated/prisma/client.js';

// The largest values that fit in the database columns.
const MAX_USD = 99_999_999.99;
const MAX_KWH = 9_999.99;

export class CreateVehicleDto {
  @ApiProperty({ example: 'BYD M6', maxLength: 100 })
  @NormalizeName()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  name: string;

  @ApiProperty({ enum: VehicleType, example: VehicleType.CAR })
  @IsEnum(VehicleType)
  type: VehicleType;

  @ApiProperty({ example: 32900, description: 'Above 0' })
  @IsPositiveDecimal(MAX_USD)
  priceUsd: number;

  @ApiProperty({ type: 'integer', example: 530, minimum: 1 })
  @IsPositiveInteger()
  rangeKm: number;

  @ApiPropertyOptional({
    type: Number,
    nullable: true,
    example: 71.8,
    description: 'Above 0',
  })
  @IsOptional()
  @IsPositiveDecimal(MAX_KWH)
  batteryKwh?: number | null;

  @ApiPropertyOptional({
    type: 'integer',
    nullable: true,
    example: 10,
    minimum: 1,
  })
  @IsOptional()
  @IsPositiveInteger()
  homeChargeHours?: number | null;

  @ApiPropertyOptional({
    type: 'integer',
    nullable: true,
    example: 35,
    minimum: 1,
  })
  @IsOptional()
  @IsPositiveInteger()
  fastChargeMinutes?: number | null;

  @ApiPropertyOptional({
    type: Number,
    nullable: true,
    example: 500,
    description: 'Above 0 and lower than the price. Needs discountEndsOn',
  })
  @IsOptional()
  @IsPositiveDecimal(MAX_USD)
  discountUsd?: number | null;

  @ApiPropertyOptional({
    type: String,
    format: 'date',
    nullable: true,
    example: '2027-12-31',
    description:
      'Last day of the discount in Phnom Penh, today or later. Needs discountUsd',
  })
  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/, {
    message: '$property must be a date like 2027-12-31',
  })
  @IsISO8601({ strict: true }, { message: '$property must be a real date' })
  discountEndsOn?: string | null;
}
