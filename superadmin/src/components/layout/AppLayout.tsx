import React, { useMemo, useState } from 'react';
import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import {
  Activity,
  Bell,
  Building2,
  Car,
  Compass,
  FileClock,
  KeyRound,
  LayoutDashboard,
  LogOut,
  MapPin,
  Menu,
  ReceiptText,
  ScrollText,
  ShieldCheck,
  Star,
  Tag,
  UserCog,
  Users,
  X,
} from 'lucide-react';
import { api } from '@/lib/api';
import { cn } from '@/lib/utils';
import { useAuth } from '@/context/AuthContext';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';

interface NavItem {
  to: string;
  label: string;
  icon: React.ComponentType<{ className?: string }>;
  permission?: string;
  end?: boolean;
}

interface NavGroup {
  title: string;
  items: NavItem[];
}

const NAV_GROUPS: NavGroup[] = [
  {
    title: 'Ringkasan',
    items: [
      { to: '/', label: 'Dashboard', icon: LayoutDashboard, permission: 'dashboard.admin', end: true },
    ],
  },
  {
    title: 'Operasional',
    items: [
      { to: '/bureaus', label: 'Verifikasi Biro', icon: Building2, permission: 'bureau.verify' },
      { to: '/trips', label: 'Moderasi Trip', icon: Compass, permission: 'trip.moderate' },
      { to: '/bookings', label: 'Booking & Refund', icon: ReceiptText, permission: 'booking.view_all' },
      { to: '/booking-logs', label: 'Log Booking', icon: FileClock, permission: 'booking.view_all' },
      { to: '/ratings', label: 'Moderasi Ulasan', icon: Star, permission: 'rating.moderate' },
    ],
  },
  {
    title: 'Master Data',
    items: [
      { to: '/categories', label: 'Kategori Trip', icon: Tag, permission: 'master.manage' },
      { to: '/destinations', label: 'Destinasi', icon: MapPin, permission: 'master.manage' },
      { to: '/vehicle-types', label: 'Tipe Kendaraan', icon: Car, permission: 'master.manage' },
    ],
  },
  {
    title: 'Akses & Sistem',
    items: [
      { to: '/users', label: 'Kelola User', icon: Users, permission: 'user.read' },
      { to: '/rbac', label: 'Role & Permission', icon: ShieldCheck, permission: 'role.read', end: true },
      { to: '/rbac/audit-logs', label: 'Audit Log RBAC', icon: ScrollText, permission: 'rbac.audit' },
      { to: '/notifications', label: 'Email & Push', icon: Bell, permission: 'notification.monitor' },
      { to: '/login-logs', label: 'Log Login', icon: KeyRound, permission: 'loginlog.view' },
    ],
  },
];

export function AppLayout() {
  const { user, roles, isSuperadmin, hasPermission, logout } = useAuth();
  const [mobileOpen, setMobileOpen] = useState(false);
  const navigate = useNavigate();

  const healthQuery = useQuery({
    queryKey: ['health'],
    queryFn: async () => {
      const res = await api.get('/health');
      return res.status === 200;
    },
    refetchInterval: 60_000,
    retry: false,
  });

  const visibleGroups = useMemo(
    () =>
      NAV_GROUPS.map((group) => ({
        ...group,
        items: group.items.filter((item) => !item.permission || hasPermission(item.permission)),
      })).filter((group) => group.items.length > 0),
    [hasPermission],
  );

  const handleLogout = async () => {
    await logout();
    navigate('/login', { replace: true });
  };

  const sidebarContent = (
    <div className="flex h-full flex-col bg-slate-950 text-slate-200">
      <div className="flex h-14 items-center justify-between border-b border-slate-800 px-4">
        <div className="flex items-center gap-2.5">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-primary text-primary-foreground font-bold">
            T
          </div>
          <div>
            <div className="text-sm font-bold tracking-tight text-white leading-none">
              Tripzy Console
            </div>
            <div className="mt-0.5 text-[11px] text-slate-400">
              {isSuperadmin ? 'Superadmin Panel' : 'Admin Panel'}
            </div>
          </div>
        </div>
        <button
          type="button"
          className="rounded-md p-1 text-slate-400 hover:bg-slate-800 hover:text-white lg:hidden"
          onClick={() => setMobileOpen(false)}
          aria-label="Tutup menu"
        >
          <X className="h-5 w-5" />
        </button>
      </div>

      <nav className="flex-1 space-y-5 overflow-y-auto px-3 py-4">
        {visibleGroups.map((group) => (
          <div key={group.title}>
            <div className="mb-1.5 px-2.5 text-[11px] font-semibold uppercase tracking-wider text-slate-400">
              {group.title}
            </div>
            <div className="space-y-0.5">
              {group.items.map((item) => {
                const Icon = item.icon;
                return (
                  <NavLink
                    key={item.to}
                    to={item.to}
                    end={item.end}
                    onClick={() => setMobileOpen(false)}
                    className={({ isActive }) =>
                      cn(
                        'flex items-center gap-2.5 rounded-lg px-2.5 py-2 text-sm font-medium transition-colors',
                        isActive
                          ? 'bg-primary text-primary-foreground shadow-sm'
                          : 'text-slate-300 hover:bg-slate-900 hover:text-white',
                      )
                    }
                  >
                    <Icon className="h-4 w-4 shrink-0" />
                    <span className="truncate">{item.label}</span>
                  </NavLink>
                );
              })}
            </div>
          </div>
        ))}
      </nav>

      <div className="border-t border-slate-800 p-3">
        <div className="flex items-center justify-between rounded-lg bg-slate-900/90 px-3 py-2 text-xs">
          <div className="flex items-center gap-2">
            <Activity
              className={cn(
                'h-3.5 w-3.5',
                healthQuery.isSuccess ? 'text-emerald-400' : 'text-amber-400',
              )}
            />
            <span className="text-slate-300">Status API</span>
          </div>
          <span
            className={cn(
              'font-medium',
              healthQuery.isSuccess
                ? 'text-emerald-400'
                : healthQuery.isError
                  ? 'text-red-400'
                  : 'text-slate-400',
            )}
          >
            {healthQuery.isSuccess ? 'Terhubung' : healthQuery.isError ? 'Terputus' : 'Mengecek...'}
          </span>
        </div>
      </div>
    </div>
  );

  return (
    <div className="flex min-h-screen bg-background">
      {/* Desktop sidebar */}
      <aside className="hidden w-64 shrink-0 lg:block">{sidebarContent}</aside>

      {/* Mobile drawer */}
      {mobileOpen ? (
        <div className="fixed inset-0 z-50 flex lg:hidden">
          <div
            className="fixed inset-0 bg-black/50"
            onClick={() => setMobileOpen(false)}
          />
          <aside className="relative z-10 w-64 max-w-[80vw]">{sidebarContent}</aside>
        </div>
      ) : null}

      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-30 flex h-14 items-center justify-between border-b bg-card/95 px-4 backdrop-blur supports-[backdrop-filter]:bg-card/80 sm:px-6">
          <div className="flex items-center gap-3">
            <Button
              variant="ghost"
              size="icon"
              className="lg:hidden"
              onClick={() => setMobileOpen(true)}
              aria-label="Buka navigasi"
            >
              <Menu className="h-5 w-5" />
            </Button>
            <div className="hidden sm:flex items-center gap-1.5">
              {roles.map((r) => (
                <Badge key={r} variant={r === 'SUPERADMIN' ? 'default' : 'secondary'}>
                  {r}
                </Badge>
              ))}
            </div>
          </div>

          <DropdownMenu>
            <DropdownMenuTrigger asChild>
              <button
                type="button"
                className="flex items-center gap-2.5 rounded-lg border bg-background px-2.5 py-1.5 text-left text-sm transition-colors hover:bg-muted"
              >
                <div className="flex h-7 w-7 items-center justify-center rounded-full bg-primary/15 text-xs font-semibold text-primary">
                  {user?.name?.charAt(0)?.toUpperCase() || 'A'}
                </div>
                <div className="hidden sm:block leading-tight">
                  <div className="text-xs font-semibold text-foreground">{user?.name}</div>
                  <div className="text-[11px] text-muted-foreground">{user?.email}</div>
                </div>
              </button>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end" className="w-56">
              <div className="px-2 py-1.5 text-xs">
                <div className="font-semibold text-foreground">{user?.name}</div>
                <div className="text-muted-foreground">{user?.email}</div>
              </div>
              <DropdownMenuSeparator />
              <DropdownMenuItem onClick={() => navigate('/profile')}>
                <UserCog className="h-4 w-4" />
                Profil & Keamanan
              </DropdownMenuItem>
              <DropdownMenuSeparator />
              <DropdownMenuItem
                className="text-red-600 focus:text-red-600"
                onClick={handleLogout}
              >
                <LogOut className="h-4 w-4" />
                Keluar
              </DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </header>

        <main className="flex-1 p-4 sm:p-6">
          <div className="mx-auto max-w-7xl space-y-6">
            <Outlet />
          </div>
        </main>
      </div>
    </div>
  );
}
