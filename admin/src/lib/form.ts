import { uploadImage, type LocalizedText } from './test-drives.ts'

export const readText = (form: FormData, name: string) => String(form.get(name) ?? '').trim()

export const readLocalized = (form: FormData, name: string): LocalizedText => ({
  en: readText(form, `${name}.en`),
  km: readText(form, `${name}.km`),
})

export function readImage(form: FormData, name: string, currentUrl = '') {
  const file = form.get(name)
  return file instanceof File && file.size > 0 ? uploadImage(file) : currentUrl
}
