import { api } from './api.ts'

export type PartnerCompany = { id: string; name: string }

export const listPartnerCompanies = () => api<PartnerCompany[]>('GET', '/partner-companies')
