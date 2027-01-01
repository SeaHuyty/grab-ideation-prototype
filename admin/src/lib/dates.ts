/** Formats a date without a time, such as "20 Jan 2027". */
export const dateFormat = new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' })

/** Formats a date without its year, such as "20 Jan". */
export const shortDateFormat = new Intl.DateTimeFormat('en-GB', {
  day: 'numeric',
  month: 'short',
  timeZone: 'UTC',
})

const PHNOM_PENH_OFFSET_MS = 7 * 60 * 60 * 1000 // UTC+7 all year

/** The day a moment falls on in Phnom Penh, as YYYY-MM-DD. */
export const dayInPhnomPenh = (moment: string | number) =>
  new Date(new Date(moment).getTime() + PHNOM_PENH_OFFSET_MS).toISOString().slice(0, 10)

/** Today's date in Phnom Penh, as YYYY-MM-DD. */
export const todayInPhnomPenh = () => dayInPhnomPenh(Date.now())

const DAY_MS = 24 * 60 * 60 * 1000

/** The date some days after a YYYY-MM-DD date, or before it for a negative number. */
export const addDays = (date: string, days: number) =>
  new Date(Date.parse(date) + days * DAY_MS).toISOString().slice(0, 10)
