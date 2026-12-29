import { appText, type Language } from '../../lib/app-text.ts'
import { readNumber, readText } from '../../lib/form.ts'
import { usdFormat } from '../../lib/partner-companies.ts'
import { ImageIcon, PreviewHeader, PreviewText } from './PreviewParts.tsx'

/** Only for the portal's staff, so these words are not in the app. */
const photoNote: Record<Language, string> = {
  en: 'The photo and description are added in the app.',
  km: 'រូបថត និងការពិពណ៌នា ត្រូវបានបន្ថែមនៅក្នុងកម្មវិធី។',
}

/** Such as "71.8". The app shows at most one decimal. */
const batteryFormat = new Intl.NumberFormat('en-US', {
  maximumFractionDigits: 1,
  useGrouping: false,
})

function Spec({ label, text }: { label: string; text: string }) {
  return (
    <div className="min-w-0">
      <dt className="text-[13px]/[1.43] text-[#5f6368]">{label}</dt>
      <dd className="mt-0.5 text-[15px]/[1.43] font-bold wrap-break-word text-brand">
        <PreviewText text={text} barClass="w-16" />
      </dd>
    </div>
  )
}

/** The vehicle details screen of the driver app. */
function VehiclePreview({ form, language }: { form: FormData; language: Language }) {
  const text = appText[language]
  const name = readText(form, 'name')
  const priceUsd = readNumber(form, 'priceUsd')
  const rangeKm = readNumber(form, 'rangeKm')
  const batteryKwh = readNumber(form, 'batteryKwh')
  const fastMinutes = readNumber(form, 'fastChargeMinutes')
  const homeHours = readNumber(form, 'homeChargeHours')

  const price = priceUsd === null ? '' : usdFormat.format(priceUsd)
  const charging = [
    fastMinutes !== null && text.vehicleDetailsFastCharging(fastMinutes),
    homeHours !== null &&
      (fastMinutes === null
        ? text.vehicleDetailsHomeChargingOnly(homeHours)
        : text.vehicleDetailsHomeCharging(homeHours)),
  ]
    .filter(Boolean)
    .join(' · ')

  return (
    <div>
      <PreviewHeader title={name} />
      <div className="space-y-4 px-4 pt-2 pb-4">
        <div className="text-center">
          <p className="text-[22px]/[1.43] font-bold wrap-break-word text-[#1a1a1f]">
            <PreviewText text={name} barClass="w-40" />
          </p>
          {/* The description */}
          <div aria-hidden="true" className="mx-auto mt-2 h-3 w-48 rounded bg-gray-200" />
        </div>

        <div className="flex h-[190px] flex-col items-center justify-center gap-2 rounded-xl bg-gray-200 px-6 text-gray-400">
          <ImageIcon />
          <p className="text-center text-[13px]/[1.5] text-gray-600">{photoNote[language]}</p>
        </div>

        {/* The first column is wider, because the charging time is the longest value. */}
        <dl className="grid grid-cols-[minmax(0,3fr)_minmax(0,2fr)] gap-x-3 gap-y-2.5">
          <Spec label={text.vehicleDetailsFullPrice} text={price} />
          {batteryKwh !== null && (
            <Spec
              label={text.vehicleDetailsBattery}
              text={text.vehicleDetailsBatteryValue(batteryFormat.format(batteryKwh))}
            />
          )}
          {charging && <Spec label={text.vehicleDetailsCharging} text={charging} />}
          <Spec
            label={text.vehicleDetailsRange}
            text={rangeKm === null ? '' : text.vehicleDetailsRangeValue(rangeKm)}
          />
        </dl>

        <p className="text-[17px]/[1.43] font-bold text-[#1a1a1f]">{text.vehicleDetailsHowToGet}</p>
        <div aria-hidden="true" className="space-y-3 *:h-18 *:rounded-2xl *:bg-gray-100">
          <div />
          <div />
        </div>
      </div>
    </div>
  )
}

export default VehiclePreview
