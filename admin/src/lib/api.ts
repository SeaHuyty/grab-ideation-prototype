import { clearToken, getToken } from './session.ts'

export const API_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:3000'

export const NETWORK_ERROR = "Can't reach the server. Check your connection, then try again."

export function errorMessage(error: unknown) {
  return error instanceof Error ? error.message : 'Something went wrong. Try again.'
}

/** Calls the API as the logged-in admin. On failure, throws an error with a message to show. */
export async function api<T>(method: string, path: string, body?: object): Promise<T> {
  const isForm = body instanceof FormData
  let response: Response
  try {
    response = await fetch(`${API_URL}${path}`, {
      method,
      headers: {
        Authorization: `Bearer ${getToken()}`,

        ...(body && !isForm && { 'Content-Type': 'application/json' }),
      },
      body: isForm ? body : body && JSON.stringify(body),
    })
  } catch {
    throw new Error(NETWORK_ERROR)
  }

  if (response.status === 401) {
    clearToken()
    window.location.assign('/login')
    throw new Error('Your session has ended. Log in again.')
  }
  if (response.status === 204) return undefined as T

  const result = await response.json().catch(() => null)
  if (!response.ok) {
    const message: string | string[] | undefined = result?.message
    throw new Error([message ?? 'Something went wrong. Try again.'].flat().join('. '))
  }
  return result.data
}
