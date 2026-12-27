import { api } from './api.ts'

export type LocalizedText = { en: string; km: string }

export type TestDriveEventInput = {
  title: LocalizedText
  posterUrl: string
  place: LocalizedText
  mapsQuery: string

  startsOn: string | null
  endsOn: string

  opensAt: string
  closesAt: string
  models: LocalizedText
  bookingNeeded: boolean
  bring: LocalizedText
}

export type TestDriveEvent = TestDriveEventInput & {
  id: string
  status: 'OPEN' | 'ENDED' | 'CLOSED'
}

const dateFormat = new Intl.DateTimeFormat('en-GB', { dateStyle: 'medium', timeZone: 'UTC' })

/** The days of an event, such as "Until 20 Jan 2027". */
export function formatDates({ startsOn, endsOn }: TestDriveEvent) {
  const end = new Date(endsOn)
  return startsOn
    ? dateFormat.formatRange(new Date(startsOn), end)
    : `Until ${dateFormat.format(end)}`
}

export type EvVideoInput = {
  title: LocalizedText
  source: LocalizedText

  duration: string
  thumbnailUrl: string
  videoUrl: string | null
}

export type EvVideo = EvVideoInput & { id: string }

/** Uploads a JPEG, PNG or WebP image and returns its link. */
export async function uploadImage(file: File) {
  const body = new FormData()
  body.set('file', file)
  return (await api<{ url: string }>('POST', '/test-drive-images', body)).url
}

export const listEvents = () => api<TestDriveEvent[]>('GET', '/test-drive-events')

/** Adds an event, or edits the one with this ID. */
export const saveEvent = (input: TestDriveEventInput, id?: string) =>
  id
    ? api<TestDriveEvent>('PATCH', `/test-drive-events/${id}`, input)
    : api<TestDriveEvent>('POST', '/test-drive-events', input)

export const setEventClosed = (id: string, isClosed: boolean) =>
  api<TestDriveEvent>('PATCH', `/test-drive-events/${id}`, { isClosed })

export const listVideos = () => api<EvVideo[]>('GET', '/ev-videos')

/** Adds a video, or edits the one with this ID. */
export const saveVideo = (input: EvVideoInput, id?: string) =>
  id
    ? api<EvVideo>('PATCH', `/ev-videos/${id}`, input)
    : api<EvVideo>('POST', '/ev-videos', input)

export const deleteVideo = (id: string) => api<void>('DELETE', `/ev-videos/${id}`)
