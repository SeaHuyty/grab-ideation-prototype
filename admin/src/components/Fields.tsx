import { useEffect, useId, useState, type ComponentProps } from 'react'
import type { LocalizedText } from '../lib/test-drives.ts'

const inputClass =
  'mt-1 block w-full rounded-lg border border-gray-400 bg-white px-3 py-2 text-base text-gray-900 focus:border-brand focus:outline-2 focus:outline-brand'

type TextFieldProps = ComponentProps<'input'> & { label: string; hint?: string }

export function TextField({ label, hint, ...props }: TextFieldProps) {
  const id = useId()
  return (
    <div>
      <label htmlFor={id} className="text-sm font-medium text-gray-900">
        {label}
        {!props.required && <span className="font-normal text-gray-600"> (optional)</span>}
      </label>
      <input
        id={id}
        aria-describedby={hint ? `${id}-hint` : undefined}
        className={inputClass}
        {...props}
      />
      {hint && (
        <p id={`${id}-hint`} className="mt-1 text-sm break-words text-gray-600">
          {hint}
        </p>
      )}
    </div>
  )
}

type SelectFieldProps = ComponentProps<'select'> & { label: string }

/** A choice from a list. Pass the options as children. */
export function SelectField({ label, ...props }: SelectFieldProps) {
  const id = useId()
  return (
    <div>
      <label htmlFor={id} className="text-sm font-medium text-gray-900">
        {label}
        {!props.required && <span className="font-normal text-gray-600"> (optional)</span>}
      </label>
      {/* As tall as the text fields beside it. */}
      <select id={id} className={`${inputClass} h-10.5`} {...props} />
    </div>
  )
}

/** An https link. */
export function LinkField(props: Omit<TextFieldProps, 'type' | 'pattern'>) {
  return (
    <TextField
      type="url"
      pattern="https://.+"
      title="A link that starts with https://"
      placeholder="https://"
      maxLength={2000}
      {...props}
    />
  )
}

const MAX_IMAGE_MB = 5

type ImageFieldProps = {
  label: string
  name: string
  currentUrl?: string
  hint: string
  previewClass: string
}

/** Picks an image to upload. Read it back with `readImage`. */
export function ImageField({ label, name, currentUrl, hint, previewClass }: ImageFieldProps) {
  const id = useId()
  const [chosenUrl, setChosenUrl] = useState('')
  const preview = chosenUrl || currentUrl

  useEffect(() => () => URL.revokeObjectURL(chosenUrl), [chosenUrl])

  return (
    <div>
      <label htmlFor={id} className="text-sm font-medium text-gray-900">
        {label}
      </label>
      <div className="mt-1 flex flex-wrap items-center gap-4">
        {preview && (
          <img
            src={preview}
            alt=""
            className={`h-24 rounded-lg bg-gray-100 object-cover ${previewClass}`}
          />
        )}
        <input
          id={id}
          name={name}
          type="file"
          accept="image/jpeg,image/png,image/webp"
          required={!currentUrl}
          aria-describedby={`${id}-hint`}
          onChange={({ target }) => {
            const file = target.files?.[0]
            const tooLarge = !!file && file.size > MAX_IMAGE_MB * 1024 * 1024
            target.setCustomValidity(tooLarge ? `Choose an image up to ${MAX_IMAGE_MB} MB.` : '')
            setChosenUrl(file ? URL.createObjectURL(file) : '')
          }}
          className="min-w-0 flex-1 text-sm text-gray-700 file:mr-3 file:cursor-pointer file:rounded-lg file:border file:border-solid file:border-gray-300 file:bg-white file:px-4 file:py-2 file:font-semibold file:text-gray-900 hover:file:bg-gray-100"
        />
      </div>
      <p id={`${id}-hint`} className="mt-1 text-sm text-gray-600">
        {hint} JPEG, PNG or WebP, up to {MAX_IMAGE_MB} MB.
      </p>
    </div>
  )
}

type LocalizedFieldProps = {
  label: string
  name: string
  defaultValue?: LocalizedText
  multiline?: boolean
}

/** The same text in English and Khmer. Read it back with `readLocalized`. */
export function LocalizedField({ label, name, defaultValue, multiline }: LocalizedFieldProps) {
  const id = useId()
  const Input = multiline ? 'textarea' : 'input'
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      {(['en', 'km'] as const).map((language) => (
        <div key={language}>
          <label htmlFor={`${id}-${language}`} className="text-sm font-medium text-gray-900">
            {label} ({language === 'en' ? 'English' : 'Khmer'})
          </label>
          <Input
            id={`${id}-${language}`}
            name={`${name}.${language}`}
            lang={language}
            defaultValue={defaultValue?.[language]}
            required
            maxLength={200}
            className={inputClass}
          />
        </div>
      ))}
    </div>
  )
}
