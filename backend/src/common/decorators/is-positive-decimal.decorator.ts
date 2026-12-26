import { ValidateBy } from 'class-validator';

/**
 * A number above 0 with at most 2 decimal places. `@IsNumber()` can't be used
 * with `maxDecimalPlaces`: it throws on numbers such as 1e-7.
 */
export const IsPositiveDecimal = (max: number) =>
  ValidateBy({
    name: 'isPositiveDecimal',
    validator: {
      validate: (value: unknown) =>
        typeof value === 'number' &&
        value > 0 &&
        value <= max &&
        Math.round(value * 100) / 100 === value,
      defaultMessage: () =>
        `$property must be a number above 0 and up to ${max}, with at most 2 decimal places`,
    },
  });
