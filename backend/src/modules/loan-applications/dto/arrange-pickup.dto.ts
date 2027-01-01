import { ApiProperty } from '@nestjs/swagger';
import { IsDateString, IsUUID, Matches } from 'class-validator';

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** When and where the driver collects the vehicle: on approval, or later. */
export class ArrangePickupDto {
  /** A day in Phnom Penh, today or later. */
  @ApiProperty({ example: '2027-01-05' })
  @Matches(DAY, { message: 'pickupOn must be a day as YYYY-MM-DD' })
  @IsDateString({ strict: true })
  pickupOn: string;

  /** One of the vehicle's partner company's showrooms. */
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  showroomId: string;
}

export class MarkPickedUpDto {
  /** The day the driver collected the vehicle: from approval to today. */
  @ApiProperty({ example: '2027-01-05' })
  @Matches(DAY, { message: 'pickedUpOn must be a day as YYYY-MM-DD' })
  @IsDateString({ strict: true })
  pickedUpOn: string;
}
