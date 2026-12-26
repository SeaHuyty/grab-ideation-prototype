/** A name as it is shown: trimmed, with single spaces. */
export function normalizeName(name: string): string {
  return name.normalize('NFC').trim().replace(/\s+/g, ' ');
}

/** The form in which names are compared, ignoring case and extra spaces. */
export function toNameKey(name: string): string {
  return normalizeName(name).toLowerCase();
}
