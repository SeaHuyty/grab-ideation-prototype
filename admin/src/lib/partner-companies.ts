import { api } from './api.ts'

export type VehicleType = 'CAR' | 'TUK_TUK' | 'MOTORBIKE'

export type VehicleInput = {
  name: string
  type: VehicleType
  priceUsd: number
  rangeKm: number
  batteryKwh: number | null
  homeChargeHours: number | null
  fastChargeMinutes: number | null
  discountUsd: number | null
  /** The last day of the discount in Phnom Penh, as YYYY-MM-DD. */
  discountEndsOn: string | null
}

export type Vehicle = VehicleInput & { id: string }

/** Where drivers collect the company's vehicles. */
export type Showroom = { id: string; name: string; address: string }

export type PartnerCompany = {
  id: string
  name: string
  vehicles: Vehicle[]
  showrooms: Showroom[]
}

/** Formats dollars as $3,900, or $2.50 when there are cents. */
export const usdFormat = new Intl.NumberFormat('en-US', {
  style: 'currency',
  currency: 'USD',
  trailingZeroDisplay: 'stripIfInteger',
})

export const listPartnerCompanies = () => api<PartnerCompany[]>('GET', '/partner-companies')

/** Adds a company, or renames the one with this ID. */
export const saveCompany = (name: string, id?: string) =>
  id
    ? api<PartnerCompany>('PATCH', `/partner-companies/${id}`, { name })
    : api<PartnerCompany>('POST', '/partner-companies', { name })

export const addVehicle = (companyId: string, input: VehicleInput) =>
  api<Vehicle>('POST', `/partner-companies/${companyId}/vehicles`, input)

export const editVehicle = (id: string, input: VehicleInput) =>
  api<Vehicle>('PATCH', `/vehicles/${id}`, input)

export const saveShowroom = (
  companyId: string,
  input: Omit<Showroom, 'id'>,
  id?: string,
) =>
  id
    ? api<Showroom>('PATCH', `/showrooms/${id}`, input)
    : api<Showroom>('POST', `/partner-companies/${companyId}/showrooms`, input)

/** Fails while a loan application collects from it. */
export const removeShowroom = (id: string) => api<void>('DELETE', `/showrooms/${id}`)
