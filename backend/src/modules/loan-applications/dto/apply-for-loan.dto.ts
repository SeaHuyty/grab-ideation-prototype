import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString, MaxLength } from 'class-validator';

export class ApplyForLoanDto {
  /** The vehicle's ID in the driver app, such as "wego". */
  @ApiProperty({ example: 'wego' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  vehicleId: string;
}
