import { Transform } from 'class-transformer';
import { normalizeEmail } from '../utils/normalize-email.js';

/** Normalizes a DTO's email. Leaves other types for the validators to reject. */
export const NormalizeEmail = () =>
  Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? normalizeEmail(value) : value,
  );
