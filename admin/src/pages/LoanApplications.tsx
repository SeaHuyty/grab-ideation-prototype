import { useState } from 'react'
import Button from '../components/Button.tsx'
import Icon, { type IconName } from '../components/Icon.tsx'
import LoanApplicationDialog from '../components/LoanApplicationDialog.tsx'
import PageHeader from '../components/PageHeader.tsx'
import StatusBadge from '../components/StatusBadge.tsx'
import { dateFormat, shortDateFormat } from '../lib/dates.ts'
import {
  initials,
  type LoanApplication,
  listLoanApplications,
  type Stage,
  stageNames,
  stageOf,
  timeAgo,
} from '../lib/loan-applications.ts'
import { usdFormat } from '../lib/money.ts'
import { useList } from '../lib/use-list.ts'

const cellClass = 'px-3 py-3.5 first:pl-5 last:pr-5'

type Filter = Stage | 'ALL'

const filters: Filter[] = ['ALL', 'PENDING', 'WAITING_PICKUP', 'PICKED_UP', 'REJECTED']

type CardProps = {
  label: string
  count: number
  note: string
  icon: IconName
  /** Stands out, for what needs staff. */
  highlight?: boolean
  iconClass: string
}

function SummaryCard({ label, count, note, icon, highlight, iconClass }: CardProps) {
  return (
    <li
      className={`flex items-start gap-4 rounded-xl border bg-white p-5 ${
        highlight ? 'border-amber-300 ring-1 ring-amber-200' : 'border-gray-200'
      }`}
    >
      <span className={`rounded-full p-2.5 ${iconClass}`}>
        <Icon name={icon} />
      </span>
      <div className="min-w-0">
        <h2 className="text-sm text-gray-600">{label}</h2>
        <p className="mt-1 text-3xl font-bold text-gray-900">{count}</p>
        <p className="mt-1 truncate text-sm text-gray-600">{note}</p>
      </div>
    </li>
  )
}

function SummaryCards({ applications }: { applications: LoanApplication[] }) {
  const of = (stage: Stage) => applications.filter((a) => stageOf(a) === stage)
  const waiting = of('PENDING')
  // The list is newest first, so the oldest waiting one is last.
  const oldest = waiting.at(-1)
  const toCollect = of('WAITING_PICKUP')
  const next = toCollect
    .map((a) => a.pickup?.on)
    .filter((day) => day !== undefined)
    .sort()[0]
  const pickedUp = of('PICKED_UP')

  return (
    <ul className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
      <SummaryCard
        label="Waiting for review"
        count={waiting.length}
        note={oldest ? `Oldest applied ${timeAgo(oldest.appliedAt)}` : 'Nothing to review'}
        icon="clock"
        highlight={waiting.length > 0}
        iconClass="bg-amber-100 text-amber-800"
      />
      <SummaryCard
        label="Waiting for pickup"
        count={toCollect.length}
        note={next ? `Next pickup ${shortDateFormat.format(new Date(next))}` : 'No pickups arranged'}
        icon="event"
        iconClass="bg-sky-100 text-sky-800"
      />
      <SummaryCard
        label="Picked up"
        count={pickedUp.length}
        note={`${usdFormat.format(
          pickedUp.reduce((sum, a) => sum + a.dailyPayment, 0),
        )} a day from earnings`}
        icon="check"
        iconClass="bg-brand/10 text-brand-dark"
      />
      <SummaryCard
        label="Rejected"
        count={of('REJECTED').length}
        note="The driver sees the reason"
        icon="close"
        iconClass="bg-red-100 text-red-700"
      />
    </ul>
  )
}

function ApplicationTable({
  applications,
  onOpen,
}: {
  applications: LoanApplication[]
  onOpen: (application: LoanApplication) => void
}) {
  return (
    <div className="relative overflow-x-auto">
      <table className="w-full text-left text-sm whitespace-nowrap text-gray-700">
        <thead className="border-y border-gray-200 bg-gray-50 text-xs tracking-wide text-gray-600 uppercase">
          <tr>
            {['Driver', 'Vehicle', 'Daily payment', 'Applied', 'Status'].map((heading) => (
              <th key={heading} scope="col" className={`${cellClass} py-2.5 font-medium`}>
                {heading}
              </th>
            ))}
            <th scope="col" className={cellClass}>
              <span className="sr-only">Open</span>
            </th>
          </tr>
        </thead>
        <tbody className="divide-y divide-gray-200">
          {applications.map((application) => {
            const pending = application.status === 'PENDING'
            const action = pending ? 'Review' : 'View'
            return (
              <tr
                key={application.id}
                className={pending ? 'bg-amber-50/60 hover:bg-amber-50' : 'hover:bg-gray-50'}
              >
                <th scope="row" className={`${cellClass} font-normal`}>
                  <div className="flex items-center gap-3">
                    <span
                      aria-hidden="true"
                      className="flex size-9 shrink-0 items-center justify-center rounded-full bg-brand/10 text-sm font-bold text-brand-dark"
                    >
                      {initials(application.driver.name)}
                    </span>
                    <span>
                      <span className="block font-semibold text-gray-900">
                        {application.driver.name}
                      </span>
                      <span className="block text-gray-600">{application.driver.phone}</span>
                    </span>
                  </div>
                </th>
                <td className={cellClass}>
                  <span className="block font-medium text-gray-900">
                    {application.vehicle.name}
                  </span>
                  <span className="block text-gray-600">Daily auto-loan</span>
                </td>
                <td className={cellClass}>
                  <span className="block font-semibold text-gray-900">
                    {usdFormat.format(application.dailyPayment)} a day
                  </span>
                  <span className="block text-gray-600">{application.termMonths} months</span>
                </td>
                <td className={cellClass}>
                  <span className="block text-gray-900">{timeAgo(application.appliedAt)}</span>
                  <span className="block text-gray-600">
                    {dateFormat.format(new Date(application.appliedAt))}
                  </span>
                </td>
                <td className={cellClass}>
                  <StatusBadge stage={stageOf(application)} />
                  <PickupNote application={application} />
                </td>
                <td className={`${cellClass} text-right`}>
                  <Button
                    variant={pending ? 'primary' : 'secondary'}
                    onClick={() => onOpen(application)}
                    aria-label={`${action} ${application.driver.name}`}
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

/** When and where the driver collects, under the status. */
function PickupNote({ application }: { application: LoanApplication }) {
  const { pickup, pickedUpOn } = application
  if (pickedUpOn) {
    return (
      <span className="mt-1 block text-gray-600">
        {shortDateFormat.format(new Date(pickedUpOn))}
        {pickup && ` · ${pickup.showroom.name}`}
      </span>
    )
  }
  if (!pickup) return null
  return (
    <span className="mt-1 block text-gray-600">
      {shortDateFormat.format(new Date(pickup.on))} · {pickup.showroom.name}
    </span>
  )
}

function Empty({ filter }: { filter: Filter }) {
  return (
    <div className="flex flex-col items-center border-t border-gray-200 px-5 py-12 text-center">
      <span className="rounded-full bg-gray-100 p-3 text-gray-600">
        <Icon name="document" />
      </span>
      <p className="mt-3 font-semibold text-gray-900">
        {filter === 'ALL'
          ? 'No applications yet'
          : `No applications ${stageNames[filter].toLowerCase()}`}
      </p>
      <p className="mt-1 max-w-sm text-sm text-gray-600">
        {filter === 'ALL'
          ? 'When a driver applies for a daily auto-loan in the app, it shows here.'
          : 'Choose another status to see other applications.'}
      </p>
    </div>
  )
}

function LoanApplications() {
  const { items: applications, error, reload } = useList(listLoanApplications)
  const [filter, setFilter] = useState<Filter>('ALL')
  const [openId, setOpenId] = useState('')
  const [message, setMessage] = useState('')

  const count = (status: Filter) =>
    applications?.filter((a) => status === 'ALL' || stageOf(a) === status).length ?? 0
  const shown = applications?.filter((a) => filter === 'ALL' || stageOf(a) === filter)
  const openApplication = applications?.find(({ id }) => id === openId)

  function open(application: LoanApplication) {
    setMessage('')
    setOpenId(application.id)
  }

  return (
    <>
      <PageHeader
        title="Loan applications"
        description="Drivers' daily auto-loan applications. Check the driver's Grab documents, approve or reject, then arrange the pickup. The loan starts the day after the driver collects the vehicle."
      />

      {error && (
        <p role="alert" className="mb-4 text-sm font-medium text-red-700">
          {error}{' '}
          <button type="button" onClick={reload} className="cursor-pointer underline">
            Reload
          </button>
        </p>
      )}
      {!applications && !error && <p className="text-gray-600">Loading…</p>}
      <div role="status">
        {message && (
          <p className="mb-4 flex items-center gap-2 rounded-lg bg-brand/10 px-4 py-3 text-sm font-medium text-brand-dark">
            <Icon name="check" />
            {message}
          </p>
        )}
      </div>

      {applications && shown && (
        <>
          <SummaryCards applications={applications} />
          <section
            aria-labelledby="applications-title"
            className="min-w-0 overflow-hidden rounded-xl border border-gray-200 bg-white"
          >
            <div className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
              <h2 id="applications-title" className="text-lg font-semibold text-gray-900">
                Applications
              </h2>
              <label className="flex items-center gap-2 text-sm font-medium text-gray-900">
                Show
                <select
                  value={filter}
                  onChange={(event) => setFilter(event.target.value as Filter)}
                  className="cursor-pointer rounded-lg border border-gray-400 bg-white px-3 py-1.5 text-sm text-gray-900 focus:border-brand focus:outline-2 focus:outline-brand"
                >
                  {filters.map((value) => (
                    <option key={value} value={value}>
                      {value === 'ALL' ? 'All' : stageNames[value]} ({count(value)})
                    </option>
                  ))}
                </select>
              </label>
            </div>
            {shown.length > 0 ? (
              <ApplicationTable applications={shown} onOpen={open} />
            ) : (
              <Empty filter={filter} />
            )}
          </section>
        </>
      )}

      {openApplication && (
        <LoanApplicationDialog
          application={openApplication}
          reload={reload}
          onDecided={setMessage}
          onClose={() => setOpenId('')}
        />
      )}
    </>
  )
}

export default LoanApplications
