import { useState, type SubmitEvent } from 'react'
import { Navigate, useNavigate } from 'react-router'
import loginImage from '../assets/login.png'
import { login } from '../lib/auth.ts'
import { getToken } from '../lib/session.ts'

const inputClass =
  'mt-2 block w-full rounded-lg border border-gray-400 bg-white px-4 py-3 text-base text-gray-900 focus:border-brand focus:outline-2 focus:outline-brand'

function Login() {
  const navigate = useNavigate()
  const [error, setError] = useState('')
  const [submitting, setSubmitting] = useState(false)

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    const form = new FormData(event.currentTarget)

    setError('')
    setSubmitting(true)
    try {
      await login(String(form.get('email')), String(form.get('password')))
      await navigate('/dashboard', { replace: true })
    } catch (error) {
      setError(error instanceof Error ? error.message : 'Something went wrong. Try again.')
    } finally {
      setSubmitting(false)
    }
  }

  if (getToken()) return <Navigate to="/dashboard" replace />

  return (
    <div className="flex min-h-dvh flex-col bg-white split:h-dvh split:flex-row">
      <img
        src={loginImage}
        width={627}
        height={786}
        alt="Grab EV Team Portal. Help Grab drivers switch to electric vehicles."
        className="aspect-[627/290] w-full object-cover object-top split:aspect-auto split:h-full split:w-1/2 split:shrink-0 split:object-left-top"
      />

      <div className="flex flex-1 flex-col px-6 py-8 split:overflow-y-auto">
        <main className="m-auto w-full max-w-sm">
          <h1 className="text-3xl font-bold text-gray-900">Log in to the team portal</h1>
          <p className="mt-2 text-gray-600">Welcome Back, Log in with your team account.</p>

          <form onSubmit={handleSubmit} className="mt-8 space-y-5">
            <div>
              <label htmlFor="email" className="text-sm font-medium text-gray-900">
                Email
              </label>
              <input
                id="email"
                name="email"
                type="email"
                autoComplete="username"
                required
                className={inputClass}
              />
            </div>

            <div>
              <label htmlFor="password" className="text-sm font-medium text-gray-900">
                Password
              </label>
              <input
                id="password"
                name="password"
                type="password"
                autoComplete="current-password"
                required
                className={inputClass}
              />
            </div>

            {error && (
              <p role="alert" className="text-sm font-medium text-red-700">
                {error}
              </p>
            )}

            <button
              type="submit"
              disabled={submitting}
              className="w-full cursor-pointer rounded-lg bg-brand-dark px-4 py-3 font-semibold text-white hover:bg-brand-dark/90 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand disabled:cursor-wait disabled:opacity-60"
            >
              {submitting ? 'Logging in…' : 'Log in'}
            </button>

            <button
              type="button"
              className="mx-auto block cursor-pointer rounded py-1 text-sm font-medium text-brand-dark hover:underline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand"
            >
              Forgot password?
            </button>
          </form>
        </main>

        <footer className="pt-8 text-center text-sm text-gray-600">
          Authorized personnel only
        </footer>
      </div>
    </div>
  )
}

export default Login
