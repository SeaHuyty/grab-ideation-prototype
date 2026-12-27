import type { ReactNode } from 'react'

type Props = {
  title: string
  description: string
  action: ReactNode
}

/** Shown in place of a list that has nothing in it yet. */
function EmptyState({ title, description, action }: Props) {
  return (
    <div className="rounded-xl border border-gray-200 bg-white px-6 py-12 text-center">
      <h2 className="text-lg font-semibold text-gray-900">{title}</h2>
      <p className="mx-auto mt-2 mb-5 max-w-md text-sm text-gray-600">{description}</p>
      {action}
    </div>
  )
}

export default EmptyState
