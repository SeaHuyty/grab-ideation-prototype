import { ValidateBy } from 'class-validator';

const MAX_DATABASE_INTEGER = 2_147_483_647;

/** A whole number above 0 that fits in the database. */
export const IsPositiveInteger = () =>
  ValidateBy({
    name: 'isPositiveInteger',
    validator: {
      validate: (value: unknown) =>
        Number.isInteger(value) &&
        (value as number) > 0 &&
        (value as number) <= MAX_DATABASE_INTEGER,
      defaultMessage: () =>
        `$property must be a whole number above 0 and up to ${MAX_DATABASE_INTEGER}`,
    },
  });
