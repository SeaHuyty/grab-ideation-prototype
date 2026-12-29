import { appText, formatAppDates, type Language } from '../../lib/app-text.ts'
import { readLocalized, readText } from '../../lib/form.ts'
import { PreviewHeader, PreviewImage, PreviewText } from './PreviewParts.tsx'

function DetailRow({ label, text, valueClass = 'text-[#1c1c1c]' }: {
  label: string
  text: string
  valueClass?: string
}) {
  return (
    <div className="flex gap-3">
      <dt className="shrink-0 text-[13px]/[1.18] text-[#737373]">{label}</dt>
      <dd className={`min-w-0 flex-1 text-right text-[13px]/[1.18] font-semibold wrap-break-word ${valueClass}`}>
        <PreviewText text={text} />
      </dd>
    </div>
  )
}

/** "08:00" to "8:00". */
const shortTime = (time: string) => time.replace(/^0/, '')

/** The event details screen of the driver app. */
function EventPreview({ form, language, posterUrl }: {
  form: FormData
  language: Language
  posterUrl?: string
}) {
  const text = appText[language]
  const dates = formatAppDates(readText(form, 'startsOn'), readText(form, 'endsOn'), language)
  const opensAt = shortTime(readText(form, 'opensAt'))
  const closesAt = shortTime(readText(form, 'closesAt'))
  const hours = opensAt && closesAt && `${opensAt}–${closesAt}`
  const bookingNeeded = form.has('bookingNeeded')

  return (
    <div className="**:font-app">
      <PreviewHeader title={text.testDriveDetailsHeader} />
      <div className="px-4 pt-2 pb-4">
        <PreviewImage
          file={form.get('poster')}
          currentUrl={posterUrl}
          className="aspect-square rounded-xl"
        />
        <dl className="mt-3.5 space-y-2.5 rounded-xl border border-[#e6e6e6] p-3.5">
          <DetailRow label={text.testDrivePlace} text={readLocalized(form, 'place')[language]} />
          <DetailRow label={text.testDriveDates} text={dates && hours && `${dates} · ${hours}`} />
          <DetailRow label={text.testDriveModels} text={readLocalized(form, 'models')[language]} />
          {bookingNeeded ? (
            <DetailRow label={text.testDriveBooking} text={text.testDriveBookingNeeded} />
          ) : (
            <DetailRow
              label={text.testDriveBooking}
              text={text.testDriveBookingNotNeeded}
              valueClass="text-[#00803b]"
            />
          )}
          <DetailRow label={text.testDriveBring} text={readLocalized(form, 'bring')[language]} />
        </dl>
        <p className="text-center text-sm/[45px] font-semibold text-brand">
          {text.testDriveOpenMaps} ›
        </p>
      </div>
    </div>
  )
}

export default EventPreview
