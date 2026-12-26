const PHNOM_PENH_OFFSET_MS = 7 * 60 * 60 * 1000; // UTC+7 all year

/** Today's date in Phnom Penh, as YYYY-MM-DD. */
export function todayInPhnomPenh(): string {
  return new Date(Date.now() + PHNOM_PENH_OFFSET_MS).toISOString().slice(0, 10);
}
