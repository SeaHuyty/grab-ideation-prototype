import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { NormalizeName } from '../../../common/decorators/normalize-name.decorator.js';

/** For adding and for renaming a company. */
export class SavePartnerCompanyDto {
  @ApiProperty({ example: 'BYD', maxLength: 100 })
  @NormalizeName()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  name: string;
}
