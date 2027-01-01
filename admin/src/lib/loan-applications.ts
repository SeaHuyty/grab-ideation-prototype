import { api } from './api.ts'
import { addDays } from './dates.ts'
import type { Showroom } from './partner-companies.ts'

export type ApplicationStatus = 'PENDING' | 'APPROVED' | 'REJECTED'

export type DocumentType = 'NATIONAL_ID' | 'DRIVING_LICENCE' | 'VEHICLE_REGISTRATION'

export type RejectionCode =
  | 'DOCUMENT_EXPIRED'
  | 'DOCUMENT_NOT_VERIFIED'
  | 'PAYMENT_TOO_HIGH'
  | 'NOT_ENOUGH_HISTORY'
  | 'OTHER'

export type Rejection = {
  code: RejectionCode
  document: DocumentType | null
  note: string | null
}

/** Where and when the driver collects the vehicle, arranged on approval. */
export type Pickup = {
  /** YYYY-MM-DD */
  on: string
  showroom: Showroom
}

/** An application as the list shows it. */
export type LoanApplication = {
  id: string
  status: ApplicationStatus
  appliedAt: string
  reviewedAt: string | null
  driver: { id: string; name: string; phone: string }
  vehicle: { id: string; name: string }
  deposit: number
  dailyPayment: number
  termMonths: number
  pickup: Pickup | null
  /** The day the driver collected the vehicle, YYYY-MM-DD. The loan starts the next day. */
  pickedUpOn: string | null
}

/** A document Grab holds for the driver. */
export type DriverDocument = {
  type: DocumentType
  number: string
  /** YYYY-MM-DD, or null when it doesn't expire. */
  expiresOn: string | null
  expired: boolean
  verifiedByGrab: boolean
}

/** One application with what staff need to decide. */
export type LoanApplicationDetails = Omit<LoanApplication, 'driver'> & {
  rejection: Rejection | null
  reviewedBy: string | null
  driver: LoanApplication['driver'] & {
    khmerName: string
    rating: number
    earningsPerDay: number
  }
  /** The daily payment as a share of the driver's earnings. */
  sharePercent: number | null
  keepPerDay: number
  /** Above this share, a way to pay isn't suggested to drivers. */
  affordableSharePercent: number
  documents: DriverDocument[]
  /** The partner's showrooms, where a pickup can be arranged. */
  showrooms: Showroom[]
}

export const documentNames: Record<DocumentType, string> = {
  NATIONAL_ID: 'National ID',
  DRIVING_LICENCE: 'Driving licence',
  VEHICLE_REGISTRATION: 'Vehicle registration',
}

export const statusNames: Record<ApplicationStatus, string> = {
  PENDING: 'Waiting',
  APPROVED: 'Approved',
  REJECTED: 'Rejected',
}

/** Where an application is: its status, with approved ones split by pickup. */
export type Stage = 'PENDING' | 'WAITING_PICKUP' | 'PICKED_UP' | 'REJECTED'

export const stageOf = (application: Pick<LoanApplication, 'status' | 'pickedUpOn'>): Stage =>
  application.status === 'APPROVED'
    ? application.pickedUpOn
      ? 'PICKED_UP'
      : 'WAITING_PICKUP'
    : application.status

export const stageNames: Record<Stage, string> = {
  PENDING: 'Waiting for review',
  WAITING_PICKUP: 'Waiting for pickup',
  PICKED_UP: 'Picked up',
  REJECTED: 'Rejected',
}

/**
 * A pickup day to start from: three days after today, moved off a Sunday,
 * when showrooms are closed.
 */
export function suggestedPickupDay(today: string) {
  const day = addDays(today, 3)
  return new Date(day).getUTCDay() === 0 ? addDays(day, 1) : day
}

export type PickupInput = { pickupOn: string; showroomId: string }

export const listLoanApplications = () =>
  api<LoanApplication[]>('GET', '/loan-applications')

export const getLoanApplication = (id: string) =>
  api<LoanApplicationDetails>('GET', `/loan-applications/${id}`)

export const approveLoanApplication = (id: string, pickup: PickupInput) =>
  api<LoanApplicationDetails>('POST', `/loan-applications/${id}/approve`, pickup)

/** Moves the pickup of an approved application, until the driver collects. */
export const changePickup = (id: string, pickup: PickupInput) =>
  api<LoanApplicationDetails>('PATCH', `/loan-applications/${id}/pickup`, pickup)

/** Records the pickup, which starts the loan the next day. */
export const markPickedUp = (id: string, pickedUpOn: string) =>
  api<LoanApplicationDetails>('POST', `/loan-applications/${id}/picked-up`, { pickedUpOn })

export const rejectLoanApplication = (
  id: string,
  rejection: { code: RejectionCode; document?: DocumentType; note?: string },
) => api<LoanApplicationDetails>('POST', `/loan-applications/${id}/reject`, rejection)

/** Up to two letters for an avatar, such as "KS" for Keo Sophea. */
export const initials = (name: string) =>
  name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((word) => word[0]?.toUpperCase())
    .join('')

const relativeFormat = new Intl.RelativeTimeFormat('en', { numeric: 'auto' })

/** How long ago, such as "2 hours ago" or "yesterday". */
export function timeAgo(date: string, now = Date.now()) {
  const minutes = Math.round((new Date(date).getTime() - now) / 60_000)
  if (Math.abs(minutes) < 60) return relativeFormat.format(minutes, 'minute')
  const hours = Math.round(minutes / 60)
  if (Math.abs(hours) < 24) return relativeFormat.format(hours, 'hour')
  return relativeFormat.format(Math.round(hours / 24), 'day')
}

/** What staff should look at before deciding. */
export function concerns(details: LoanApplicationDetails) {
  const list: string[] = []
  for (const document of details.documents) {
    const name = documentNames[document.type]
    if (document.expired) list.push(`${name} has expired`)
    if (!document.verifiedByGrab) list.push(`${name} hasn't been checked by Grab`)
  }
  for (const type of Object.keys(documentNames) as DocumentType[]) {
    if (!details.documents.some((document) => document.type === type)) {
      list.push(`Grab has no ${documentNames[type].toLowerCase()}`)
    }
  }
  if (details.sharePercent !== null && details.sharePercent > details.affordableSharePercent) {
    list.push(
      `The loan takes ${details.sharePercent}% of earnings, over the ${details.affordableSharePercent}% guideline`,
    )
  }
  return list
}

/** The reasons staff can choose, in the order they're listed. */
export const rejectionCodes: RejectionCode[] = [
  'DOCUMENT_EXPIRED',
  'DOCUMENT_NOT_VERIFIED',
  'PAYMENT_TOO_HIGH',
  'NOT_ENOUGH_HISTORY',
  'OTHER',
]

export const reasonNames: Record<RejectionCode, string> = {
  DOCUMENT_EXPIRED: 'A document has expired',
  DOCUMENT_NOT_VERIFIED: "A document isn't verified",
  PAYMENT_TOO_HIGH: 'Payment too high for earnings',
  NOT_ENOUGH_HISTORY: 'Not enough time driving with Grab',
  OTHER: 'Other',
}

/** The reasons about one of the driver's documents. */
export const isDocumentReason = (code: RejectionCode) =>
  code === 'DOCUMENT_EXPIRED' || code === 'DOCUMENT_NOT_VERIFIED'

/**
 * What the driver app says for a reason, in English. The app also has it in
 * Khmer; keep the two the same.
 */
export function driverMessage(code: RejectionCode, document: DocumentType | null) {
  const name = document ? documentNames[document].toLowerCase() : 'document'
  switch (code) {
    case 'DOCUMENT_EXPIRED':
      return `Your ${name} has expired. Renew it in the Grab app, then apply again.`
    case 'DOCUMENT_NOT_VERIFIED':
      return `Grab couldn't check your ${name}. Update it in the Grab app, then apply again.`
    case 'PAYMENT_TOO_HIGH':
      return 'The daily payment is too high for your earnings. Try a cheaper vehicle, or renting.'
    case 'NOT_ENOUGH_HISTORY':
      return 'You need more time driving with Grab first. Try again later.'
    case 'OTHER':
      return null
  }
}

/** The reason that fits what the application shows, to start from. */
export function suggestedRejection(details: LoanApplicationDetails): {
  code: RejectionCode
  document: DocumentType | null
} {
  const expired = details.documents.find(({ expired }) => expired)
  if (expired) return { code: 'DOCUMENT_EXPIRED', document: expired.type }
  const unverified = details.documents.find(({ verifiedByGrab }) => !verifiedByGrab)
  if (unverified) return { code: 'DOCUMENT_NOT_VERIFIED', document: unverified.type }
  if (details.sharePercent !== null && details.sharePercent > details.affordableSharePercent) {
    return { code: 'PAYMENT_TOO_HIGH', document: null }
  }
  return { code: 'OTHER', document: null }
}
