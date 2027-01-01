import { api } from './api.ts'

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
  /** Takes each day's payment from the driver's earnings. Off, the driver pays in the app. */
  autoPay: boolean
  lastCall: { calledOn: string; result: CallInput['result']; note: string } | null
}

// The backend keeps the loans and applies the rules: which days are missed,
// when a plan ends, and how long a pause can be.

export const listDriverLoans = () => api<DriverLoan[]>('GET', '/loans')

/** Saves a call and, if the driver was reached, the agreed plan. Then notifies the driver. */
export const saveCall = (id: string, input: CallInput) =>
  api<DriverLoan>('POST', `/loans/${id}/calls`, input)

export const sendReminder = (id: string) => api<DriverLoan>('POST', `/loans/${id}/reminders`)
