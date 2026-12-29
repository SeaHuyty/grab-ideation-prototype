import { useState } from 'react'
import Button from '../components/Button.tsx'
import DriverLoanDialog from '../components/DriverLoanDialog.tsx'
import PageHeader from '../components/PageHeader.tsx'
import { downloadCsv } from '../lib/csv.ts'
import { todayInPhnomPenh } from '../lib/dates.ts'
import { listDriverLoans, type DriverLoan } from '../lib/loan-repayments.ts'
import {
  CATCH_UP_TIMES,
  REVIEW_FROM_DAYS,
  missedSteps,
  nextStep,
  summarize,
  type Tone,
} from '../lib/loan-rules.ts'
import { usdFormat } from '../lib/money.ts'
import { useList } from '../lib/use-list.ts'

const badgeClasses: Record<Tone, string> = {
  good: 'bg-brand/10 text-brand-dark',
  neutral: 'bg-gray-200 text-gray-800',
  warning: 'bg-amber-100 text-amber-900',
  danger: 'bg-red-100 text-red-800',
  info: 'bg-blue-100 text-blue-900',
}

const stepTextClasses: Record<Tone, string> = {
  good: 'text-brand-dark',
  neutral: 'text-gray-600',
  warning: 'text-amber-800',
  danger: 'text-red-700',
  info: 'text-blue-800',
}

const cellClass = 'px-2 py-3 first:pl-5 last:pr-5'

const formatDays = (days: number) => `${days} ${days === 1 ? 'day' : 'days'}`

/** A loan with everything the list shows about it. */
const toRow = (loan: DriverLoan) => ({ loan, ...summarize(loan), step: nextStep(loan) })

type Row = ReturnType<typeof toRow>

function Cards({ rows }: { rows: Row[] }) {
  const [reminderStep] = missedSteps
  const paidToday = rows.filter((row) => row.paidToday).length
  const cards = [
    {
      label: 'Active daily loans',
      count: rows.length,
      note: 'WEGO, Chetak and other EVs',
      className: 'text-gray-600',
    },
    {
      label: 'Paid today',
      count: paidToday,
      note: `${rows.length ? Math.round((paidToday / rows.length) * 100) : 0}% of drivers`,
      className: stepTextClasses.good,
    },
    {
      label: `Missed ${reminderStep.days}`,
      count: rows.filter(({ missedDays }) => reminderStep.includes(missedDays)).length,
      note: 'Reminder sent in the app',
      className: stepTextClasses.warning,
    },
    {
      label: 'Need staff action',
      count: rows.filter(({ step }) => step.needsStaff).length,
      note: 'Call, final notice or review',
      className: stepTextClasses.danger,
    },
  ]

  return (
    <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
      {cards.map(({ label, count, note, className }) => (
        <li key={label} className="rounded-xl border border-gray-200 bg-white p-5">
          <h2 className="text-sm text-gray-600">{label}</h2>
          <p className="mt-1 text-3xl font-bold text-gray-900">{count}</p>
          <p className={`mt-1 text-sm ${className}`}>{note}</p>
        </li>
      ))}
    </ul>
  )
}

function LoanTable({ rows, onOpen }: { rows: Row[]; onOpen: (loan: DriverLoan) => void }) {
  return (
    <div className="relative overflow-x-auto">
      <table className="w-full text-left text-sm whitespace-nowrap text-gray-700">
        <thead className="border-b border-gray-200 text-gray-600">
          <tr>
            {['Driver', 'Vehicle', 'Missed', 'Owed', 'Next step'].map((heading) => (
              <th key={heading} scope="col" className={`${cellClass} font-medium`}>
                {heading}
              </th>
            ))}
            <th scope="col" className={cellClass}>
              <span className="sr-only">Open</span>
            </th>
          </tr>
        </thead>
        <tbody className="divide-y divide-gray-200">
          {rows.map(({ loan, missedDays, owedUsd, step }) => {
            const review = missedDays >= REVIEW_FROM_DAYS
            const action = review ? 'Review' : 'Open'
            return (
              <tr key={loan.id}>
                <th scope="row" className={`${cellClass} font-normal`}>
                  <span className="block font-semibold text-gray-900">{loan.driver}</span>
                  <span className="block text-gray-600">{loan.phone}</span>
                </th>
                <td className={cellClass}>{loan.vehicle}</td>
                <td className={`${cellClass} ${missedDays > 0 ? 'font-semibold text-gray-900' : ''}`}>
                  {formatDays(missedDays)}
                </td>
                <td className={cellClass}>{usdFormat.format(owedUsd)}</td>
                <td className={cellClass}>
                  <span
                    className={`rounded-full px-2.5 py-1 text-xs font-semibold ${badgeClasses[step.tone]}`}
                  >
                    {step.label}
                  </span>
                </td>
                <td className={`${cellClass} text-right`}>
                  <Button
                    variant={review ? 'primary' : 'secondary'}
                    onClick={() => onOpen(loan)}
                    aria-label={`${action} ${loan.driver}`}
                  >
                    {action}
                  </Button>
                </td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </div>
  )
}

function StepsBox() {
  return (
    <section
      aria-labelledby="steps-title"
      className="min-w-0 rounded-xl border border-gray-200 bg-white p-5 text-sm"
    >
      <h2 id="steps-title" className="text-lg font-semibold text-gray-900">
        Missed payment steps
      </h2>
      <dl className="mt-3 space-y-3">
        {missedSteps.map(({ days, guide, tone }) => (
          <div key={days} className="grid grid-cols-[5rem_minmax(0,1fr)] gap-2">
            <dt className={`font-semibold ${stepTextClasses[tone]}`}>{days}</dt>
            <dd className="text-gray-700">{guide}</dd>
          </div>
        ))}
      </dl>
      <p className="mt-4 rounded-lg bg-amber-100 p-3 text-amber-900">
        No fines. Catch-up takes at most {CATCH_UP_TIMES} times the daily payment. These are draft
        rules, to agree with Grab and the EV partners.
      </p>
    </section>
  )
}

function saveCsv(rows: Row[]) {
  downloadCsv(`loan-repayments-${todayInPhnomPenh()}.csv`, [
    ['Driver', 'Phone', 'Vehicle', 'Missed days', 'Owed (USD)', 'Next step'],
    ...rows.map(({ loan, missedDays, owedUsd, step }) => [
      loan.driver,
      loan.phone,
      loan.vehicle,
      missedDays,
      owedUsd.toFixed(2),
      step.label,
    ]),
  ])
}

function LoanRepayments() {
  const { items: loans, error, reload } = useList(listDriverLoans)
  const [filter, setFilter] = useState<'missed' | 'all'>('missed')
  const [openId, setOpenId] = useState('')
  const [message, setMessage] = useState('')

  const rows = loans?.map(toRow).toSorted((a, b) => b.missedDays - a.missedDays)
  const missedRows = rows?.filter(({ missedDays }) => missedDays > 0)
  const shownRows = filter === 'missed' ? missedRows : rows
  const openLoan = loans?.find(({ id }) => id === openId)

  function open(loan: DriverLoan) {
    setMessage('')
    setOpenId(loan.id)
  }

  return (
    <>
      <PageHeader
        title="Loan repayments"
        description="Daily payments from Grab earnings. Missed days carry over, with no fine."
        action={
          <div className="flex flex-wrap items-center gap-3">
            <span className="rounded-full bg-gray-200 px-2.5 py-1 text-xs font-semibold text-gray-800">
              Sample data
            </span>
            {shownRows && (
              <Button variant="primary" onClick={() => saveCsv(shownRows)}>
                Download CSV
              </Button>
            )}
          </div>
        }
      />

      {error && (
        <p role="alert" className="mb-4 text-sm font-medium text-red-700">
          {error}{' '}
          <button type="button" onClick={reload} className="cursor-pointer underline">
            Reload
          </button>
        </p>
      )}
      {!loans && !error && <p className="text-gray-600">Loading…</p>}
      <div role="status">
        {message && (
          <p className="mb-4 rounded-lg bg-brand/10 px-4 py-3 text-sm font-medium text-brand-dark">
            {message}
          </p>
        )}
      </div>

      {rows && missedRows && shownRows && (
        <>
          <Cards rows={rows} />
          <div className="mt-4 grid items-start gap-4 xl:grid-cols-[minmax(0,1fr)_17rem]">
            <section
              aria-labelledby="drivers-title"
              className="min-w-0 overflow-hidden rounded-xl border border-gray-200 bg-white"
            >
              <div className="flex flex-wrap items-center justify-between gap-3 p-5">
                <h2 id="drivers-title" className="text-lg font-semibold text-gray-900">
                  Drivers with a loan
                </h2>
                <div role="group" aria-label="Show drivers" className="flex gap-2">
                  {(
                    [
                      ['missed', 'Missed', missedRows.length],
                      ['all', 'All', rows.length],
                    ] as const
                  ).map(([value, label, count]) => (
                    <button
                      key={value}
                      type="button"
                      aria-pressed={filter === value}
                      onClick={() => setFilter(value)}
                      className={`cursor-pointer rounded-full px-3 py-1 text-sm font-medium focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand ${
                        filter === value
                          ? 'bg-brand/10 text-brand-dark'
                          : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                      }`}
                    >
                      {label} {count}
                    </button>
                  ))}
                </div>
              </div>
              {shownRows.length > 0 ? (
                <LoanTable rows={shownRows} onOpen={open} />
              ) : (
                <p className="border-t border-gray-200 px-5 py-10 text-center text-sm text-gray-600">
                  {filter === 'missed' ? 'No missed payments.' : 'No drivers have a loan yet.'}
                </p>
              )}
            </section>
            <StepsBox />
          </div>
        </>
      )}

      {openLoan && (
        <DriverLoanDialog
          loan={openLoan}
          reload={reload}
          onSaved={setMessage}
          onClose={() => setOpenId('')}
        />
      )}
    </>
  )
}

export default LoanRepayments
