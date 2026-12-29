import { addDays, todayInPhnomPenh } from './dates.ts'
import { catchUpEndsOn, pauseEndsOn } from './loan-rules.ts'

export type PauseReason = 'ILLNESS' | 'REPAIR'

/** `endsOn` is the last day of the plan, as YYYY-MM-DD. */
export type Plan =
  | { type: 'CATCH_UP'; endsOn: string }
  | { type: 'PAUSE'; endsOn: string; reason: PauseReason }

export type PlanInput = { type: 'CATCH_UP' } | { type: 'PAUSE'; days: number; reason: PauseReason }

/** A plan can only be agreed with a driver who was reached. */
export type CallInput =
  | { result: 'REACHED'; plan: PlanInput; note: string }
  | { result: 'NO_ANSWER'; note: string }

export type DriverLoan = {
  id: string
  driver: string
  phone: string
  vehicle: string
  dailyPaymentUsd: number
  totalUsd: number
  /** The day of the first payment in Phnom Penh, as YYYY-MM-DD. */
  startedOn: string
  /** What happened on each day so far. Today is missing until it is paid. */
  days: Record<string, 'PAID' | 'MISSED'>
  /** The days with a reminder, first to last. */
  remindersOn: string[]
  plan: Plan | null
  lastCall: { calledOn: string; result: CallInput['result']; note: string } | null
}

// Sample data, until there is an API. Changes are lost when the page is refreshed.

const wego = { vehicle: 'WEGO tuk-tuk', dailyPaymentUsd: 3, totalUsd: 3294 }
const chetak = { vehicle: 'Chetak moto', dailyPaymentUsd: 1.2, totalUsd: 1317.6 }

type Sample = Pick<
  DriverLoan,
  'driver' | 'phone' | 'vehicle' | 'dailyPaymentUsd' | 'totalUsd'
> & {
  /** How many days ago the loan started. */
  age: number
  /** How many days were missed in a row, up to yesterday. */
  missed: number
  paidToday?: boolean
}

function createLoan({ age, missed, paidToday, ...loan }: Sample): DriverLoan {
  const today = todayInPhnomPenh()
  const days: DriverLoan['days'] = {}
  for (let ago = age; ago > 0; ago--) {
    days[addDays(today, -ago)] = ago > missed ? 'PAID' : 'MISSED'
  }
  if (paidToday) days[today] = 'PAID'

  return {
    ...loan,
    id: loan.phone.replaceAll(' ', ''),
    startedOn: addDays(today, -age),
    days,
    // The app reminds the driver on the day after each of the first two missed days.
    remindersOn: [1, 2].filter((day) => day <= missed).map((day) => addDays(today, day - missed)),
    plan: null,
    lastCall: null,
  }
}

let loans: DriverLoan[] = [
  createLoan({ driver: 'Nhem Sophal', phone: '012 555 014', ...chetak, age: 75, missed: 14 }),
  createLoan({ driver: 'Vann Dina', phone: '096 333 707', ...wego, age: 40, missed: 7 }),
  {
    ...createLoan({ driver: 'Pich Sambath', phone: '088 444 919', ...wego, age: 52, missed: 4 }),
    plan: { type: 'PAUSE', endsOn: pauseEndsOn(6), reason: 'REPAIR' },
    lastCall: { calledOn: todayInPhnomPenh(), result: 'REACHED', note: 'Tuk-tuk is in the garage.' },
  },
  createLoan({ driver: 'Mao Sokha', phone: '017 222 303', ...wego, age: 11, missed: 3 }),
  createLoan({ driver: 'Sok Dara', phone: '012 345 678', ...wego, age: 33, missed: 2 }),
  createLoan({ driver: 'Chhay Bora', phone: '015 777 222', ...wego, age: 20, missed: 2 }),
  createLoan({
    driver: 'Chan Vuthy',
    phone: '093 111 404',
    ...wego,
    age: 64,
    missed: 0,
    paidToday: true,
  }),
]

function updateLoan(id: string, change: (loan: DriverLoan) => Partial<DriverLoan>) {
  loans = loans.map((loan) => (loan.id === id ? { ...loan, ...change(loan) } : loan))
}

export const listDriverLoans = async () => loans

/** Saves a call and, if the driver was reached, the agreed plan. Then notifies the driver. */
export async function saveCall(id: string, input: CallInput) {
  updateLoan(id, (loan) => {
    const lastCall = { calledOn: todayInPhnomPenh(), result: input.result, note: input.note }
    // Without an answer, an earlier plan stays.
    if (input.result === 'NO_ANSWER') return { lastCall }

    const plan: Plan =
      input.plan.type === 'CATCH_UP'
        ? { type: 'CATCH_UP', endsOn: catchUpEndsOn(loan) }
        : { type: 'PAUSE', endsOn: pauseEndsOn(input.plan.days), reason: input.plan.reason }
    return { lastCall, plan }
  })
}

export async function sendReminder(id: string) {
  const today = todayInPhnomPenh()
  updateLoan(id, ({ remindersOn }) => ({
    remindersOn: remindersOn.includes(today) ? remindersOn : [...remindersOn, today],
  }))
}
