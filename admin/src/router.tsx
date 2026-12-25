import { BrowserRouter, Navigate, Outlet, Route, Routes } from 'react-router'
import { getToken } from './lib/session.ts'
import Dashboard from './pages/Dashboard.tsx'
import Login from './pages/Login.tsx'

function RequireLogin() {
  return getToken() ? <Outlet /> : <Navigate to="/login" replace />
}

function Router() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route element={<RequireLogin />}>
          <Route path="/dashboard" element={<Dashboard />} />
        </Route>
        <Route path="*" element={<Navigate to="/dashboard" replace />} />
      </Routes>
    </BrowserRouter>
  )
}

export default Router
