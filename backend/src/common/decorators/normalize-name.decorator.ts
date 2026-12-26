import { Transform } from 'class-transformer';
import { normalizeName } from '../utils/normalize-name.js';

/** Normalizes a DTO's name. Leaves other types for the validators to reject. */
export const NormalizeName = () =>
  Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? normalizeName(value) : value,
  );
