import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean } from 'class-validator';

export class SetAutoPayDto {
  @ApiProperty({ example: true })
  @IsBoolean()
  on: boolean;
}
