import { type Stage, stageNames } from '../lib/loan-applications.ts'

const classes: Record<Stage, { badge: string; dot: string }> = {
  PENDING: { badge: 'bg-amber-100 text-amber-900', dot: 'bg-amber-500' },
  WAITING_PICKUP: { badge: 'bg-sky-100 text-sky-900', dot: 'bg-sky-600' },
  PICKED_UP: { badge: 'bg-brand/10 text-brand-dark', dot: 'bg-brand' },
  REJECTED: { badge: 'bg-red-100 text-red-800', dot: 'bg-red-500' },
}

/** Where an application is, with a coloured dot. */
function StatusBadge({ stage }: { stage: Stage }) {
  const { badge, dot } = classes[stage]
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-xs font-semibold ${badge}`}
    >
      <span aria-hidden="true" className={`size-1.5 rounded-full ${dot}`} />
      {stageNames[stage]}
    </span>
  )
}

export default StatusBadge
