// Date columns are read and written as midnight UTC.

/** A date column as YYYY-MM-DD. */
export const toDateString = (value: Date) => value.toISOString().slice(0, 10);

/** YYYY-MM-DD for a date column. Keeps null (clear) and undefined (no change). */
export const toDate = (value: string | null | undefined) =>
  value ? new Date(value) : value === undefined ? undefined : null;
