import { addDays, shortDateFormat, todayInPhnomPenh } from './dates.ts'
import type { DriverLoan, PauseReason, Plan } from './loan-repayments.ts'

// Draft rules for missed loan payments, to agree with Grab and the EV partners.
// Change them here. The list, the cards, the popup and the steps box all follow.

export type Tone = 'good' | 'neutral' | 'warning' | 'danger' | 'info'

type Step = {
  /** The step starts at this many missed days, and lasts until the next step. */
  fromDays: number
  label: string
  tone: Tone
  needsStaff: boolean
  /** What happens, for the "Missed payment steps" box. */
  guide: string
  /** What staff do now, for the popup. */
  advice: string
}

const steps: Step[] = [
  {
    fromDays: 0,
    label: 'On track',
    tone: 'good',
    needsStaff: false,
    guide: 'No missed payments',
    advice: 'No missed days. Nothing to do.',
  },
  {
    fromDays: 1,
    label: 'Reminder sent',
    tone: 'neutral',
    needsStaff: false,
    guide: 'Automatic reminder in the app',
    advice: 'No call needed yet.',
  },
  {
    fromDays: 3,
    label: 'Call today',
    tone: 'warning',
    needsStaff: true,
    guide: 'Staff call the driver. Agree a catch-up plan or a short pause (illness, repair)',
    advice: 'Call the driver and agree a plan.',
  },
  {
    fromDays: 7,
    label: 'Final notice sent',
    tone: 'danger',
    needsStaff: true,
    guide: 'Final notice. Staff review the case',
    advice: 'Review the case and try to agree a plan.',
  },
  {
    fromDays: 14,
    label: 'New terms or return',
    tone: 'danger',
    needsStaff: true,
    guide: 'No contact or plan: offer new loan terms or take the vehicle back',
    advice: 'Offer new loan terms or take the vehicle back.',
  },
]

/** From this many missed days, the list says Review instead of Open. */
export const REVIEW_FROM_DAYS = 7

/** During a catch-up plan, drivers pay the normal daily payment times this. */
export const CATCH_UP_TIMES = 2

export const MAX_PAUSE_DAYS = 7

export const pauseReasons: Record<PauseReason, string> = {
  ILLNESS: 'Illness',
  REPAIR: 'Repair',
}

/** The steps for missed payments, each with its days, such as "1–2 days". */
export const missedSteps = steps.slice(1).map((step, index, missed) => {
  const next = missed[index + 1]
  return {
    ...step,
    days: next ? `${step.fromDays}–${next.fromDays - 1} days` : `${step.fromDays}+ days`,
    includes: (days: number) => days >= step.fromDays && (!next || days < next.fromDays),
  }
})

/** Whole cents, because adding decimals such as 1.2 is not exact. */
const roundToCents = (usd: number) => Math.round(usd * 100) / 100

/** The missed days and the amounts of a loan. Paid + owed + left is always the total. */
export function summarize({ days, dailyPaymentUsd, totalUsd }: DriverLoan) {
  const datesWith = (status: 'PAID' | 'MISSED') =>
    Object.keys(days)
      .filter((date) => days[date] === status)
      .toSorted()
  const missedDates = datesWith('MISSED')
  const paidUsd = roundToCents(datesWith('PAID').length * dailyPaymentUsd)
  const owedUsd = roundToCents(missedDates.length * dailyPaymentUsd)
  return {
    missedDates,
    missedDays: missedDates.length,
    paidToday: days[todayInPhnomPenh()] === 'PAID',
    paidUsd,
    owedUsd,
    leftUsd: roundToCents(totalUsd - paidUsd - owedUsd),
  }
}

export const catchUpPaymentUsd = ({ dailyPaymentUsd }: DriverLoan) =>
  roundToCents(dailyPaymentUsd * CATCH_UP_TIMES)

/** The day of the last higher payment. They start tomorrow. */
export const catchUpEndsOn = (loan: DriverLoan) =>
  addDays(todayInPhnomPenh(), Math.ceil(summarize(loan).missedDays / (CATCH_UP_TIMES - 1)))

/** The last day of a pause that starts today. */
export const pauseEndsOn = (days: number) => addDays(todayInPhnomPenh(), days - 1)

/** The agreed plan, or null when there is none or it has ended. */
export const activePlan = ({ plan }: DriverLoan): Plan | null =>
  plan && plan.endsOn >= todayInPhnomPenh() ? plan : null

/** What happens next with a driver. An agreed plan comes before the steps. */
export function nextStep(loan: DriverLoan): Pick<Step, 'label' | 'tone' | 'needsStaff'> {
  const plan = activePlan(loan)
  if (plan) {
    const end = shortDateFormat.format(new Date(plan.endsOn))
    const label =
      plan.type === 'PAUSE'
        ? `Paused to ${end} · ${pauseReasons[plan.reason].toLowerCase()}`
        : `Catch-up to ${end}`
    return { label, tone: 'info', needsStaff: false }
  }
  return missedStep(loan)
}

/** The step for a driver's missed days, without looking at the plan. */
export function missedStep(loan: DriverLoan) {
  const { missedDays } = summarize(loan)
  return steps.findLast(({ fromDays }) => fromDays <= missedDays) ?? steps[0]
}
