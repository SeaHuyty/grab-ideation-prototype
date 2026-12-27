import { applyDecorators } from '@nestjs/common';
import { IsISO8601, Matches } from 'class-validator';

/** A real date without a time, such as 2027-12-31. */
export const IsDateOnly = () =>
  applyDecorators(
    Matches(/^\d{4}-\d{2}-\d{2}$/, {
      message: '$property must be a date like 2027-12-31',
    }),
    IsISO8601({ strict: true }, { message: '$property must be a real date' }),
  );
