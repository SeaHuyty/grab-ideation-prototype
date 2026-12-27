import type { ReactNode } from 'react'

type Props = {
  title: string
  description: string
  /** A button on the right. */
  action?: ReactNode
}

/** The top of every page. */
function PageHeader({ title, description, action }: Props) {
  return (
    <header className="mb-6 flex flex-wrap items-center justify-between gap-3">
      <div>
        <h1 className="text-2xl font-bold text-gray-900">{title}</h1>
        <p className="mt-1 text-sm text-gray-600">{description}</p>
      </div>
      {action}
    </header>
  )
}

export default PageHeader
