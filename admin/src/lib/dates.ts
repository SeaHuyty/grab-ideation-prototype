/** Formats a date without a time, such as "20 Jan 2027". */
export const dateFormat = new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' })

const PHNOM_PENH_OFFSET_MS = 7 * 60 * 60 * 1000 // UTC+7 all year

/** Today's date in Phnom Penh, as YYYY-MM-DD. */
export const todayInPhnomPenh = () =>
  new Date(Date.now() + PHNOM_PENH_OFFSET_MS).toISOString().slice(0, 10)
