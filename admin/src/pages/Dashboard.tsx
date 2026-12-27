import { useId, type ReactNode } from 'react'
import { Link } from 'react-router'
import Icon, { type IconName } from '../components/Icon.tsx'
import PageHeader from '../components/PageHeader.tsx'
import { listPartnerCompanies } from '../lib/partner-companies.ts'
import { formatDates, listEvents, listVideos } from '../lib/test-drives.ts'
import { useList } from '../lib/use-list.ts'

/** Open events, the first to end first, as drivers see them. */
const listOpenEvents = async () =>
  (await listEvents())
    .filter(({ status }) => status === 'OPEN')
    .toSorted((a, b) => a.endsOn.localeCompare(b.endsOn))

const linkClass =
  'rounded font-medium text-brand-dark underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand'

type List<T> = ReturnType<typeof useList<T>>

type CountCardProps = {
  label: string
  note: string
  icon: IconName
  list: List<unknown>
  /** The page the card opens, if it has one. */
  to?: string
}

/** How many items a list has. */
function CountCard({ label, note, icon, list: { items, error, reload }, to }: CountCardProps) {
  return (
    <li
      className={`relative flex items-start gap-4 rounded-xl border border-gray-200 bg-white p-5 ${
        to
          ? 'hover:border-brand has-[a:focus-visible]:outline-2 has-[a:focus-visible]:outline-offset-2 has-[a:focus-visible]:outline-brand'
          : ''
      }`}
    >
      <span className="rounded-full bg-brand/10 p-2.5 text-brand-dark">
        <Icon name={icon} />
      </span>
      <div className="min-w-0">
        <h2 className="text-sm text-gray-600">
          {to ? (
            // The link covers the whole card.
            <Link to={to} className="outline-none after:absolute after:inset-0 after:rounded-xl">
              {label}
            </Link>
          ) : (
            label
          )}
        </h2>
        {error ? (
          <p role="alert" className="mt-2 text-sm font-medium text-red-700">
            {error}{' '}
            <button
              type="button"
              onClick={reload}
              aria-label={`Reload ${label}`}
              className="relative z-10 cursor-pointer underline"
            >
              Reload
            </button>
          </p>
        ) : items ? (
          <>
            <p className="mt-1 text-3xl font-bold text-gray-900">{items.length}</p>
            <p className="mt-1 text-sm text-gray-600">{note}</p>
          </>
        ) : (
          <p className="mt-2 text-sm text-gray-600">Loading…</p>
        )}
      </div>
    </li>
  )
}

type PreviewCardProps<T> = {
  title: string
  to: string
  /** What "View all" opens, for screen readers. */
  allLabel: string
  list: List<T>
  limit: number
  empty: ReactNode
  renderItem: (item: T) => ReactNode
}

/** The first few items of a list. */
function PreviewCard<T extends { id: string }>({
  title,
  to,
  allLabel,
  list: { items, error },
  limit,
  empty,
  renderItem,
}: PreviewCardProps<T>) {
  const titleId = useId()
  return (
    <section
      aria-labelledby={titleId}
      className="min-w-0 rounded-xl border border-gray-200 bg-white p-5 text-sm text-gray-600"
    >
      <div className="mb-3 flex items-center justify-between gap-3">
        <h2 id={titleId} className="text-lg font-semibold text-gray-900">
          {title}
        </h2>
        <Link to={to} aria-label={`View all ${allLabel}`} className={linkClass}>
          View all
        </Link>
      </div>
      {error ? (
        <p>This list didn't load. Use Reload in the card above.</p>
      ) : !items ? (
        <p>Loading…</p>
      ) : items.length === 0 ? (
        <p>{empty}</p>
      ) : (
        <ul className="divide-y divide-gray-200">
          {items.slice(0, limit).map((item) => (
            <li key={item.id} className="py-3 first:pt-0 last:pb-0">
              {renderItem(item)}
            </li>
          ))}
        </ul>
      )}
    </section>
  )
}

function Dashboard() {
  const events = useList(listOpenEvents)
  const videos = useList(listVideos)
  const companies = useList(listPartnerCompanies)

  return (
    <>
      <PageHeader title="Dashboard" description="Events, videos and partner companies at a glance." />

      <ul className="grid gap-4 md:grid-cols-3">
        <CountCard
          label="Test drive events"
          note="Open to drivers"
          icon="event"
          list={events}
          to="/test-drive-events"
        />
        <CountCard
          label="EV videos"
          note="Shown in the driver app"
          icon="video"
          list={videos}
          to="/ev-videos"
        />
        <CountCard label="Partner companies" note="In the system" icon="company" list={companies} />
      </ul>

      <div className="mt-4 grid items-start gap-4 md:grid-cols-2">
        <PreviewCard
          title="Open events"
          to="/test-drive-events"
          allLabel="test drive events"
          list={events}
          limit={3}
          empty={
            <>
              No events are open to drivers.{' '}
              <Link to="/test-drive-events" className={linkClass}>
                Add an event
              </Link>
            </>
          }
          renderItem={(event) => (
            <>
              <h3 className="font-semibold text-gray-900">{event.title.en}</h3>
              <p>{event.place.en}</p>
              <p>{formatDates(event)}</p>
            </>
          )}
        />
        <PreviewCard
          title="EV videos"
          to="/ev-videos"
          allLabel="EV videos"
          list={videos}
          limit={4}
          empty={
            <>
              No videos yet.{' '}
              <Link to="/ev-videos" className={linkClass}>
                Add a video
              </Link>
            </>
          }
          renderItem={(video) => (
            <div className="flex items-center gap-3">
              <img
                src={video.thumbnailUrl}
                alt=""
                className="aspect-video w-24 shrink-0 rounded-lg bg-gray-100 object-cover"
              />
              <div className="min-w-0">
                <h3 className="line-clamp-2 font-semibold text-gray-900">{video.title.en}</h3>
                <p>{video.duration}</p>
              </div>
            </div>
          )}
        />
      </div>
    </>
  )
}

export default Dashboard
