import { useState } from 'react'
import Button from '../components/Button.tsx'
import { ImageField, LinkField, LocalizedField, TextField } from '../components/Fields.tsx'
import FormDialog from '../components/FormDialog.tsx'
import { errorMessage } from '../lib/api.ts'
import { readImage, readLocalized, readText } from '../lib/form.ts'
import { deleteVideo, listVideos, saveVideo, type EvVideo } from '../lib/test-drives.ts'
import { useList } from '../lib/use-list.ts'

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
    <FormDialog title={video ? 'Edit video' : 'Add video'} onSave={save} onClose={onClose}>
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

  return (
    <main className="mx-auto max-w-5xl p-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-3xl font-bold text-gray-900">EV videos</h1>
        <Button variant="primary" onClick={() => setEditing('new')}>
          Add video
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
      {!videos && !error && <p className="mt-6 text-gray-600">Loading…</p>}
      {videos?.length === 0 && <p className="mt-6 text-gray-600">No videos yet.</p>}

      <ul className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {videos?.map((video) => (
          <li
            key={video.id}
            className="flex flex-col overflow-hidden rounded-xl border border-gray-200 bg-white"
          >
            <img
              src={video.thumbnailUrl}
              alt=""
              className="aspect-video w-full bg-gray-100 object-cover"
            />
            <div className="flex flex-1 flex-col p-4 text-sm text-gray-700">
              <h2 className="font-semibold text-gray-900">{video.title.en}</h2>
              <p lang="km">{video.title.km}</p>
              <p className="mt-1">
                {video.source.en} · {video.duration}
              </p>
              {video.videoUrl ? (
                <a
                  href={video.videoUrl}
                  target="_blank"
                  rel="noreferrer"
                  className="font-medium text-brand-dark underline"
                >
                  Watch
                </a>
              ) : (
                <p>No link: drivers see “Coming soon”</p>
              )}
              <div className="mt-auto flex gap-2 pt-3">
                <Button onClick={() => setEditing(video)} aria-label={`Edit ${video.title.en}`}>
                  Edit
                </Button>
                <Button
                  variant="danger"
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
          onSaved={reload}
          onClose={() => setEditing(null)}
        />
      )}
    </main>
  )
}

export default EvVideos
