/**
 * The rules of a daily auto-loan's repayments. Dates are days in Phnom Penh,
 * as YYYY-MM-DD, which also sort in date order.
 */

/** Days in a month, for a loan's number of days. */
export const DAYS_PER_MONTH = 30;

/** Grab never takes more than this many daily payments in one day. */
export const MAX_PAYMENTS_PER_DAY = 2;

/** The longest pause staff can agree. */
export const MAX_PAUSE_DAYS = 7;

export function addDays(date: string, days: number): string {
  const day = new Date(`${date}T00:00:00Z`);
  day.setUTCDate(day.getUTCDate() + days);
  return day.toISOString().slice(0, 10);
}

/** A pause agreed with staff, from its first day to its last. */
export interface Pause {
  from: string;
  to: string;
}

export interface LoanFacts {
  startsOn: string;
  today: string;
  dailyPayment: number;
  total: number;
  /** The days paid for, in any order. */
  paidDays: string[];
  /** How many payments the driver made today, for any days. */
  paymentsMadeToday: number;
  pauses: Pause[];
}

export interface LoanDays {
  /** Every day of the loan. */
  totalDays: number;
  paidDays: string[];
  /** Past days without a payment, oldest first. Paused days aren't missed. */
  missedDays: string[];
  /** Past and future days of agreed pauses, oldest first. */
  pausedDays: string[];
  paidToday: boolean;
  /** The days a tap on Pay covers now: today, then the oldest missed day. */
  payNowDays: string[];
  payNowAmount: number;
  paidOff: boolean;
}

const cents = (usd: number) => Math.round(usd * 100) / 100;

export function loanDays(facts: LoanFacts): LoanDays {
  const { startsOn, today, dailyPayment, total } = facts;
  const totalDays = Math.round(total / dailyPayment);
  const lastDay = addDays(startsOn, totalDays - 1);
  const paid = new Set(facts.paidDays);
  const paused = (day: string) =>
    facts.pauses.some(({ from, to }) => from <= day && day <= to);

  const missedDays: string[] = [];
  const pausedDays: string[] = [];
  for (let day = startsOn; day <= lastDay; day = addDays(day, 1)) {
    if (paused(day)) {
      if (!paid.has(day)) pausedDays.push(day);
    } else if (day < today && !paid.has(day)) {
      missedDays.push(day);
    }
    // Only pauses reach past today.
    if (day >= today && !facts.pauses.some(({ to }) => to > day)) break;
  }

  const paidOff = paid.size >= totalDays;
  const paidToday = paid.has(today);
  const todayIsDue =
    !paidToday && today >= startsOn && today <= lastDay && !paused(today);

  // Today, then one missed day: catching up never goes faster than that.
  const candidates = [
    ...(todayIsDue ? [today] : []),
    ...missedDays.slice(0, 1),
  ];
  const room = Math.max(
    0,
    Math.min(
      MAX_PAYMENTS_PER_DAY - facts.paymentsMadeToday,
      totalDays - paid.size,
    ),
  );
  const payNowDays = paidOff ? [] : candidates.slice(0, room);

  return {
    totalDays,
    paidDays: [...paid].sort(),
    missedDays,
    pausedDays,
    paidToday,
    payNowDays,
    payNowAmount: cents(payNowDays.length * dailyPayment),
    paidOff,
  };
}

export interface AutoPayFacts {
  startsOn: string;
  today: string;
  /** The day auto-pay was last turned on. */
  autoPaySince: string;
  dailyPayment: number;
  total: number;
  paidDays: string[];
  pauses: Pause[];
}

/**
 * The days auto-pay takes from the driver's earnings: each unpaid day since
 * it was turned on, up to today. It never pays days missed before, nor
 * paused days, nor more than the loan's days.
 */
export function autoPayDays(facts: AutoPayFacts): string[] {
  const totalDays = Math.round(facts.total / facts.dailyPayment);
  const lastDay = addDays(facts.startsOn, totalDays - 1);
  const paid = new Set(facts.paidDays);
  const from =
    facts.autoPaySince > facts.startsOn ? facts.autoPaySince : facts.startsOn;
  const to = facts.today < lastDay ? facts.today : lastDay;
  const days: string[] = [];
  for (let day = from; day <= to; day = addDays(day, 1)) {
    const paused = facts.pauses.some((p) => p.from <= day && day <= p.to);
    if (!paid.has(day) && !paused) days.push(day);
  }
  return days.slice(0, Math.max(0, totalDays - paid.size));
}
