import { NavLink, Outlet, useNavigate } from 'react-router'
import logo from '../assets/grab.png'
import { clearToken } from '../lib/session.ts'
import Icon, { type IconName } from './Icon.tsx'

const links: { to: string; label: string; icon: IconName }[] = [
  { to: '/dashboard', label: 'Dashboard', icon: 'dashboard' },
  { to: '/test-drive-events', label: 'Test drive events', icon: 'event' },
  { to: '/ev-videos', label: 'EV videos', icon: 'video' },
  { to: '/partner-companies', label: 'Partner companies', icon: 'company' },
  { to: '/loan-applications', label: 'Loan applications', icon: 'application' },
  { to: '/loan-repayments', label: 'Loan repayments', icon: 'loan' },
]

const itemClass =
  'flex items-center gap-3 rounded-lg px-2.5 py-2 text-sm font-medium whitespace-nowrap focus-visible:outline-2 focus-visible:outline-brand sm:px-3 lg:py-2.5'

function Layout() {
  const navigate = useNavigate()

  function logOut() {
    clearToken()
    void navigate('/login', { replace: true })
  }

  return (
    <div className="min-h-dvh bg-gray-100 lg:flex">
      {/* A bar at the top on small screens, a menu on the left on large ones. */}
      <header className="flex flex-wrap items-center gap-x-4 gap-y-2 border-b border-gray-200 bg-white px-4 py-3 sm:px-6 lg:sticky lg:top-0 lg:h-dvh lg:w-60 lg:shrink-0 lg:flex-col lg:flex-nowrap lg:items-stretch lg:gap-y-8 lg:overflow-y-auto lg:border-r lg:border-b-0 lg:px-5 lg:py-7">
        <div className="lg:px-3">
          {/* The picture has empty space above and below the logo. This hides it. */}
          <img
            src={logo}
            alt="Grab"
            className="aspect-[800/320] w-24 object-cover object-[50%_41%]"
          />
          <p className="mt-1 text-sm font-medium text-gray-900">EV Team Portal</p>
        </div>
        <nav className="order-last flex w-full flex-wrap gap-1 lg:order-none lg:flex-col">
          {links.map(({ to, label, icon }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `${itemClass} ${
                  isActive
                    ? 'bg-brand/10 font-semibold text-brand-dark'
                    : 'text-gray-700 hover:bg-gray-100'
                }`
              }
            >
              <Icon name={icon} className="hidden sm:block" />
              {label}
            </NavLink>
          ))}
        </nav>
        <button
          type="button"
          onClick={logOut}
          className={`${itemClass} ml-auto cursor-pointer text-gray-700 hover:bg-gray-100 lg:mt-auto lg:ml-0`}
        >
          <Icon name="logOut" className="hidden sm:block" />
          Log out
        </button>
      </header>

      <main className="mx-auto w-full max-w-7xl min-w-0 p-4 sm:p-6 lg:flex-1 lg:p-8">
        <Outlet />
      </main>
    </div>
  )
}

export default Layout
