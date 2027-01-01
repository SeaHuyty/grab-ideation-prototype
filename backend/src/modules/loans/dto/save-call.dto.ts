import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsEnum,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import {
  CallResult,
  LoanPlanType,
  PauseReason,
} from '../../../generated/prisma/client.js';
import { MAX_PAUSE_DAYS } from '../loan-days.js';

export class CallPlanDto {
  @ApiProperty({ enum: LoanPlanType })
  @IsEnum(LoanPlanType)
  type: LoanPlanType;

  /** For a pause: how many days, starting today. */
  @ApiPropertyOptional({ minimum: 1, maximum: MAX_PAUSE_DAYS })
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(MAX_PAUSE_DAYS)
  days?: number;

  /** For a pause. */
  @ApiPropertyOptional({ enum: PauseReason })
  @IsOptional()
  @IsEnum(PauseReason)
  reason?: PauseReason;
}

/**
 * A call with a driver who missed payments. The service checks that a plan
 * comes only with REACHED, and that a pause has its days and reason.
 */
export class SaveCallDto {
  @ApiProperty({ enum: CallResult })
  @IsEnum(CallResult)
  result: CallResult;

  @ApiPropertyOptional({ example: 'Tuk-tuk is in the garage.' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;

  @ApiPropertyOptional({ type: CallPlanDto })
  @IsOptional()
  @ValidateNested()
  @Type(() => CallPlanDto)
  plan?: CallPlanDto;
}
