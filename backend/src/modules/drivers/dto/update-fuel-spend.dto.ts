import { ApiProperty } from '@nestjs/swagger';
import { IsNumber, Max, Min } from 'class-validator';

export class UpdateFuelSpendDto {
  /** US dollars a day on petrol, diesel or LPG. */
  @ApiProperty({ example: 6.5, minimum: 0.01, maximum: 1000 })
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0.01)
  @Max(1000)
  fuelSpendPerDay: number;
}
