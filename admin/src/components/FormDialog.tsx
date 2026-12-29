import { useEffect, useId, useRef, useState, type ReactNode, type SubmitEvent } from 'react'
import { errorMessage } from '../lib/api.ts'
import type { Language } from '../lib/app-text.ts'
import Button from './Button.tsx'
import PhonePreview from './PhonePreview.tsx'

type Props = {
  title: string
  onSave: (form: FormData) => Promise<void>
  onClose: () => void
  children: ReactNode
  /** Shows the form's current values as in the driver app, in a phone beside the fields. */
  preview?: (form: FormData, language: Language) => ReactNode
}

/** A form over the page. Render it to open it. */
function FormDialog({ title, onSave, onClose, children, preview }: Props) {
  const dialog = useRef<HTMLDialogElement>(null)
  const formElement = useRef<HTMLFormElement>(null)
  const titleId = useId()
  const [error, setError] = useState('')
  const [saving, setSaving] = useState(false)
  /** The form's current values, for the preview. */
  const [values, setValues] = useState(() => new FormData())

  useEffect(() => {
    const element = dialog.current
    element?.showModal()
    // The fields now have their first values, such as those of a saved event.
    if (formElement.current) setValues(new FormData(formElement.current))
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
      // With a preview, it keeps 48 px more free at the bottom, where the taskbar can cover the window.
      className={`m-auto w-full max-w-2xl rounded-xl p-6 backdrop:bg-black/40 ${
        preview ? 'bottom-12 max-h-[calc(100dvh-86px)] lg:max-w-5xl' : ''
      }`}
    >
      <h2 id={titleId} className="text-xl font-bold text-gray-900">
        {title}
      </h2>
      <form
        ref={formElement}
        onSubmit={handleSubmit}
        onChange={preview && ((event) => setValues(new FormData(event.currentTarget)))}
        className={`mt-4 grid grid-cols-[minmax(0,1fr)] gap-y-4 ${
          preview ? 'lg:grid-cols-[minmax(0,1fr)_22rem] lg:grid-rows-[auto_1fr] lg:gap-x-8' : ''
        }`}
      >
        <div className="space-y-4">{children}</div>
        {preview && (
          // Starts beside the dialog's title, so the phone can be larger.
          <div className="lg:sticky lg:top-6 lg:col-start-2 lg:-mt-11 lg:row-span-2 lg:row-start-1 lg:self-start">
            <PhonePreview>{(language) => preview(values, language)}</PhonePreview>
          </div>
        )}
        <div className="space-y-4">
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
        </div>
      </form>
    </dialog>
  )
}

export default FormDialog
