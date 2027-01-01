import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';
import {
  DriverDocumentType,
  RejectionReason,
} from '../../../generated/prisma/client.js';

/**
 * Which fields each reason needs is checked by the service: a document for
 * the document reasons only, and a note for OTHER.
 */
export class RejectLoanApplicationDto {
  /** The app shows a message for it, in the driver's language. */
  @ApiProperty({
    enum: RejectionReason,
    example: RejectionReason.DOCUMENT_EXPIRED,
  })
  @IsEnum(RejectionReason)
  code: RejectionReason;

  /** Which document, for DOCUMENT_EXPIRED and DOCUMENT_NOT_VERIFIED. */
  @ApiPropertyOptional({ enum: DriverDocumentType })
  @IsOptional()
  @IsEnum(DriverDocumentType)
  document?: DriverDocumentType;

  /** Details shown under the message as written. Required for OTHER. */
  @ApiPropertyOptional({ example: 'Your licence expired on 31 Oct 2026.' })
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() || undefined : value,
  )
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}
