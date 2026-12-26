import { PartialType } from '@nestjs/swagger';
import { CreateVehicleDto } from './create-vehicle.dto.js';

/** Only the fields to change. Null clears an optional field. */
export class UpdateVehicleDto extends PartialType(CreateVehicleDto, {
  // Without this, null would pass for the required fields too.
  skipNullProperties: false,
}) {}
