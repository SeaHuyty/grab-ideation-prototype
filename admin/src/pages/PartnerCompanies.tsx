import { useState } from 'react'
import Button from '../components/Button.tsx'
import EmptyState from '../components/EmptyState.tsx'
import { SelectField, TextField } from '../components/Fields.tsx'
import FormDialog from '../components/FormDialog.tsx'
import PageHeader from '../components/PageHeader.tsx'
import VehiclePreview from '../components/previews/VehiclePreview.tsx'
import { errorMessage } from '../lib/api.ts'
import { dateFormat, todayInPhnomPenh } from '../lib/dates.ts'
import { readNumber, readText } from '../lib/form.ts'
import {
  addVehicle,
  editVehicle,
  listPartnerCompanies,
  removeShowroom,
  saveCompany,
  saveShowroom,
  usdFormat,
  type PartnerCompany,
  type Showroom,
  type Vehicle,
  type VehicleInput,
  type VehicleType,
} from '../lib/partner-companies.ts'
import { useList } from '../lib/use-list.ts'

const typeLabels: Record<VehicleType, string> = {
  CAR: 'Car',
  TUK_TUK: 'Tuk-tuk',
  MOTORBIKE: 'Moto',
}

const numberFormat = new Intl.NumberFormat('en-US')

// The largest values the API accepts.
const MAX_USD = 99_999_999.99
const MAX_KWH = 9_999.99
const MAX_INTEGER = 2_147_483_647

const decimal = { type: 'number', min: 0.01, step: 0.01 }
const wholeNumber = { type: 'number', min: 1, step: 1, max: MAX_INTEGER }

const cellClass = 'px-2 py-3 first:pl-5 last:pr-5'

function CompanyForm({ company, onSaved, onClose }: {
  company?: PartnerCompany
  onSaved: (companyId: string) => Promise<void>
  onClose: () => void
}) {
  async function save(form: FormData) {
    const saved = await saveCompany(readText(form, 'name'), company?.id)
    await onSaved(saved.id)
  }

  return (
    <FormDialog title={company ? 'Rename company' : 'Add company'} onSave={save} onClose={onClose}>
      <TextField
        label="Company name"
        name="name"
        defaultValue={company?.name}
        maxLength={100}
        required
      />
    </FormDialog>
  )
}

/** Checks the rules that the browser can't check, with clearer messages than the API's. */
function checkDiscount(next: VehicleInput, currentEndsOn?: string | null) {
  const { priceUsd, discountUsd, discountEndsOn } = next
  if ((discountUsd === null) !== (discountEndsOn === null)) {
    throw new Error('Fill in both the driver discount and its last day, or leave both empty.')
  }
  if (discountUsd === null || discountEndsOn === null) return

  if (discountUsd >= priceUsd) {
    throw new Error('The driver discount must be lower than the price.')
  }
  // An old discount may have ended, and must not block other edits.
  if (discountEndsOn !== currentEndsOn && discountEndsOn < todayInPhnomPenh()) {
    throw new Error('The last day of the discount cannot be in the past.')
  }
}

function VehicleForm({ companyId, vehicle, onSaved, reload, onClose }: {
  companyId: string
  vehicle?: Vehicle
  onSaved: (companyId: string) => Promise<void>
  reload: () => Promise<void>
  onClose: () => void
}) {
  async function save(form: FormData) {
    const input: VehicleInput = {
      name: readText(form, 'name'),
      type: readText(form, 'type') as VehicleType,
      priceUsd: Number(readText(form, 'priceUsd')),
      rangeKm: Number(readText(form, 'rangeKm')),
      batteryKwh: readNumber(form, 'batteryKwh'),
      homeChargeHours: readNumber(form, 'homeChargeHours'),
      fastChargeMinutes: readNumber(form, 'fastChargeMinutes'),
      discountUsd: readNumber(form, 'discountUsd'),
      discountEndsOn: readText(form, 'discountEndsOn') || null,
    }
    checkDiscount(input, vehicle?.discountEndsOn)

    if (vehicle) {
      try {
        await editVehicle(vehicle.id, input)
      } catch (error) {
        // Someone else may have changed the vehicle. The table then shows their changes.
        void reload()
        throw error
      }
    } else {
      await addVehicle(companyId, input)
    }
    await onSaved(companyId)
  }

  return (
    <FormDialog
      title={vehicle ? 'Edit vehicle' : 'Add vehicle'}
      onSave={save}
      onClose={onClose}
      preview={(form, language) => <VehiclePreview form={form} language={language} />}
    >
      <div className="grid gap-4 sm:grid-cols-2">
        <TextField
          label="Vehicle name"
          name="name"
          defaultValue={vehicle?.name}
          maxLength={100}
          required
        />
        <SelectField label="Type" name="type" defaultValue={vehicle?.type ?? ''} required>
          <option value="" disabled>
            Choose a type
          </option>
          {Object.entries(typeLabels).map(([type, label]) => (
            <option key={type} value={type}>
              {label}
            </option>
          ))}
        </SelectField>
        <TextField
          label="Price (USD)"
          name="priceUsd"
          defaultValue={vehicle?.priceUsd}
          {...decimal}
          max={MAX_USD}
          required
        />
        <TextField
          label="Range (km)"
          name="rangeKm"
          defaultValue={vehicle?.rangeKm}
          {...wholeNumber}
          required
        />
        <TextField
          label="Battery (kWh)"
          name="batteryKwh"
          defaultValue={vehicle?.batteryKwh ?? ''}
          {...decimal}
          max={MAX_KWH}
        />
        <TextField
          label="Home charging (hours)"
          name="homeChargeHours"
          defaultValue={vehicle?.homeChargeHours ?? ''}
          {...wholeNumber}
        />
        <TextField
          label="Fast charging (minutes)"
          name="fastChargeMinutes"
          defaultValue={vehicle?.fastChargeMinutes ?? ''}
          {...wholeNumber}
        />
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <TextField
          label="Driver discount (USD)"
          name="discountUsd"
          defaultValue={vehicle?.discountUsd ?? ''}
          hint="Lower than the price. Needs a last day."
          {...decimal}
          max={MAX_USD}
        />
        <TextField
          label="Last day of discount"
          name="discountEndsOn"
          type="date"
          defaultValue={vehicle?.discountEndsOn ?? ''}
          hint="The discount ends after this day in Phnom Penh."
        />
      </div>
    </FormDialog>
  )
}

/** A number with its unit, such as "10 h", or a dash when it is missing. */
const formatAmount = (value: number | null, unit: string) =>
  value === null ? '–' : `${numberFormat.format(value)} ${unit}`

function Discount({ discountUsd, discountEndsOn }: Vehicle) {
  if (discountUsd === null || discountEndsOn === null) return '–'
  const ended = discountEndsOn < todayInPhnomPenh()
  return (
    <div className={ended ? 'text-gray-500' : undefined}>
      <p className={ended ? undefined : 'font-semibold text-brand-dark'}>
        {usdFormat.format(discountUsd)}
      </p>
      <p>
        {ended ? 'Ended' : 'Until'} {dateFormat.format(new Date(discountEndsOn))}
      </p>
    </div>
  )
}

function VehicleTable({ vehicles, onEdit }: {
  vehicles: Vehicle[]
  onEdit: (vehicle: Vehicle) => void
}) {
  return (
    <div className="relative overflow-x-auto">
      <table className="w-full text-left text-sm whitespace-nowrap text-gray-700">
        <thead className="border-b border-gray-200 text-gray-600">
          <tr>
            {[
              'Vehicle',
              'Type',
              'Price',
              'Range',
              'Battery',
              'Home charge',
              'Fast charge',
              'Driver discount',
            ].map((heading) => (
              <th key={heading} scope="col" className={`${cellClass} align-bottom font-medium whitespace-normal`}>
                {heading}
              </th>
            ))}
            <th scope="col" className={cellClass}>
              <span className="sr-only">Edit</span>
            </th>
          </tr>
        </thead>
        <tbody className="divide-y divide-gray-200">
          {vehicles.map((vehicle) => (
            // As tall as a discount's two lines, so all rows match.
            <tr key={vehicle.id} className="h-16">
              <th
                scope="row"
                title={vehicle.name}
                className={`${cellClass} max-w-52 truncate font-semibold text-gray-900`}
              >
                {vehicle.name}
              </th>
              <td className={cellClass}>{typeLabels[vehicle.type]}</td>
              <td className={cellClass}>{usdFormat.format(vehicle.priceUsd)}</td>
              <td className={cellClass}>{formatAmount(vehicle.rangeKm, 'km')}</td>
              <td className={cellClass}>{formatAmount(vehicle.batteryKwh, 'kWh')}</td>
              <td className={cellClass}>{formatAmount(vehicle.homeChargeHours, 'h')}</td>
              <td className={cellClass}>{formatAmount(vehicle.fastChargeMinutes, 'min')}</td>
              <td className={cellClass}>
                <Discount {...vehicle} />
              </td>
              <td className={cellClass}>
                <Button onClick={() => onEdit(vehicle)} aria-label={`Edit ${vehicle.name}`}>
                  Edit
                </Button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

function ShowroomForm({ companyId, showroom, onSaved, onClose }: {
  companyId: string
  showroom?: Showroom
  onSaved: (companyId: string) => Promise<void>
  onClose: () => void
}) {
  async function save(form: FormData) {
    await saveShowroom(
      companyId,
      { name: readText(form, 'name'), address: readText(form, 'address') },
      showroom?.id,
    )
    await onSaved(companyId)
  }

  return (
    <FormDialog title={showroom ? 'Edit showroom' : 'Add showroom'} onSave={save} onClose={onClose}>
      <TextField
        label="Name"
        name="name"
        defaultValue={showroom?.name}
        placeholder="WEGO shop, Toul Kork"
        maxLength={100}
        required
      />
      <TextField
        label="Address"
        name="address"
        defaultValue={showroom?.address}
        placeholder="St. 289, Toul Kork, Phnom Penh"
        maxLength={200}
        required
      />
    </FormDialog>
  )
}

/** Where drivers collect the company's vehicles after a loan is approved. */
function Showrooms({ company, onAdd, onEdit, onRemoved }: {
  company: PartnerCompany
  onAdd: () => void
  onEdit: (showroom: Showroom) => void
  onRemoved: () => Promise<void>
}) {
  const [error, setError] = useState('')

  async function remove(showroom: Showroom) {
    if (!window.confirm(`Remove ${showroom.name}?`)) return
    setError('')
    try {
      await removeShowroom(showroom.id)
      await onRemoved()
    } catch (error) {
      setError(errorMessage(error))
    }
  }

  return (
    <div className="border-t border-gray-200 p-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h3 className="font-semibold text-gray-900">Showrooms</h3>
          <p className="text-sm text-gray-600">Where drivers collect their vehicle.</p>
        </div>
        <Button onClick={onAdd}>Add showroom</Button>
      </div>
      {error && (
        <p role="alert" className="mt-3 text-sm font-medium text-red-700">
          {error}
        </p>
      )}
      {company.showrooms.length > 0 ? (
        <ul className="mt-3 divide-y divide-gray-200 rounded-lg border border-gray-200">
          {company.showrooms.map((showroom) => (
            <li key={showroom.id} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
              <div className="min-w-0">
                <p className="font-medium break-words text-gray-900">{showroom.name}</p>
                <p className="text-sm break-words text-gray-600">{showroom.address}</p>
              </div>
              <div className="flex gap-2">
                <Button onClick={() => onEdit(showroom)} aria-label={`Edit ${showroom.name}`}>
                  Edit
                </Button>
                <Button
                  variant="quietDanger"
                  onClick={() => void remove(showroom)}
                  aria-label={`Remove ${showroom.name}`}
                >
                  Remove
                </Button>
              </div>
            </li>
          ))}
        </ul>
      ) : (
        <p className="mt-3 text-sm text-gray-600">
          No showrooms yet. Add one so staff can arrange pickups.
        </p>
      )}
    </div>
  )
}

function PartnerCompanies() {
  const { items: companies, error, reload } = useList(listPartnerCompanies)
  const [chosenId, setChosenId] = useState('')
  const [search, setSearch] = useState('')
  /** The open form. A vehicle means the form to edit it. */
  const [editing, setEditing] = useState<'company' | 'name' | 'vehicle' | Vehicle | null>(null)
  /** The open showroom form: 'new', or the showroom to edit. */
  const [editingShowroom, setEditingShowroom] = useState<'new' | Showroom | null>(null)

  const chosen = companies?.find(({ id }) => id === chosenId) ?? companies?.[0]
  const searchText = search.trim().toLowerCase()
  const shownCompanies = companies?.filter(({ name }) => name.toLowerCase().includes(searchText))

  async function showSaved(companyId: string) {
    await reload()
    setChosenId(companyId)
  }

  async function showSavedCompany(companyId: string) {
    await showSaved(companyId)
    // The new name may not match the search.
    setSearch('')
  }

  const closeForm = () => setEditing(null)

  const addCompanyButton = (
    <Button variant="primary" onClick={() => setEditing('company')}>
      Add company
    </Button>
  )
  const addVehicleButton = (
    <Button variant="primary" onClick={() => setEditing('vehicle')}>
      Add vehicle
    </Button>
  )

  return (
    <>
      <PageHeader
        title="Partner companies"
        description="EV companies that work with Grab, and the vehicles they offer drivers."
        action={companies?.length !== 0 && addCompanyButton}
      />

      {error && (
        <p role="alert" className="mb-4 text-sm font-medium text-red-700">
          {error}{' '}
          <button type="button" onClick={reload} className="cursor-pointer underline">
            Reload
          </button>
        </p>
      )}
      {!companies && !error && <p className="text-gray-600">Loading…</p>}
      {companies?.length === 0 && (
        <EmptyState
          title="No partner companies yet"
          description="Partner companies sell electric vehicles to Grab drivers. Add a company first, then its vehicles."
          action={addCompanyButton}
        />
      )}

      {chosen && (
        <div className="grid items-start gap-4 lg:grid-cols-[15rem_minmax(0,1fr)]">
          <section
            aria-label="Companies"
            className="min-w-0 rounded-xl border border-gray-200 bg-white p-3"
          >
            <input
              type="search"
              value={search}
              onChange={({ target }) => setSearch(target.value)}
              aria-label="Search companies"
              placeholder="Search companies"
              className="block w-full rounded-lg border border-gray-400 bg-white px-3 py-2 text-sm text-gray-900 focus:border-brand focus:outline-2 focus:outline-brand"
            />
            {shownCompanies?.length === 0 && (
              <p className="px-3 pt-4 pb-2 text-sm text-gray-600">No companies match.</p>
            )}
            {/* On large screens, 12 companies fit without scrolling. */}
            <ul className="mt-3 max-h-64 space-y-1 overflow-y-auto lg:max-h-124">
              {shownCompanies?.map(({ id, name, vehicles }) => (
                <li key={id}>
                  <button
                    type="button"
                    aria-current={id === chosen.id}
                    onClick={() => setChosenId(id)}
                    className={`relative flex w-full cursor-pointer items-center justify-between gap-2 rounded-lg px-3 py-2 text-left text-sm focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-brand ${
                      id === chosen.id ? 'bg-brand/10 text-brand-dark' : 'hover:bg-gray-100'
                    }`}
                  >
                    <span className="min-w-0 font-semibold break-words">{name}</span>
                    <span className="shrink-0 rounded-full bg-gray-200 px-2 text-xs/5 font-medium text-gray-700">
                      {vehicles.length}
                      <span className="sr-only">
                        {vehicles.length === 1 ? ' vehicle' : ' vehicles'}
                      </span>
                    </span>
                  </button>
                </li>
              ))}
            </ul>
          </section>

          <section
            aria-labelledby="company-name"
            className="min-w-0 overflow-hidden rounded-xl border border-gray-200 bg-white"
          >
            <div className="flex flex-wrap items-center justify-between gap-3 p-5">
              <h2
                id="company-name"
                className="min-w-0 text-lg font-semibold break-words text-gray-900"
              >
                {chosen.name}
              </h2>
              <div className="flex gap-2">
                <Button onClick={() => setEditing('name')}>Rename</Button>
                {chosen.vehicles.length > 0 && addVehicleButton}
              </div>
            </div>
            {chosen.vehicles.length > 0 ? (
              <VehicleTable vehicles={chosen.vehicles} onEdit={setEditing} />
            ) : (
              <div className="border-t border-gray-200 px-5 py-10 text-center">
                <p className="mb-4 text-sm text-gray-600">This company has no vehicles yet.</p>
                {addVehicleButton}
              </div>
            )}
            <Showrooms
              company={chosen}
              onAdd={() => setEditingShowroom('new')}
              onEdit={setEditingShowroom}
              onRemoved={reload}
            />
          </section>
        </div>
      )}

      {(editing === 'company' || editing === 'name') && (
        <CompanyForm
          company={editing === 'name' ? chosen : undefined}
          onSaved={showSavedCompany}
          onClose={closeForm}
        />
      )}
      {chosen && editing && editing !== 'company' && editing !== 'name' && (
        <VehicleForm
          companyId={chosen.id}
          vehicle={editing === 'vehicle' ? undefined : editing}
          onSaved={showSaved}
          reload={reload}
          onClose={closeForm}
        />
      )}
      {chosen && editingShowroom && (
        <ShowroomForm
          companyId={chosen.id}
          showroom={editingShowroom === 'new' ? undefined : editingShowroom}
          onSaved={showSaved}
          onClose={() => setEditingShowroom(null)}
        />
      )}
    </>
  )
}

export default PartnerCompanies
