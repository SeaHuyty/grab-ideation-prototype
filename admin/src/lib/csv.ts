function toCell(value: string | number) {
  // A spreadsheet would run text that starts like a formula. The quote mark stops that.
  const text = typeof value === 'string' ? value.replace(/^[=+\-@\t\r]/, "'$&") : String(value)
  return `"${text.replaceAll('"', '""')}"`
}

/** Saves rows as a CSV file. The first row has the headings. */
export function downloadCsv(fileName: string, rows: (string | number)[][]) {
  const csv = rows.map((row) => row.map(toCell).join(',')).join('\r\n')
  // Excel needs the mark at the start to read letters outside English.
  const url = URL.createObjectURL(new Blob(['\uFEFF', csv], { type: 'text/csv;charset=utf-8' }))
  const link = document.createElement('a')
  link.href = url
  link.download = fileName
  link.click()
  // Some browsers start the download a moment later.
  setTimeout(() => URL.revokeObjectURL(url), 1000)
}
