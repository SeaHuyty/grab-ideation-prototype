import { useId, useState, type ReactNode } from 'react'
import type { Language } from '../lib/app-text.ts'

/** Each language in its own script, as in the driver app. */
const languages: Record<Language, string> = { en: 'EN', km: 'ខ្មែរ' }

type Props = {
  /** What the phone shows in the chosen language. */
  children: (language: Language) => ReactNode
}

/** The top of the phone, with the time, signal and battery. */
function StatusBar() {
  return (
    <div
      aria-hidden="true"
      className="flex h-11 shrink-0 items-center justify-between px-7 text-[15px] font-semibold text-gray-900"
    >
      9:41
      <svg viewBox="0 0 48 12" fill="currentColor" className="h-3 w-12">
        <path d="M0 8h3v4H0zM5 5h3v7H5zM10 2.5h3V12h-3zM15 0h3v12h-3zM26 2h14v8H26zM45 4h2v4h-2z" />
        <rect x="24.5" y=".5" width="19" height="11" rx="3" fill="none" stroke="currentColor" />
      </svg>
    </div>
  )
}

/** A phone that shows how something will look in the driver app. */
function PhonePreview({ children }: Props) {
  const titleId = useId()
  const [language, setLanguage] = useState<Language>('en')

  return (
    <section aria-labelledby={titleId} className="mx-auto w-full max-w-[387px]">
      <div className="flex items-center justify-between gap-3">
        <h3 id={titleId} className="text-sm font-medium text-gray-900">
          Driver app preview
        </h3>
        <div
          role="group"
          aria-label="Preview language"
          className="flex rounded-full border border-gray-300 bg-white p-0.5"
        >
          {(Object.keys(languages) as Language[]).map((code) => (
            <button
              key={code}
              type="button"
              lang={code}
              aria-pressed={language === code}
              onClick={() => setLanguage(code)}
              className={`min-w-10 cursor-pointer rounded-full px-2.5 text-xs/6 font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand ${
                language === code ? 'bg-brand-dark text-white' : 'text-gray-700 hover:bg-gray-100'
              }`}
            >
              {languages[code]}
            </button>
          ))}
        </div>
      </div>

      {/*
        The screen is always 375 × 812 px, inside a border of 6 px. The phone is then scaled down to
        this box, which fits the form dialog. tan(atan2(a, b)) is a / b, as a number without a unit.
      */}
      <div className="@container relative mx-auto mt-3 aspect-[387/824] w-[min(100%,max(10rem,(100dvh-11.5rem)*387/824))]">
        <div className="absolute top-0 left-0 flex h-[824px] w-[387px] origin-top-left scale-[tan(atan2(100cqw,387px))] flex-col overflow-hidden rounded-[48px] border-6 border-gray-900 bg-white">
          <StatusBar />
          {/* A long screen scrolls inside the phone. */}
          <div
            lang={language}
            className="min-h-0 flex-1 cursor-default overflow-y-auto select-none [scrollbar-width:none]"
          >
            {children(language)}
          </div>
          <div aria-hidden="true" className="flex h-6 shrink-0 items-center justify-center">
            <div className="h-1 w-32 rounded-full bg-gray-900" />
          </div>
        </div>
      </div>
    </section>
  )
}

export default PhonePreview
