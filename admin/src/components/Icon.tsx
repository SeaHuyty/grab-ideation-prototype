/** Each icon is the path of a 24 × 24 outline drawing. */
const paths = {
  dashboard: 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z',
  event: 'M5 6h14v14H5zM5 10h14M9 3v4M15 3v4',
  video: 'M3 5h18v14H3zM10 9l5 3-5 3z',
  company: 'M5 21V4h9v17M14 9h5v12M3 21h18M8 8h3M8 12h3M8 16h3',
  loan: 'M3 6h18v12H3zM12 9.5a2.5 2.5 0 1 0 0 5 2.5 2.5 0 0 0 0-5M6 12h.01M18 12h.01',
  close: 'M6 6l12 12M18 6L6 18',
  previous: 'M15 5l-7 7 7 7',
  next: 'M9 5l7 7-7 7',
  logOut: 'M10 4H5v16h5M9 12h11M16 8l4 4-4 4',
}

export type IconName = keyof typeof paths

function Icon({ name, className = '' }: { name: IconName; className?: string }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={2}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={`size-5 shrink-0 ${className}`}
    >
      <path d={paths[name]} />
    </svg>
  )
}

export default Icon
