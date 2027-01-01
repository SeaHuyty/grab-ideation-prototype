import { type ApplicationStatus, statusNames } from '../lib/loan-applications.ts'

const classes: Record<ApplicationStatus, { badge: string; dot: string }> = {
  PENDING: { badge: 'bg-amber-100 text-amber-900', dot: 'bg-amber-500' },
  APPROVED: { badge: 'bg-brand/10 text-brand-dark', dot: 'bg-brand' },
  REJECTED: { badge: 'bg-red-100 text-red-800', dot: 'bg-red-500' },
}

/** An application's status, with a coloured dot. */
function StatusBadge({ status }: { status: ApplicationStatus }) {
  const { badge, dot } = classes[status]
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${badge}`}
    >
      <span aria-hidden="true" className={`size-1.5 rounded-full ${dot}`} />
      {statusNames[status]}
    </span>
  )
}

export default StatusBadge
