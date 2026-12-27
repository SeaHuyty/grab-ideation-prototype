import { useCallback, useEffect, useState } from 'react'
import { errorMessage } from './api.ts'

/** Loads a list when the page opens, and again with `reload`. `load` must not change. */
export function useList<T>(load: () => Promise<T[]>) {
  const [items, setItems] = useState<T[] | null>(null)
  const [error, setError] = useState('')

  const reload = useCallback(
    () =>
      load().then(
        (items) => {
          setItems(items)
          setError('')
        },
        (error: unknown) => setError(errorMessage(error)),
      ),
    [load],
  )

  useEffect(() => {
    void reload()
  }, [reload])

  return { items, error, setError, reload }
}
