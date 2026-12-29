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

export type PartnerCompany = { id: string; name: string; vehicles: Vehicle[] }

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
