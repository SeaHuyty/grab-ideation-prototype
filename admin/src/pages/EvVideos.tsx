import { useState } from 'react'
import Button from '../components/Button.tsx'
import EmptyState from '../components/EmptyState.tsx'
import { ImageField, LinkField, LocalizedField, TextField } from '../components/Fields.tsx'
import FormDialog from '../components/FormDialog.tsx'
import PageHeader from '../components/PageHeader.tsx'
import VideoPreview from '../components/previews/VideoPreview.tsx'
import { errorMessage } from '../lib/api.ts'
import { readImage, readLocalized, readText } from '../lib/form.ts'
import { deleteVideo, listVideos, saveVideo, type EvVideo } from '../lib/test-drives.ts'
import { useList } from '../lib/use-list.ts'

/** Words in a video's English source, such as "ONiON · EV moto", that tell its vehicle. */
const filters = {
  All: /(?:)/,
  Car: /\bcars?\b/i,
  'Tuk-tuk': /\btuk[\s-]?tuks?\b/i,
  Moto: /\bmoto(s|rbikes?|rcycles?)?\b/i,
}

type Filter = keyof typeof filters

const filterNames = Object.keys(filters) as Filter[]

const filterVideos = (videos: EvVideo[], filter: Filter) =>
  videos.filter(({ source }) => filters[filter].test(source.en))

function VideoForm({ video, onSaved, onClose }: {
  video?: EvVideo
  onSaved: () => Promise<void>
  onClose: () => void
}) {
  async function save(form: FormData) {
    await saveVideo(
      {
        title: readLocalized(form, 'title'),
        source: readLocalized(form, 'source'),
        duration: readText(form, 'duration'),
        thumbnailUrl: await readImage(form, 'thumbnail', video?.thumbnailUrl),
        videoUrl: readText(form, 'videoUrl') || null,
      },
      video?.id,
    )
    await onSaved()
  }

  return (
    <FormDialog
      title={video ? 'Edit video' : 'Add video'}
      onSave={save}
      onClose={onClose}
      preview={(form, language) => (
        <VideoPreview form={form} language={language} thumbnailUrl={video?.thumbnailUrl} />
      )}
    >
      <LocalizedField label="Title" name="title" defaultValue={video?.title} multiline />
      <LocalizedField label="Source and vehicle" name="source" defaultValue={video?.source} />
      <LinkField
        label="Video link"
        name="videoUrl"
        defaultValue={video?.videoUrl ?? ''}
        hint="YouTube, Facebook or TikTok. Without a link, drivers see “Coming soon”."
      />
      <ImageField
        label="Cover image"
        name="thumbnail"
        currentUrl={video?.thumbnailUrl}
        hint="A wide (16:9) image."
        previewClass="aspect-video"
      />
      <TextField
        label="Length"
        name="duration"
        defaultValue={video?.duration}
        placeholder="12:32"
        pattern="(\d{1,2}:[0-5]\d|[0-5]?\d):[0-5]\d"
        title="A length like 12:32 or 1:02:45"
        required
      />
    </FormDialog>
  )
}

function EvVideos() {
  const { items: videos, error, setError, reload } = useList(listVideos)
  /** The video in the form, or 'new'. */
  const [editing, setEditing] = useState<EvVideo | 'new' | null>(null)
  const [busyId, setBusyId] = useState('')
  const [filter, setFilter] = useState<Filter>('All')
  const shownVideos = videos && filterVideos(videos, filter)

  async function remove(video: EvVideo) {
    if (!window.confirm(`Delete "${video.title.en}"? This can't be undone.`)) return
    setBusyId(video.id)
    try {
      await deleteVideo(video.id)
      await reload()
    } catch (error) {
      setError(errorMessage(error))
    } finally {
      setBusyId('')
    }
  }

  const addButton = (
    <Button variant="primary" onClick={() => setEditing('new')}>
      Add video
    </Button>
  )

  return (
    <>
      <PageHeader
        title="EV videos"
        description="Videos in the driver app about electric vehicles."
        action={videos?.length !== 0 && addButton}
      />

      {error && (
        <p role="alert" className="mb-4 text-sm font-medium text-red-700">
          {error}{' '}
          <button type="button" onClick={reload} className="cursor-pointer underline">
            Reload
          </button>
        </p>
      )}
      {!videos && !error && <p className="text-gray-600">Loading…</p>}
      {videos?.length === 0 && (
        <EmptyState
          title="No videos yet"
          description="Videos help drivers see what it is like to switch to an electric vehicle. They show in the driver app."
          action={addButton}
        />
      )}

      {!!videos?.length && (
        <div role="group" aria-label="Filter by vehicle" className="mb-4 flex flex-wrap gap-2">
          {filterNames.map((name) => (
            <button
              key={name}
              type="button"
              aria-pressed={filter === name}
              onClick={() => setFilter(name)}
              className={`cursor-pointer rounded-full border px-4 py-1.5 text-sm font-medium focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand ${
                filter === name
                  ? 'border-brand-dark bg-brand-dark text-white'
                  : 'border-gray-300 bg-white text-gray-700 hover:bg-gray-100'
              }`}
            >
              {name} ({filterVideos(videos, name).length})
            </button>
          ))}
        </div>
      )}
      {!!videos?.length && shownVideos?.length === 0 && (
        <p className="text-gray-600">No videos match this filter.</p>
      )}

      <ul className="grid gap-4 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-4">
        {shownVideos?.map((video) => (
          <li
            key={video.id}
            className="flex flex-col overflow-hidden rounded-xl border border-gray-200 bg-white"
          >
            <div className="relative">
              <img
                src={video.thumbnailUrl}
                alt=""
                className="aspect-video w-full bg-gray-100 object-cover"
              />
              {video.videoUrl && (
                <a
                  href={video.videoUrl}
                  target="_blank"
                  rel="noreferrer"
                  aria-label={`Watch ${video.title.en} (opens in a new tab)`}
                  className="group absolute inset-0 focus-visible:inset-ring-6 focus-visible:inset-ring-white focus-visible:outline-4 focus-visible:-outline-offset-4 focus-visible:outline-brand-dark"
                >
                  <span className="absolute right-2 bottom-2 flex size-9 items-center justify-center rounded-full bg-black/60 text-white group-hover:bg-black/80">
                    <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" className="size-5">
                      <path d="M8 5v14l11-7z" />
                    </svg>
                  </span>
                </a>
              )}
            </div>
            <div className="flex flex-1 flex-col p-3 text-sm text-gray-700">
              <h2 className="line-clamp-2 font-semibold text-gray-900">{video.title.en}</h2>
              <p lang="km" className="line-clamp-2">
                {video.title.km}
              </p>
              <p className="mt-1">
                {video.source.en} · {video.duration}
              </p>
              {!video.videoUrl && <p>No link: drivers see “Coming soon”</p>}
              <div className="mt-auto flex gap-2 pt-3">
                <Button onClick={() => setEditing(video)} aria-label={`Edit ${video.title.en}`}>
                  Edit
                </Button>
                <Button
                  variant="quietDanger"
                  disabled={busyId === video.id}
                  onClick={() => remove(video)}
                  aria-label={`Delete ${video.title.en}`}
                >
                  Delete
                </Button>
              </div>
            </div>
          </li>
        ))}
      </ul>

      {editing && (
        <VideoForm
          video={editing === 'new' ? undefined : editing}
          onSaved={() => {
            // A new video may not match the filter.
            if (editing === 'new') setFilter('All')
            return reload()
          }}
          onClose={() => setEditing(null)}
        />
      )}
    </>
  )
}

export default EvVideos
