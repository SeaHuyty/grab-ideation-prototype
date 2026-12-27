import { API_URL, NETWORK_ERROR } from './api.ts'
import { saveToken } from './session.ts'

const errorMessages: Record<number, string> = {
  400: 'Enter a valid email and password.',
  401: 'Wrong email or password.',
  429: 'Too many attempts. Wait 15 minutes, then try again.',
}

/** Logs in and keeps the token. On failure, throws an error with a message to show. */
export async function login(email: string, password: string) {
  let response: Response
  try {
    response = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    })
  } catch {
    throw new Error(NETWORK_ERROR)
  }

  if (!response.ok) {
    throw new Error(errorMessages[response.status] ?? 'Something went wrong. Try again.')
  }

  const body: { data: { accessToken: string } } = await response.json()
  saveToken(body.data.accessToken)
}
