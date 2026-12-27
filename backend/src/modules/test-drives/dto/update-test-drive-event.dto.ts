import { ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { IsBoolean, ValidateIf } from 'class-validator';
import { CreateTestDriveEventDto } from './create-test-drive-event.dto.js';

/** Only the fields to change. Null clears startsOn. */
export class UpdateTestDriveEventDto extends PartialType(
  CreateTestDriveEventDto,
  // Without this, null would pass for the required fields too.
  { skipNullProperties: false },
) {
  @ApiPropertyOptional({
    description: 'True hides the event from drivers; false opens it again',
  })
  @ValidateIf((_, value) => value !== undefined)
  @IsBoolean()
  isClosed?: boolean;
}
