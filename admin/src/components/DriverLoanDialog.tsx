import { useId, useLayoutEffect, useRef, useState, type SubmitEvent } from 'react'
import { errorMessage } from '../lib/api.ts'
import { dateFormat, shortDateFormat } from '../lib/dates.ts'
import { readText } from '../lib/form.ts'
import {
  saveCall,
  sendReminder,
  type CallInput,
  type DriverLoan,
  type PauseReason,
  type PlanInput,
} from '../lib/loan-repayments.ts'
import {
  MAX_PAUSE_DAYS,
  activePlan,
  catchUpEndsOn,
  catchUpPaymentUsd,
  missedStep,
  nextStep,
  pauseReasons,
  summarize,
  type Tone,
} from '../lib/loan-rules.ts'
import { usdFormat } from '../lib/money.ts'
import Button from './Button.tsx'
import { SelectField, TextField } from './Fields.tsx'
import Icon from './Icon.tsx'
import PaymentCalendar from './PaymentCalendar.tsx'

const listFormat = new Intl.ListFormat('en-GB')

const boxClasses: Record<Tone, string> = {
  good: 'bg-brand/10 text-brand-dark',
  neutral: 'bg-gray-100 text-gray-800',
  warning: 'bg-amber-100 text-amber-900',
  danger: 'bg-red-100 text-red-800',
  info: 'bg-blue-100 text-blue-900',
}

const formatDate = (date: string) => dateFormat.format(new Date(date))
const formatShortDate = (date: string) => shortDateFormat.format(new Date(date))

/** The missed days, such as "3 days missed in a row (26–28 Dec)." */
function describeMissed(dates: string[]) {
  const first = new Date(dates[0])
  const last = new Date(dates[dates.length - 1])
  if (dates.length === 1) return `1 day missed (${shortDateFormat.format(first)}).`
  const range = shortDateFormat.formatRange(first, last)
  const inARow = (last.getTime() - first.getTime()) / (24 * 60 * 60 * 1000) === dates.length - 1
  return `${dates.length} days missed${inARow ? ' in a row' : ''} (${range}).`
}

function describePlan(loan: DriverLoan) {
  const plan = activePlan(loan)
  if (!plan) return missedStep(loan).advice
  const end = formatDate(plan.endsOn)
  return plan.type === 'PAUSE'
    ? `No payments until the end of ${end}. Then payments restart, and the driver catches up.`
    : `The driver pays ${usdFormat.format(catchUpPaymentUsd(loan))} a day until ${end}, then ${usdFormat.format(loan.dailyPaymentUsd)} a day again.`
}

function NextStep({ loan }: { loan: DriverLoan }) {
  const { label, tone } = nextStep(loan)
  const { missedDates } = summarize(loan)
  const { remindersOn, lastCall } = loan
  return (
    <section className={`rounded-xl p-4 text-sm ${boxClasses[tone]}`}>
      <h3 className="font-semibold">Next step · {label}</h3>
      <p className="mt-1">
        {missedDates.length > 0 && `${describeMissed(missedDates)} `}
        {remindersOn.length > 0 &&
          `${remindersOn.length === 1 ? 'Reminder' : 'Reminders'} sent on ${listFormat.format(remindersOn.map(formatShortDate))}. `}
        {describePlan(loan)}
      </p>
      {lastCall && (
        <p className="mt-1 break-words">
          Last call on {formatShortDate(lastCall.calledOn)}:{' '}
          {lastCall.result === 'REACHED' ? 'reached the driver' : 'no answer'}.
          {lastCall.note && ` Note: ${lastCall.note}`}
        </p>
      )}
    </section>
  )
}

function Amount({ label, usd, className }: { label: string; usd: number; className: string }) {
  return (
    <div className={`min-w-0 rounded-lg p-3 ${className}`}>
      <dt className="text-xs">{label}</dt>
      <dd className="mt-0.5 text-lg font-bold">{usdFormat.format(usd)}</dd>
    </div>
  )
}

const legendClass = 'text-sm font-medium text-gray-900'

function PlanOption({ value, title, description, checked, onChoose }: {
  value: PlanInput['type']
  title: string
  description: string
  checked: boolean
  onChoose: (value: PlanInput['type']) => void
}) {
  return (
    <label className="mt-2 flex cursor-pointer items-start gap-3 rounded-xl border border-gray-300 p-3 has-checked:border-brand has-checked:bg-brand/10 has-focus-visible:outline-2 has-focus-visible:outline-brand has-disabled:cursor-not-allowed has-disabled:opacity-50">
      <input
        type="radio"
        name="plan"
        value={value}
        checked={checked}
        onChange={() => onChoose(value)}
        required
        className="mt-0.5 size-4 shrink-0 accent-brand outline-none"
      />
      <span className="text-sm">
        <span className="block font-semibold text-gray-900">{title}</span>
        <span className="block text-gray-600">{description}</span>
      </span>
    </label>
  )
}

type CallResult = CallInput['result']

const callResults: { value: CallResult; label: string }[] = [
  { value: 'REACHED', label: 'Reached the driver' },
  { value: 'NO_ANSWER', label: 'No answer' },
]

/** The call result, the plan and a note. */
function CallFields({ loan, result, onResult }: {
  loan: DriverLoan
  result: CallResult | null
  onResult: (result: CallResult) => void
}) {
  const [plan, setPlan] = useState<PlanInput['type'] | null>(null)
  const reached = result === 'REACHED'
  const daily = usdFormat.format(loan.dailyPaymentUsd)
  const extra = usdFormat.format(catchUpPaymentUsd(loan) - loan.dailyPaymentUsd)
  const owed = usdFormat.format(summarize(loan).owedUsd)

  return (
    <>
      <fieldset>
        <legend className={legendClass}>Call result</legend>
        <div className="mt-2 flex flex-wrap gap-2">
          {callResults.map(({ value, label }) => (
            <label
              key={value}
              className="relative cursor-pointer rounded-full border border-gray-300 px-4 py-2 text-sm font-medium text-gray-900 hover:bg-gray-100 has-checked:border-brand has-checked:bg-brand/10 has-checked:text-brand-dark has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-brand"
            >
              {/* Invisible, but covers the label so the browser's messages point at it. */}
              <input
                type="radio"
                name="result"
                value={value}
                checked={result === value}
                onChange={() => {
                  onResult(value)
                  if (value === 'NO_ANSWER') setPlan(null)
                }}
                required
                className="absolute inset-0 cursor-pointer opacity-0"
              />
              {label}
            </label>
          ))}
        </div>
      </fieldset>

      <fieldset disabled={!reached}>
        <legend className={legendClass}>
          Agree a plan
          {!reached && (
            <span className="font-normal text-gray-600"> (only if you reached the driver)</span>
          )}
        </legend>
        <PlanOption
          value="CATCH_UP"
          title={`Catch-up · ${usdFormat.format(catchUpPaymentUsd(loan))} a day`}
          description={`${daily} + ${extra} until the ${owed} is paid. Back on track by ${formatDate(catchUpEndsOn(loan))}.`}
          checked={plan === 'CATCH_UP'}
          onChoose={setPlan}
        />
        <PlanOption
          value="PAUSE"
          title={`Short pause · up to ${MAX_PAUSE_DAYS} days`}
          description="For illness or repair. Payments restart after the pause, then catch up."
          checked={plan === 'PAUSE'}
          onChoose={setPlan}
        />
        {plan === 'PAUSE' && (
          <div className="mt-3 grid grid-cols-2 gap-3">
            <SelectField label="Days, from today" name="pauseDays" defaultValue="" required>
              <option value="" disabled>
                Choose
              </option>
              {Array.from({ length: MAX_PAUSE_DAYS }, (_, index) => (
                <option key={index} value={index + 1}>
                  {index + 1} {index === 0 ? 'day' : 'days'}
                </option>
              ))}
            </SelectField>
            <SelectField label="Reason" name="pauseReason" defaultValue="" required>
              <option value="" disabled>
                Choose
              </option>
              {Object.entries(pauseReasons).map(([reason, label]) => (
                <option key={reason} value={reason}>
                  {label}
                </option>
              ))}
            </SelectField>
          </div>
        )}
      </fieldset>

      <TextField
        label="Note"
        name="note"
        placeholder="Rain week, fewer trips."
        maxLength={300}
        autoComplete="off"
      />
    </>
  )
}

function readCall(form: FormData): CallInput {
  const note = readText(form, 'note')
  if (readText(form, 'result') === 'NO_ANSWER') return { result: 'NO_ANSWER', note }
  const plan: PlanInput =
    readText(form, 'plan') === 'PAUSE'
      ? {
          type: 'PAUSE',
          days: Number(readText(form, 'pauseDays')),
          reason: readText(form, 'pauseReason') as PauseReason,
        }
      : { type: 'CATCH_UP' }
  return { result: 'REACHED', plan, note }
}

type Props = {
  loan: DriverLoan
  /** Loads the list again after a change. */
  reload: () => Promise<void>
  onSaved: (message: string) => void
  onClose: () => void
}

/** One driver's loan, over the page. Render it to open it. */
function DriverLoanDialog({ loan, reload, onSaved, onClose }: Props) {
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()
  const [result, setResult] = useState<CallResult | null>(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [confirmation, setConfirmation] = useState('')

  const { missedDays, paidUsd, owedUsd, leftUsd } = summarize(loan)

  // A layout effect closes the dialog while it is still on the page.
  // The browser then moves the focus back to the button that opened it.
  useLayoutEffect(() => {
    const element = dialog.current
    element?.showModal()
    return () => element?.close()
  }, [])

  async function run(action: () => Promise<void>) {
    setError('')
    setConfirmation('')
    setBusy(true)
    try {
      await action()
    } catch (error) {
      setError(errorMessage(error))
    } finally {
      setBusy(false)
    }
  }

  function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    const call = readCall(new FormData(event.currentTarget))
    void run(async () => {
      await saveCall(loan.id, call)
      await reload()
      onSaved(
        call.result === 'REACHED'
          ? `Plan saved for ${loan.driver}. The driver was notified.`
          : `Call result saved for ${loan.driver}: no answer.`,
      )
      onClose()
    })
  }

  const remind = () =>
    run(async () => {
      await sendReminder(loan.id)
      await reload()
      setConfirmation(`Reminder sent to ${loan.driver}.`)
    })

  const details = [
    loan.phone,
    `daily loan since ${formatDate(loan.startedOn)}`,
    `${usdFormat.format(loan.dailyPaymentUsd)} a day from Grab earnings`,
    `${usdFormat.format(loan.totalUsd)} in total`,
  ]

  return (
    <dialog
      ref={dialog}
      aria-labelledby={titleId}
      onCancel={(event) => {
        // Escape
        event.preventDefault()
        if (!busy) onClose()
      }}
      className="m-auto w-full max-w-4xl rounded-xl p-4 backdrop:bg-black/40 sm:p-6"
    >
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <h2 id={titleId} className="text-xl font-bold break-words text-gray-900">
            {loan.driver} · {loan.vehicle}
          </h2>
          <p className="mt-1 text-sm text-gray-600">{details.join(' · ')}</p>
        </div>
        <button
          type="button"
          aria-label="Close"
          disabled={busy}
          onClick={onClose}
          className="cursor-pointer rounded-lg p-1.5 text-gray-600 hover:bg-gray-100 focus-visible:outline-2 focus-visible:outline-brand"
        >
          <Icon name="close" />
        </button>
      </div>

      <form onSubmit={handleSubmit}>
        <div className="mt-5 grid items-start gap-6 md:grid-cols-[20rem_minmax(0,1fr)]">
          <div className="min-w-0 space-y-3">
            <dl className="grid grid-cols-3 gap-2">
              <Amount label="Paid" usd={paidUsd} className="bg-brand/10 text-brand-dark" />
              <Amount
                label="Owed"
                usd={owedUsd}
                className={owedUsd > 0 ? 'bg-red-100 text-red-800' : 'bg-gray-100 text-gray-900'}
              />
              <Amount label="Left" usd={leftUsd} className="bg-gray-100 text-gray-900" />
            </dl>
            <PaymentCalendar loan={loan} />
          </div>
          <div className="min-w-0 space-y-4">
            <NextStep loan={loan} />
            {missedDays > 0 && <CallFields loan={loan} result={result} onResult={setResult} />}
          </div>
        </div>

        {error && (
          <p role="alert" className="mt-4 text-sm font-medium text-red-700">
            {error}
          </p>
        )}
        <div className="mt-6 flex flex-wrap items-center gap-3">
          <Button onClick={remind} disabled={busy}>
            Send reminder
          </Button>
          <p role="status" className="text-sm font-medium text-brand-dark">
            {confirmation}
          </p>
          {missedDays > 0 && (
            <Button type="submit" variant="primary" disabled={busy} className="ml-auto">
              {result === 'NO_ANSWER' ? 'Save call result' : 'Save plan & notify driver'}
            </Button>
          )}
        </div>
      </form>
    </dialog>
  )
}

export default DriverLoanDialog
