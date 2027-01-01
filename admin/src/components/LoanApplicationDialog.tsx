import { type SubmitEvent, useEffect, useId, useLayoutEffect, useRef, useState } from 'react'
import { errorMessage } from '../lib/api.ts'
import { dateFormat } from '../lib/dates.ts'
import {
  approveLoanApplication,
  concerns,
  type DocumentType,
  documentNames,
  type DriverDocument,
  driverMessage,
  getLoanApplication,
  initials,
  type LoanApplication,
  type LoanApplicationDetails,
  isDocumentReason,
  reasonNames,
  rejectionCodes,
  type RejectionCode,
  type Rejection,
  rejectLoanApplication,
  statusNames,
  suggestedRejection,
} from '../lib/loan-applications.ts'
import { usdFormat } from '../lib/money.ts'
import Button from './Button.tsx'
import Icon from './Icon.tsx'
import StatusBadge from './StatusBadge.tsx'

const inputClass =
  'mt-1 block w-full rounded-lg border border-gray-400 bg-white px-3 py-2 text-base text-gray-900 focus:border-brand focus:outline-2 focus:outline-brand'

/** What staff should look at, or that everything is fine. */
function Checklist({ details }: { details: LoanApplicationDetails }) {
  const list = concerns(details)
  if (list.length === 0) {
    return (
      <p className="flex items-center gap-2 rounded-lg bg-brand/10 px-4 py-3 text-sm font-medium text-brand-dark">
        <Icon name="check" />
        Everything checks out: documents are valid and the loan fits the driver's earnings.
      </p>
    )
  }
  return (
    <div className="rounded-lg bg-amber-100 px-4 py-3 text-sm text-amber-900">
      <p className="flex items-center gap-2 font-semibold">
        <Icon name="alert" />
        {list.length === 1 ? '1 thing to check' : `${list.length} things to check`}
      </p>
      <ul className="mt-1 list-disc space-y-0.5 pl-10">
        {list.map((concern) => (
          <li key={concern}>{concern}</li>
        ))}
      </ul>
    </div>
  )
}

/** The daily payment as a share of earnings, against the guideline. */
function ShareBar({ details }: { details: LoanApplicationDetails }) {
  const { sharePercent, affordableSharePercent: limit, keepPerDay, driver } = details
  if (sharePercent === null) return null
  const over = sharePercent > limit
  // The bar shows up to twice the guideline, so the marker sits in the middle.
  const scale = limit * 2
  const width = `${Math.min(sharePercent, scale) / scale * 100}%`

  return (
    <section aria-labelledby="share-title" className="rounded-xl border border-gray-200 p-4">
      <div className="flex flex-wrap items-baseline justify-between gap-2">
        <h3 id="share-title" className="text-sm text-gray-600">
          Share of earnings
        </h3>
        <p className="text-sm text-gray-600">
          Keeps <span className="font-semibold text-gray-900">{usdFormat.format(keepPerDay)}</span>{' '}
          of {usdFormat.format(driver.earningsPerDay)} a day
        </p>
      </div>
      <p className={`mt-1 text-3xl font-bold ${over ? 'text-amber-800' : 'text-brand-dark'}`}>
        {sharePercent}%
      </p>
      <div
        role="meter"
        aria-label="Share of earnings"
        aria-valuenow={sharePercent}
        aria-valuemin={0}
        aria-valuemax={100}
        className="relative mt-3 h-2.5 rounded-full bg-gray-100"
      >
        <div
          className={`h-full rounded-full ${over ? 'bg-amber-500' : 'bg-brand'}`}
          style={{ width }}
        />
        <div
          aria-hidden="true"
          className="absolute -top-1 bottom-[-0.25rem] left-1/2 w-0.5 bg-gray-700"
        />
      </div>
      <p className="mt-2 text-xs text-gray-600">
        Line: {limit}% guideline, the most the app suggests to drivers
      </p>
    </section>
  )
}

function Tiles({ details }: { details: LoanApplicationDetails }) {
  const tiles = [
    ['Daily payment', `${usdFormat.format(details.dailyPayment)} a day`],
    ['Deposit', usdFormat.format(details.deposit)],
    ['Term', `${details.termMonths} months`],
    ['Earnings', `${usdFormat.format(details.driver.earningsPerDay)} a day`],
  ]
  return (
    <dl className="grid grid-cols-2 gap-3">
      {tiles.map(([label, value]) => (
        <div key={label} className="rounded-lg bg-gray-100 px-3 py-2.5">
          <dt className="text-xs text-gray-600">{label}</dt>
          <dd className="mt-0.5 font-semibold text-gray-900">{value}</dd>
        </div>
      ))}
    </dl>
  )
}

function DocumentCard({ document }: { document: DriverDocument }) {
  const problems = [
    document.expired && 'Expired',
    !document.verifiedByGrab && 'Not checked by Grab',
  ].filter(Boolean)
  const ok = problems.length === 0
  const expiry = document.expiresOn
    ? `${document.expired ? 'Expired' : 'Expires'} ${dateFormat.format(new Date(document.expiresOn))}`
    : 'No expiry'

  return (
    <li
      className={`flex items-start gap-3 rounded-lg border p-3 ${
        ok ? 'border-gray-200' : 'border-red-200 bg-red-50'
      }`}
    >
      <span
        className={`mt-0.5 rounded-full p-1 ${ok ? 'bg-brand/10 text-brand-dark' : 'bg-red-100 text-red-700'}`}
      >
        <Icon name={ok ? 'check' : 'alert'} />
      </span>
      <div className="min-w-0">
        <p className="font-medium text-gray-900">{documentNames[document.type]}</p>
        <p className="text-sm text-gray-600">
          {document.number} · {expiry}
        </p>
        <p className={`mt-0.5 text-xs font-semibold ${ok ? 'text-brand-dark' : 'text-red-700'}`}>
          {ok ? 'Verified by Grab' : problems.join(' · ')}
        </p>
      </div>
    </li>
  )
}

const selectClass = `${inputClass} h-10.5 cursor-pointer`

type RejectFormProps = {
  details: LoanApplicationDetails
  busy: boolean
  onReject: (rejection: { code: RejectionCode; document?: DocumentType; note?: string }) => void
  onCancel: () => void
}

/** A reason the app shows in the driver's language, a note, and a preview. */
function RejectForm({ details, busy, onReject, onCancel }: RejectFormProps) {
  const suggestion = suggestedRejection(details)
  const [code, setCode] = useState<RejectionCode>(suggestion.code)
  const [document, setDocument] = useState<DocumentType>(
    suggestion.document ?? details.documents[0]?.type ?? 'DRIVING_LICENCE',
  )
  const [note, setNote] = useState('')
  const reasonId = useId()
  const documentId = useId()
  const noteId = useId()

  const needsDocument = isDocumentReason(code)
  const noteRequired = code === 'OTHER'
  const message = driverMessage(code, needsDocument ? document : null)

  function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    onReject({
      code,
      ...(needsDocument && { document }),
      ...(note.trim() && { note: note.trim() }),
    })
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-4 rounded-xl border border-red-200 p-4">
      <h3 className="font-semibold text-gray-900">Reject application</h3>
      <div className="grid gap-4 sm:grid-cols-2">
        <div>
          <label htmlFor={reasonId} className="text-sm font-medium text-gray-900">
            Reason
          </label>
          <select
            id={reasonId}
            value={code}
            onChange={(event) => setCode(event.target.value as RejectionCode)}
            className={selectClass}
          >
            {rejectionCodes.map((value) => (
              <option key={value} value={value}>
                {reasonNames[value]}
              </option>
            ))}
          </select>
        </div>
        {needsDocument && (
          <div>
            <label htmlFor={documentId} className="text-sm font-medium text-gray-900">
              Document
            </label>
            <select
              id={documentId}
              value={document}
              onChange={(event) => setDocument(event.target.value as DocumentType)}
              className={selectClass}
            >
              {(Object.keys(documentNames) as DocumentType[]).map((value) => (
                <option key={value} value={value}>
                  {documentNames[value]}
                </option>
              ))}
            </select>
          </div>
        )}
      </div>

      <div>
        <label htmlFor={noteId} className="text-sm font-medium text-gray-900">
          Note for the driver
          {!noteRequired && <span className="font-normal text-gray-600"> (optional)</span>}
        </label>
        <p className="text-xs text-gray-600">
          {noteRequired
            ? 'Explain the reason. The driver sees it as written, so keep it short and simple.'
            : 'Extra details, such as a date. Shown as written, under the message.'}
        </p>
        <textarea
          id={noteId}
          value={note}
          onChange={(event) => setNote(event.target.value)}
          required={noteRequired}
          maxLength={500}
          rows={2}
          className={inputClass}
        />
      </div>

      <div className="rounded-lg bg-gray-100 p-3 text-sm">
        <p className="text-xs font-medium tracking-wide text-gray-600 uppercase">
          The driver sees
        </p>
        {message && <p className="mt-1 text-gray-900">{message}</p>}
        {note.trim() && <p className="mt-1 text-gray-700">{note.trim()}</p>}
        {!message && !note.trim() && (
          <p className="mt-1 text-gray-600 italic">Your note will show here.</p>
        )}
        <p className="mt-2 text-xs text-gray-600">
          The message is shown in the driver's language. The note isn't translated.
        </p>
      </div>

      <div className="flex flex-wrap justify-end gap-3">
        <Button onClick={onCancel} disabled={busy}>
          Cancel
        </Button>
        <Button type="submit" variant="danger" disabled={busy}>
          Reject application
        </Button>
      </div>
    </form>
  )
}

/** Why an application was rejected, as staff chose it. */
function RejectionSummary({ rejection }: { rejection: Rejection }) {
  const message = driverMessage(rejection.code, rejection.document)
  return (
    <span className="mt-1 block">
      {reasonNames[rejection.code]}
      {rejection.document && ` · ${documentNames[rejection.document]}`}
      {message && <span className="mt-1 block text-red-900">“{message}”</span>}
      {rejection.note && <span className="mt-1 block text-red-900">“{rejection.note}”</span>}
    </span>
  )
}

type Props = {
  application: LoanApplication
  /** Loads the list again after a decision. */
  reload: () => Promise<void>
  onDecided: (message: string) => void
  onClose: () => void
}

/** One application, over the page, to approve or reject. Render it to open it. */
function LoanApplicationDialog({ application, reload, onDecided, onClose }: Props) {
  const dialog = useRef<HTMLDialogElement>(null)
  const titleId = useId()
  const [details, setDetails] = useState<LoanApplicationDetails | null>(null)
  const [rejecting, setRejecting] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')

  // A layout effect closes the dialog while it is still on the page.
  // The browser then moves the focus back to the button that opened it.
  useLayoutEffect(() => {
    const element = dialog.current
    element?.showModal()
    return () => element?.close()
  }, [])

  useEffect(() => {
    getLoanApplication(application.id).then(setDetails, (error: unknown) =>
      setError(errorMessage(error)),
    )
  }, [application.id])

  async function decide(action: () => Promise<unknown>, message: string) {
    setError('')
    setBusy(true)
    try {
      await action()
      await reload()
      onDecided(message)
      onClose()
    } catch (error) {
      setError(errorMessage(error))
      setBusy(false)
    }
  }

  const reject = (rejection: Parameters<typeof rejectLoanApplication>[1]) =>
    void decide(
      () => rejectLoanApplication(application.id, rejection),
      `Application from ${application.driver.name} rejected. The driver sees why in the app.`,
    )

  const pending = details?.status === 'PENDING'
  const status = details?.status ?? application.status

  return (
    <dialog
      ref={dialog}
      aria-labelledby={titleId}
      onCancel={(event) => {
        // Escape
        event.preventDefault()
        if (!busy) onClose()
      }}
      className="m-auto w-full max-w-3xl rounded-2xl p-0 backdrop:bg-black/40"
    >
      <header className="flex items-start gap-4 border-b border-gray-200 p-5 sm:p-6">
        <span
          aria-hidden="true"
          className="flex size-12 shrink-0 items-center justify-center rounded-full bg-brand/10 text-lg font-bold text-brand-dark"
        >
          {initials(application.driver.name)}
        </span>
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <h2 id={titleId} className="text-xl font-bold break-words text-gray-900">
              {application.driver.name}
            </h2>
            <StatusBadge status={status} />
          </div>
          <p className="mt-1 text-sm text-gray-600">
            {application.vehicle.name} · Daily auto-loan · {application.driver.phone}
            {details && ` · ★ ${details.driver.rating.toFixed(2)}`}
          </p>
        </div>
        <button
          type="button"
          aria-label="Close"
          disabled={busy}
          onClick={onClose}
          className="cursor-pointer rounded-lg p-1.5 text-gray-600 hover:bg-gray-100 focus-visible:outline-2 focus-visible:outline-brand"
        >
          <Icon name="close" />
        </button>
      </header>

      <div className="space-y-5 p-5 sm:p-6">
        {!details && !error && <p className="text-gray-600">Loading…</p>}

        {details && (
          <>
            {pending ? (
              <Checklist details={details} />
            ) : (
              <p
                className={`rounded-lg px-4 py-3 text-sm ${
                  status === 'APPROVED'
                    ? 'bg-brand/10 text-brand-dark'
                    : 'bg-red-100 text-red-800'
                }`}
              >
                <span className="font-semibold">{statusNames[status]}</span>
                {details.reviewedBy && ` by ${details.reviewedBy}`}
                {details.reviewedAt && ` on ${dateFormat.format(new Date(details.reviewedAt))}`}
                {details.rejection && <RejectionSummary rejection={details.rejection} />}
              </p>
            )}

            <div className="grid items-start gap-5 md:grid-cols-2">
              <div className="space-y-4">
                <ShareBar details={details} />
                <Tiles details={details} />
                <p className="text-xs text-gray-600">
                  Applied {dateFormat.format(new Date(details.appliedAt))}. Terms are fixed when
                  the driver applies.
                </p>
              </div>
              <section aria-labelledby="documents-title">
                <h3 id="documents-title" className="mb-2 text-sm font-semibold text-gray-900">
                  Documents from Grab
                </h3>
                {details.documents.length > 0 ? (
                  <ul className="space-y-2">
                    {details.documents.map((document) => (
                      <DocumentCard key={document.type} document={document} />
                    ))}
                  </ul>
                ) : (
                  <p className="text-sm text-gray-600">Grab has no documents for this driver.</p>
                )}
              </section>
            </div>
          </>
        )}

        {details && pending && rejecting && (
          <RejectForm
            details={details}
            busy={busy}
            onReject={reject}
            onCancel={() => setRejecting(false)}
          />
        )}

        {error && (
          <p role="alert" className="text-sm font-medium text-red-700">
            {error}
          </p>
        )}
      </div>

      {pending && !rejecting && (
        <footer className="flex flex-wrap justify-end gap-3 border-t border-gray-200 bg-gray-50 px-5 py-4 sm:px-6">
          <Button variant="danger" onClick={() => setRejecting(true)} disabled={busy}>
            Reject
          </Button>
          <Button
            variant="primary"
            disabled={busy}
            onClick={() =>
              void decide(
                () => approveLoanApplication(application.id),
                `Application from ${application.driver.name} approved.`,
              )
            }
          >
            <span className="inline-flex items-center gap-1.5">
              <Icon name="check" />
              Approve
            </span>
          </Button>
        </footer>
      )}
    </dialog>
  )
}

export default LoanApplicationDialog
