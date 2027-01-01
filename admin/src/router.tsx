import { BrowserRouter, Navigate, Outlet, Route, Routes } from 'react-router'
import Layout from './components/Layout.tsx'
import { getToken } from './lib/session.ts'
import Dashboard from './pages/Dashboard.tsx'
import EvVideos from './pages/EvVideos.tsx'
import LoanApplications from './pages/LoanApplications.tsx'
import LoanRepayments from './pages/LoanRepayments.tsx'
import Login from './pages/Login.tsx'
import PartnerCompanies from './pages/PartnerCompanies.tsx'
import TestDriveEvents from './pages/TestDriveEvents.tsx'

function RequireLogin() {
  return getToken() ? <Outlet /> : <Navigate to="/login" replace />
}

function Router() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route element={<RequireLogin />}>
          <Route element={<Layout />}>
            <Route path="/dashboard" element={<Dashboard />} />
            <Route path="/test-drive-events" element={<TestDriveEvents />} />
            <Route path="/ev-videos" element={<EvVideos />} />
            <Route path="/partner-companies" element={<PartnerCompanies />} />
            <Route path="/loan-applications" element={<LoanApplications />} />
            <Route path="/loan-repayments" element={<LoanRepayments />} />
          </Route>
        </Route>
        <Route path="*" element={<Navigate to="/dashboard" replace />} />
      </Routes>
    </BrowserRouter>
  )
}

export default Router
