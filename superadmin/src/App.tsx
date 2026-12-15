import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { Toaster } from 'sonner';
import { AuthProvider } from '@/context/AuthContext';
import { ProtectedRoute } from '@/components/auth/ProtectedRoute';
import { AppLayout } from '@/components/layout/AppLayout';
import { LoginPage } from '@/pages/LoginPage';
import { DashboardPage } from '@/pages/DashboardPage';
import { BureausPage } from '@/pages/BureausPage';
import { TripsPage } from '@/pages/TripsPage';
import { BookingsPage } from '@/pages/BookingsPage';
import { BookingLogsPage } from '@/pages/BookingLogsPage';
import { RatingsPage } from '@/pages/RatingsPage';
import { CategoriesPage } from '@/pages/CategoriesPage';
import { DestinationsPage } from '@/pages/DestinationsPage';
import { VehicleTypesPage } from '@/pages/VehicleTypesPage';
import { UsersPage } from '@/pages/UsersPage';
import { RbacRolesPage } from '@/pages/RbacRolesPage';
import { RbacAuditLogsPage } from '@/pages/RbacAuditLogsPage';
import { NotificationDeliveriesPage } from '@/pages/NotificationDeliveriesPage';
import { LoginLogsPage } from '@/pages/LoginLogsPage';
import { ProfilePage } from '@/pages/ProfilePage';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});

export function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <BrowserRouter>
          <Routes>
            <Route path="/login" element={<LoginPage />} />

            <Route element={<ProtectedRoute />}>
              <Route element={<AppLayout />}>
                <Route element={<ProtectedRoute permission="dashboard.admin" />}>
                  <Route index element={<DashboardPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="bureau.verify" />}>
                  <Route path="/bureaus" element={<BureausPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="trip.moderate" />}>
                  <Route path="/trips" element={<TripsPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="booking.view_all" />}>
                  <Route path="/bookings" element={<BookingsPage />} />
                  <Route path="/booking-logs" element={<BookingLogsPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="rating.moderate" />}>
                  <Route path="/ratings" element={<RatingsPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="master.manage" />}>
                  <Route path="/categories" element={<CategoriesPage />} />
                  <Route path="/destinations" element={<DestinationsPage />} />
                  <Route path="/vehicle-types" element={<VehicleTypesPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="user.read" />}>
                  <Route path="/users" element={<UsersPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="role.read" />}>
                  <Route path="/rbac" element={<RbacRolesPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="rbac.audit" />}>
                  <Route path="/rbac/audit-logs" element={<RbacAuditLogsPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="notification.monitor" />}>
                  <Route path="/notifications" element={<NotificationDeliveriesPage />} />
                </Route>

                <Route element={<ProtectedRoute permission="loginlog.view" />}>
                  <Route path="/login-logs" element={<LoginLogsPage />} />
                </Route>

                <Route path="/profile" element={<ProfilePage />} />
                <Route path="*" element={<Navigate to="/" replace />} />
              </Route>
            </Route>
          </Routes>
        </BrowserRouter>
        <Toaster richColors position="top-right" />
      </AuthProvider>
    </QueryClientProvider>
  );
}

export default App;
