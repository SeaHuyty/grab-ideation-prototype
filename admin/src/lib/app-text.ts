import type { LocalizedText } from './test-drives.ts'

export type Language = keyof LocalizedText

/** The words of the driver app, copied from app/lib/l10n. Keep them the same as there. */
export const appText = {
  en: {
    testDriveHeader: 'Switch & Save',
    testDriveStories: 'Meet the EVs and their Grab drivers',
    testDriveDetailsHeader: 'Test drive',
    testDrivePlace: 'Place',
    testDriveDates: 'Dates',
    testDriveUntil: (date: string) => `Until ${date}`,
    testDriveModels: 'Models',
    testDriveBooking: 'Booking',
    testDriveBookingNotNeeded: 'Not needed · just come',
    testDriveBookingNeeded: 'Needed',
    testDriveBring: 'Bring',
    testDriveOpenMaps: 'Open in Google Maps',
    vehicleDetailsFullPrice: 'Full price',
    vehicleDetailsBattery: 'Battery',
    vehicleDetailsBatteryValue: (amount: string) => `${amount} kWh`,
    vehicleDetailsCharging: 'Charging time',
    // The app has these two in one text: "Fast 35 min · home 10 h".
    vehicleDetailsFastCharging: (minutes: number) => `Fast ${minutes} min`,
    vehicleDetailsHomeCharging: (hours: number) => `home ${hours} h`,
    // Without fast charging, it starts the text.
    vehicleDetailsHomeChargingOnly: (hours: number) => `Home ${hours} h`,
    vehicleDetailsRange: 'Range on full charge',
    vehicleDetailsRangeValue: (km: number) => `${km} km`,
    vehicleDetailsHowToGet: 'How do you want to get it?',
  },
  km: {
    testDriveHeader: 'ប្ដូរ & សន្សំ',
    testDriveStories: 'ស្គាល់ EV និងអ្នកបើក Grab ដែលប្រើវា',
    testDriveDetailsHeader: 'សាកល្បងបើក',
    testDrivePlace: 'ទីកន្លែង',
    testDriveDates: 'កាលបរិច្ឆេទ',
    testDriveUntil: (date: string) => `ដល់ថ្ងៃទី ${date}`,
    testDriveModels: 'ម៉ូដែល',
    testDriveBooking: 'ការកក់',
    testDriveBookingNotNeeded: 'មិនចាំបាច់ · មកដោយផ្ទាល់',
    testDriveBookingNeeded: 'ត្រូវកក់ជាមុន',
    testDriveBring: 'យកមកជាមួយ',
    testDriveOpenMaps: 'បើកក្នុង Google Maps',
    vehicleDetailsFullPrice: 'តម្លៃពេញ',
    vehicleDetailsBattery: 'ថ្ម',
    vehicleDetailsBatteryValue: (amount: string) => `${amount} kWh`,
    vehicleDetailsCharging: 'រយៈពេលសាកថ្ម',
    vehicleDetailsFastCharging: (minutes: number) => `លឿន ${minutes} នាទី`,
    vehicleDetailsHomeCharging: (hours: number) => `នៅផ្ទះ ${hours} ម៉ោង`,
    vehicleDetailsHomeChargingOnly: (hours: number) => `នៅផ្ទះ ${hours} ម៉ោង`,
    vehicleDetailsRange: 'ចម្ងាយពេលសាកពេញ',
    vehicleDetailsRangeValue: (km: number) => `${km} គ.ម.`,
    vehicleDetailsHowToGet: 'តើអ្នកចង់បានវាតាមវិធីណា?',
  },
}

/** The app's short month names. Written out, because Chrome has no Khmer ones. */
const months: Record<Language, string[]> = {
  en: [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ],
  km: [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ],
}

/**
 * The days of an event as in the driver app: "9–10 Jan 2027", "30 Jan – 2 Feb 2027" or
 * "Until 10 Jan 2027". Takes YYYY-MM-DD dates. Empty without a last day.
 */
export function formatAppDates(startsOn: string, endsOn: string, language: Language) {
  if (!endsOn) return ''
  const dayMonth = (date: Date) => `${date.getUTCDate()} ${months[language][date.getUTCMonth()]}`
  const full = (date: Date) => `${dayMonth(date)} ${date.getUTCFullYear()}`

  const end = new Date(endsOn)
  if (!startsOn) return appText[language].testDriveUntil(full(end))
  if (startsOn === endsOn) return full(end)

  const start = new Date(startsOn)
  if (start.getUTCFullYear() !== end.getUTCFullYear()) return `${full(start)} – ${full(end)}`
  if (start.getUTCMonth() !== end.getUTCMonth()) return `${dayMonth(start)} – ${full(end)}`
  return `${start.getUTCDate()}–${full(end)}`
}
