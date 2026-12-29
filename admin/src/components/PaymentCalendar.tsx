import { useState } from 'react'
import { todayInPhnomPenh } from '../lib/dates.ts'
import type { DriverLoan } from '../lib/loan-repayments.ts'
import Icon from './Icon.tsx'

const monthFormat = new Intl.DateTimeFormat('en-GB', {
  month: 'long',
  year: 'numeric',
  timeZone: 'UTC',
})

const weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']

const paidClass = 'bg-brand/10 font-semibold text-brand-dark'
const missedClass = 'bg-red-100 font-semibold text-red-800'
const todayClass = 'ring-2 ring-brand ring-inset font-bold'
const upcomingClass = 'ring-1 ring-gray-300 ring-inset text-gray-600'

const legend = [
  { label: 'Paid', className: paidClass },
  { label: 'Missed', className: missedClass },
  { label: 'Today', className: todayClass },
  { label: 'Upcoming', className: upcomingClass },
]

/** The month some months after a YYYY-MM month, or before it for a negative number. */
function addMonths(month: string, count: number) {
  const date = new Date(month)
  date.setUTCMonth(date.getUTCMonth() + count)
  return date.toISOString().slice(0, 7)
}

/** The weeks of a YYYY-MM month from Sunday, with null for days outside the month. */
function weeksOf(month: string) {
  const firstWeekday = new Date(month).getUTCDay()
  const dayCount = Math.round(
    (Date.parse(addMonths(month, 1)) - Date.parse(month)) / (24 * 60 * 60 * 1000),
  )
  return Array.from({ length: Math.ceil((firstWeekday + dayCount) / 7) }, (_, week) =>
    weekdays.map((_, weekday) => {
      const day = week * 7 + weekday - firstWeekday + 1
      return day >= 1 && day <= dayCount ? `${month}-${String(day).padStart(2, '0')}` : null
    }),
  )
}

function Day({ date, status }: { date: string; status?: 'PAID' | 'MISSED' }) {
  const today = todayInPhnomPenh()
  const states = [
    date === today && { label: 'today', className: todayClass },
    status === 'PAID' && { label: 'paid', className: paidClass },
    status === 'MISSED' && { label: 'missed', className: missedClass },
    date > today && { label: 'upcoming', className: upcomingClass },
  ].filter((state) => !!state)

  return (
    <span
      className={`mx-auto flex size-7 items-center justify-center rounded-full ${
        states.map(({ className }) => className).join(' ') || 'text-gray-500'
      }`}
    >
      {Number(date.slice(8))}
      {states.length > 0 && (
        <span className="sr-only">, {states.map(({ label }) => label).join(', ')}</span>
      )}
    </span>
  )
}

const arrowClass =
  'cursor-pointer rounded-lg p-1 text-gray-700 hover:bg-gray-100 focus-visible:outline-2 focus-visible:outline-brand disabled:cursor-default disabled:opacity-30'

/** The payments of a loan, one month at a time, from its first month to this month. */
function PaymentCalendar({ loan }: { loan: DriverLoan }) {
  const thisMonth = todayInPhnomPenh().slice(0, 7)
  const [month, setMonth] = useState(thisMonth)

  return (
    <section aria-label="Payment calendar" className="rounded-xl border border-gray-200 p-3">
      <div className="flex items-center justify-between">
        <button
          type="button"
          aria-label="Previous month"
          disabled={month <= loan.startedOn.slice(0, 7)}
          onClick={() => setMonth(addMonths(month, -1))}
          className={arrowClass}
        >
          <Icon name="previous" />
        </button>
        <h3 aria-live="polite" className="text-sm font-semibold text-gray-900">
          {monthFormat.format(new Date(month))}
        </h3>
        <button
          type="button"
          aria-label="Next month"
          disabled={month >= thisMonth}
          onClick={() => setMonth(addMonths(month, 1))}
          className={arrowClass}
        >
          <Icon name="next" />
        </button>
      </div>

      <table className="mt-2 w-full table-fixed text-center text-xs">
        <thead className="text-gray-600">
          <tr>
            {weekdays.map((weekday) => (
              <th key={weekday} scope="col" abbr={weekday} className="py-1 font-normal">
                {weekday[0]}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {weeksOf(month).map((week, index) => (
            <tr key={index}>
              {week.map((date, weekday) => (
                <td key={weekday} className="py-0.5">
                  {date && <Day date={date} status={loan.days[date]} />}
                </td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>

      <ul className="mt-3 flex flex-wrap gap-x-4 gap-y-1 text-xs text-gray-600">
        {legend.map(({ label, className }) => (
          <li key={label} className="flex items-center gap-1.5">
            <span className={`size-3 rounded-full ${className}`} />
            {label}
          </li>
        ))}
      </ul>
    </section>
  )
}

export default PaymentCalendar
