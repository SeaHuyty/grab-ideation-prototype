import { useEffect, useId, useRef, useState, type ReactNode, type SubmitEvent } from 'react'
import { errorMessage } from '../lib/api.ts'
import Button from './Button.tsx'

type Props = {
  title: string
  onSave: (form: FormData) => Promise<void>
  onClose: () => void
  children: ReactNode
}

/** A form over the page. Render it to open it. */
function FormDialog({ title, onSave, onClose, children }: Props) {
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()
  const [error, setError] = useState('')
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    const element = dialog.current
    element?.showModal()
    return () => element?.close()
  }, [])

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)
    setError('')
    setSaving(true)
    try {
      await onSave(form)
      onClose()
    } catch (error) {
      setError(errorMessage(error))
      setSaving(false)
    }
  }

  return (
    <dialog
      ref={dialog}
      aria-labelledby={titleId}
      onCancel={(event) => {
        // Escape
        event.preventDefault()
        if (!saving) onClose()
      }}
      className="m-auto w-full max-w-2xl rounded-xl p-6 backdrop:bg-black/40"
    >
      <h2 id={titleId} className="text-xl font-bold text-gray-900">
        {title}
      </h2>
      <form onSubmit={handleSubmit} className="mt-4 space-y-4">
        {children}
        {error && (
          <p role="alert" className="text-sm font-medium text-red-700">
            {error}
          </p>
        )}
        <div className="flex justify-end gap-3">
          <Button onClick={onClose} disabled={saving}>
            Cancel
          </Button>
          <Button type="submit" variant="primary" disabled={saving}>
            {saving ? 'Saving…' : 'Save'}
          </Button>
        </div>
      </form>
    </dialog>
  )
}

export default FormDialog
