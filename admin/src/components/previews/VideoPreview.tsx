import { appText, type Language } from '../../lib/app-text.ts'
import { readLocalized, readText } from '../../lib/form.ts'
import { PreviewHeader, PreviewImage, PreviewText } from './PreviewParts.tsx'

/**
 * Light blocks for the title, the card and the event slideshow above the videos. They are a bit
 * lower than in the app, so the video shows without scrolling.
 */
function PartsAbove() {
  return (
    <div aria-hidden="true" className="space-y-4 *:rounded-xl *:bg-gray-100">
      <div className="h-7 w-48" />
      <div className="h-18" />
      <div className="mx-auto h-54 w-60" />
    </div>
  )
}

/** A light card for the next video, cut off by the edge of the screen. */
function NextCard() {
  return (
    <div
      aria-hidden="true"
      className="w-62.5 shrink-0 overflow-hidden rounded-xl border border-[#e6e6e6]"
    >
      <div className="aspect-video bg-gray-100" />
      <div className="space-y-2 p-[11px]">
        <div className="h-3 rounded bg-gray-100" />
        <div className="h-3 w-1/2 rounded bg-gray-100" />
      </div>
    </div>
  )
}

/** An EV video on the test drive events screen of the driver app. */
function VideoPreview({ form, language, thumbnailUrl }: {
  form: FormData
  language: Language
  thumbnailUrl?: string
}) {
  const text = appText[language]

  return (
    <div className="**:font-app">
      <PreviewHeader title={text.testDriveHeader} />
      <div className="space-y-4 px-4 pt-2 pb-4">
        <PartsAbove />
        <p className="text-[17px]/[1.18] font-bold text-[#1c1c1c]">{text.testDriveStories}</p>
        <div className="flex gap-3 overflow-hidden">
          {/* As wide as in the app, so the text is cut in the same place. */}
          <div className="w-62.5 shrink-0 overflow-hidden rounded-xl border border-[#e6e6e6]">
            <div className="relative">
              <PreviewImage
                file={form.get('thumbnail')}
                currentUrl={thumbnailUrl}
                className="aspect-video"
              />
              <p className="absolute right-1.5 bottom-1.5 flex items-center gap-px rounded-[5px] bg-black/75 py-0.5 pr-1.5 pl-[3px] text-[11px]/[15px] font-medium text-white">
                <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" className="size-3.5">
                  <path d="M8 5v14l11-7z" />
                </svg>
                <PreviewText text={readText(form, 'duration')} barClass="w-7" />
              </p>
            </div>
            <div className="space-y-0.5 px-[11px] pt-[9px] pb-[11px]">
              {/* The app keeps the line breaks of a title. */}
              <p className="line-clamp-2 text-[13px]/[18px] font-semibold wrap-break-word whitespace-pre-line text-[#1c1c1c]">
                <PreviewText text={readLocalized(form, 'title')[language]} barClass="w-48" />
              </p>
              <p className="truncate text-xs/[17px] text-[#676767]">
                <PreviewText text={readLocalized(form, 'source')[language]} />
              </p>
            </div>
          </div>
          <NextCard />
        </div>
      </div>
    </div>
  )
}

export default VideoPreview
