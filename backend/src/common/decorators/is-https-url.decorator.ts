import { applyDecorators } from '@nestjs/common';
import { IsUrl, MaxLength } from 'class-validator';

/** A full https link. */
export const IsHttpsUrl = () =>
  applyDecorators(
    IsUrl(
      { protocols: ['https'], require_protocol: true },
      { message: '$property must be a link that starts with https://' },
    ),
    MaxLength(2000),
  );
