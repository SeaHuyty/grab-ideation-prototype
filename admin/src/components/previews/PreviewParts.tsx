import { useEffect, useRef, useState } from 'react'

/** The header of a screen in the app. It stays in place while the screen scrolls. */
export function PreviewHeader({ title }: { title: string }) {
  return (
    <div className="sticky top-0 z-10 flex h-16 items-center justify-center bg-white px-14 text-[#1c1c1c]">
      <svg
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        aria-hidden="true"
        className="absolute left-4 size-6"
      >
        <path d="M15 5l-7 7 7 7" />
      </svg>
      <p className="truncate text-base/6 font-semibold [&:lang(km)]:text-lg/6.75">
        <PreviewText text={title} />
      </p>
    </div>
  )
}

/** Text from the form, or a light bar while it is empty. */
export function PreviewText({ text, barClass = 'w-24' }: { text: string; barClass?: string }) {
  return (
    text || (
      <span
        aria-hidden="true"
        className={`inline-block h-[0.8em] max-w-full rounded bg-gray-200 align-middle ${barClass}`}
      />
    )
  )
}

/** Marks the place of an image. */
export function ImageIcon() {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className="size-8"
    >
      <path d="M4 5h16v14H4zM4 16l5-5 4 4 2-2 5 5M15 9h.01" />
    </svg>
  )
}

type PreviewImageProps = {
  /** The form's image field. */
  file: FormDataEntryValue | null
  /** The saved image, shown until another one is chosen. */
  currentUrl?: string
  className: string
}

/** The chosen image, or a light placeholder. */
export function PreviewImage({ file, currentUrl, className }: PreviewImageProps) {
  const image = useRef<HTMLImageElement>(null)
  // Without a chosen image, the form has an empty file.
  const source = file instanceof File && file.size > 0 ? file : currentUrl
  /** The last image that could not be shown. */
  const [failed, setFailed] = useState<typeof source>()

  useEffect(() => {
    if (!image.current || !source) return
    if (typeof source === 'string') {
      image.current.src = source
      return
    }
    const fileUrl = URL.createObjectURL(source)
    image.current.src = fileUrl
    return () => URL.revokeObjectURL(fileUrl)
  }, [source])

  if (source && source !== failed) {
    return (
      <img
        ref={image}
        alt=""
        draggable={false}
        onError={() => setFailed(source)}
        className={`w-full object-cover ${className}`}
      />
    )
  }
  return (
    <div
      aria-hidden="true"
      className={`flex w-full items-center justify-center bg-gray-200 text-gray-400 ${className}`}
    >
      <ImageIcon />
    </div>
  )
}
