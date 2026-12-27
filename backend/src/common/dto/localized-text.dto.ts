import { applyDecorators } from '@nestjs/common';
import { ApiProperty } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsNotEmpty,
  IsObject,
  IsString,
  MaxLength,
  ValidateNested,
} from 'class-validator';

/** Trims each line. Line breaks stay: they control how Khmer titles wrap. */
const NormalizeLines = () =>
  Transform(({ value }: { value: unknown }) =>
    typeof value === 'string'
      ? value
          .normalize('NFC')
          .split(/\r?\n/)
          .map((line) => line.trim().replace(/\s+/g, ' '))
          .join('\n')
          .trim()
      : value,
  );

/** Text shown to drivers, in both of the app's languages. */
export class LocalizedTextDto {
  @ApiProperty({ example: 'Grab head office', maxLength: 200 })
  @NormalizeLines()
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  en: string;

  @ApiProperty({ example: 'ការិយាល័យកណ្តាល Grab', maxLength: 200 })
  @NormalizeLines()
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  km: string;
}

/** A required `LocalizedTextDto` property. */
export const IsLocalizedText = () =>
  applyDecorators(
    ApiProperty({ type: LocalizedTextDto }),
    // ValidateNested alone accepts an empty list.
    IsObject(),
    ValidateNested(),
    Type(() => LocalizedTextDto),
  );
