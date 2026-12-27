import { useState } from 'react'
import Button from '../components/Button.tsx'
import { ImageField, LocalizedField, TextField } from '../components/Fields.tsx'
import FormDialog from '../components/FormDialog.tsx'
import { errorMessage } from '../lib/api.ts'
import { readImage, readLocalized, readText } from '../lib/form.ts'
import { listEvents, saveEvent, setEventClosed, type TestDriveEvent } from '../lib/test-drives.ts'
import { useList } from '../lib/use-list.ts'

const statuses = {
  OPEN: { label: 'Open', className: 'bg-green-100 text-green-800' },
  ENDED: { label: 'Ended', className: 'bg-gray-200 text-gray-800' },
  CLOSED: { label: 'Closed', className: 'bg-red-100 text-red-800' },
}

const dateFormat = new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' })

function formatDates({ startsOn, endsOn }: TestDriveEvent) {
  const end = new Date(endsOn)
  return startsOn
    ? dateFormat.formatRange(new Date(startsOn), end)
    : `Until ${dateFormat.format(end)}`
}

const mapsUrl = (query: string) =>
  `https://www.google.com/maps/search/?${new URLSearchParams({ api: '1', query })}`

function EventForm({ event, onSaved, onClose }: {
  event?: TestDriveEvent
  onSaved: () => Promise<void>
  onClose: () => void
}) {
  async function save(form: FormData) {
    await saveEvent(
      {
        title: readLocalized(form, 'title'),
        posterUrl: await readImage(form, 'poster', event?.posterUrl),
        place: readLocalized(form, 'place'),
        mapsQuery: readText(form, 'mapsQuery'),
        startsOn: readText(form, 'startsOn') || null,
        endsOn: readText(form, 'endsOn'),
        opensAt: readText(form, 'opensAt'),
        closesAt: readText(form, 'closesAt'),
        models: readLocalized(form, 'models'),
        bookingNeeded: form.has('bookingNeeded'),
        bring: readLocalized(form, 'bring'),
      },
      event?.id,
    )
    await onSaved()
  }

  return (
    <FormDialog title={event ? 'Edit event' : 'Add event'} onSave={save} onClose={onClose}>
      <LocalizedField label="Title" name="title" defaultValue={event?.title} />
      <ImageField
        label="Banner image"
        name="poster"
        currentUrl={event?.posterUrl}
        hint="A square image. Drivers see it in the event slideshow."
        previewClass="aspect-square"
      />
      <LocalizedField label="Place" name="place" defaultValue={event?.place} />
      <TextField
        label="Google Maps search"
        name="mapsQuery"
        defaultValue={event?.mapsQuery}
        hint="What to search for in Google Maps, such as a place name and city."
        maxLength={200}
        required
      />
      <div className="grid gap-4 sm:grid-cols-2">
        <TextField label="First day" name="startsOn" type="date" defaultValue={event?.startsOn ?? ''} />
        <TextField label="Last day" name="endsOn" type="date" defaultValue={event?.endsOn} required />
        <TextField
          label="Opens at"
          name="opensAt"
          type="time"
          defaultValue={event?.opensAt ?? '08:00'}
          required
        />
        <TextField
          label="Closes at"
          name="closesAt"
          type="time"
          defaultValue={event?.closesAt ?? '17:00'}
          required
        />
      </div>
      <LocalizedField label="Vehicle models" name="models" defaultValue={event?.models} />
      <LocalizedField label="What to bring" name="bring" defaultValue={event?.bring} />
      <label className="flex items-center gap-2 text-sm font-medium text-gray-900">
        <input
          type="checkbox"
          name="bookingNeeded"
          defaultChecked={event?.bookingNeeded}
          className="size-4 accent-brand"
        />
        Drivers need to book
      </label>
    </FormDialog>
  )
}

function TestDriveEvents() {
  const { items: events, error, setError, reload } = useList(listEvents)
  /** The event in the form, or 'new'. */
  const [editing, setEditing] = useState<TestDriveEvent | 'new' | null>(null)
  const [busyId, setBusyId] = useState('')

  async function setClosed(event: TestDriveEvent, isClosed: boolean) {
    if (isClosed && !window.confirm(`Close "${event.title.en}"? Drivers will no longer see it.`)) {
      return
    }
    setBusyId(event.id)
    try {
      await setEventClosed(event.id, isClosed)
      await reload()
    } catch (error) {
      setError(errorMessage(error))
    } finally {
      setBusyId('')
    }
  }

  return (
    <main className="mx-auto max-w-5xl p-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-3xl font-bold text-gray-900">Test drive events</h1>
        <Button variant="primary" onClick={() => setEditing('new')}>
          Add event
        </Button>
      </div>

      {error && (
        <p role="alert" className="mt-4 text-sm font-medium text-red-700">
          {error}{' '}
          <button type="button" onClick={reload} className="cursor-pointer underline">
            Reload
          </button>
        </p>
      )}
      {!events && !error && <p className="mt-6 text-gray-600">Loading…</p>}
      {events?.length === 0 && <p className="mt-6 text-gray-600">No events yet.</p>}

      <ul className="mt-6 space-y-4">
        {events?.map((event) => (
          <li
            key={event.id}
            className="flex flex-col gap-4 rounded-xl border border-gray-200 bg-white p-4 sm:flex-row"
          >
            <img
              src={event.posterUrl}
              alt=""
              className="size-32 shrink-0 rounded-lg bg-gray-100 object-cover"
            />
            <div className="min-w-0 flex-1 text-sm text-gray-700">
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="text-lg font-semibold text-gray-900">{event.title.en}</h2>
                <span
                  className={`rounded-full px-2 py-0.5 text-xs font-semibold ${statuses[event.status].className}`}
                >
                  {statuses[event.status].label}
                </span>
              </div>
              <p lang="km">{event.title.km}</p>
              <p className="mt-2">
                {formatDates(event)} · {event.opensAt}–{event.closesAt}
              </p>
              <p>
                {event.place.en} ·{' '}
                <a
                  href={mapsUrl(event.mapsQuery)}
                  target="_blank"
                  rel="noreferrer"
                  className="font-medium text-brand-dark underline"
                >
                  Open map
                </a>
              </p>
              <p>{event.models.en}</p>
              <p>{event.bookingNeeded ? 'Booking needed' : 'No booking needed'}</p>
            </div>
            <div className="flex shrink-0 gap-2 sm:flex-col">
              <Button onClick={() => setEditing(event)} aria-label={`Edit ${event.title.en}`}>
                Edit
              </Button>
              {event.status === 'CLOSED' ? (
                <Button
                  disabled={busyId === event.id}
                  onClick={() => setClosed(event, false)}
                  aria-label={`Reopen ${event.title.en}`}
                >
                  Reopen
                </Button>
              ) : (
                <Button
                  variant="danger"
                  disabled={busyId === event.id}
                  onClick={() => setClosed(event, true)}
                  aria-label={`Close ${event.title.en}`}
                >
                  Close
                </Button>
              )}
            </div>
          </li>
        ))}
      </ul>

      {editing && (
        <EventForm
          event={editing === 'new' ? undefined : editing}
          onSaved={reload}
          onClose={() => setEditing(null)}
        />
      )}
    </main>
  )
}

export default TestDriveEvents
