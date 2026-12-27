import { PartialType } from '@nestjs/swagger';
import { CreateEvVideoDto } from './create-ev-video.dto.js';

/** Only the fields to change. Null clears videoUrl. */
export class UpdateEvVideoDto extends PartialType(CreateEvVideoDto, {
  // Without this, null would pass for the required fields too.
  skipNullProperties: false,
}) {}
