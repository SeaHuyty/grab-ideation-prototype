import { NavLink, Outlet, useNavigate } from 'react-router'
import { clearToken } from '../lib/session.ts'

const links = [
  { to: '/dashboard', label: 'Dashboard' },
  { to: '/test-drive-events', label: 'Test drive events' },
  { to: '/ev-videos', label: 'EV videos' },
]

function Layout() {
  const navigate = useNavigate()

  function logOut() {
    clearToken()
    void navigate('/login', { replace: true })
  }

  return (
    <div className="min-h-dvh bg-gray-50">
      <header className="flex flex-wrap items-center gap-x-6 gap-y-2 border-b border-gray-200 bg-white px-6 py-3">
        <span className="font-bold text-brand-dark">Grab EV Team Portal</span>
        <nav className="flex flex-wrap gap-1">
          {links.map(({ to, label }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `rounded-lg px-3 py-2 text-sm font-medium ${
                  isActive ? 'bg-brand/10 text-brand-dark' : 'text-gray-700 hover:bg-gray-100'
                }`
              }
            >
              {label}
            </NavLink>
          ))}
        </nav>
        <button
          type="button"
          onClick={logOut}
          className="ml-auto cursor-pointer rounded-lg px-3 py-2 text-sm font-medium text-gray-700 hover:bg-gray-100"
        >
          Log out
        </button>
      </header>
      <Outlet />
    </div>
  )
}

export default Layout
