import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import {
  api,
  getStoredAuth,
  requestData,
  setStoredAuth,
  type StoredAuth,
} from '@/lib/api';
import type { AuthUser, LoginResponse, MyPermissionsResponse, UserItem } from '@/types/api';

interface AuthContextValue {
  user: AuthUser | null;
  roles: string[];
  permissions: string[];
  isAuthenticated: boolean;
  isLoading: boolean;
  isSuperadmin: boolean;
  hasPermission: (code: string) => boolean;
  hasAnyPermission: (codes: string[]) => boolean;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  reloadSession: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [auth, setAuth] = useState<StoredAuth | null>(() => getStoredAuth());
  const [roles, setRoles] = useState<string[]>([]);
  const [permissions, setPermissions] = useState<string[]>([]);
  const [isLoading, setIsLoading] = useState<boolean>(() => !!getStoredAuth());

  const clearAuth = useCallback(() => {
    setStoredAuth(null);
    setAuth(null);
    setRoles([]);
    setPermissions([]);
  }, []);

  const loadPermissionsAndProfile = useCallback(async () => {
    const current = getStoredAuth();
    if (!current) {
      setIsLoading(false);
      return;
    }

    try {
      const [me, perms] = await Promise.all([
        requestData<UserItem>(api.get('/users/me')),
        requestData<MyPermissionsResponse>(api.get('/me/permissions')),
      ]);

      if (me.role !== 'ADMIN') {
        clearAuth();
        return;
      }

      const nextUser: AuthUser = {
        id: me.id,
        name: me.name,
        email: me.email,
        phone: me.phone,
        role: me.role,
        city: me.city,
        province: me.province,
      };
      const updated: StoredAuth = { ...current, user: nextUser };
      setStoredAuth(updated);
      setAuth(updated);
      setRoles(perms.roles ?? []);
      setPermissions(perms.permissions ?? []);
    } catch {
      // Interceptor will clear auth if refresh fails
      if (!getStoredAuth()) {
        clearAuth();
      }
    } finally {
      setIsLoading(false);
    }
  }, [clearAuth]);

  useEffect(() => {
    loadPermissionsAndProfile();
  }, [loadPermissionsAndProfile]);

  useEffect(() => {
    const handleUpdated = (e: Event) => {
      const detail = (e as CustomEvent<StoredAuth>).detail;
      if (detail) setAuth(detail);
    };
    const handleExpired = () => {
      clearAuth();
      setIsLoading(false);
    };

    window.addEventListener('tripzy:auth-updated', handleUpdated);
    window.addEventListener('tripzy:auth-expired', handleExpired);
    return () => {
      window.removeEventListener('tripzy:auth-updated', handleUpdated);
      window.removeEventListener('tripzy:auth-expired', handleExpired);
    };
  }, [clearAuth]);

  const login = useCallback(
    async (email: string, password: string) => {
      const data = await requestData<LoginResponse>(
        api.post('/auth/login', { email: email.trim(), password }),
      );

      if (data.user.role !== 'ADMIN') {
        try {
          await api.post('/auth/logout', { refreshToken: data.refreshToken });
        } catch {
          // ignore
        }
        throw new Error(
          `Akses ditolak. Akun Anda berperan sebagai ${data.user.role}, bukan ADMIN/SUPERADMIN.`,
        );
      }

      const stored: StoredAuth = {
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
        user: data.user,
      };
      setStoredAuth(stored);
      setAuth(stored);

      const perms = await requestData<MyPermissionsResponse>(api.get('/me/permissions'));
      setRoles(perms.roles ?? []);
      setPermissions(perms.permissions ?? []);
    },
    [],
  );

  const logout = useCallback(async () => {
    const current = getStoredAuth();
    clearAuth();
    if (current?.refreshToken) {
      try {
        await api.post('/auth/logout', { refreshToken: current.refreshToken });
      } catch {
        // ignore network errors during logout
      }
    }
  }, [clearAuth]);

  const permissionSet = useMemo(() => new Set(permissions), [permissions]);
  const isSuperadmin = useMemo(() => roles.includes('SUPERADMIN'), [roles]);

  const hasPermission = useCallback(
    (code: string) => isSuperadmin || permissionSet.has(code),
    [isSuperadmin, permissionSet],
  );

  const hasAnyPermission = useCallback(
    (codes: string[]) => isSuperadmin || codes.some((c) => permissionSet.has(c)),
    [isSuperadmin, permissionSet],
  );

  const value = useMemo<AuthContextValue>(
    () => ({
      user: auth?.user ?? null,
      roles,
      permissions,
      isAuthenticated: !!auth?.accessToken && auth.user.role === 'ADMIN',
      isLoading,
      isSuperadmin,
      hasPermission,
      hasAnyPermission,
      login,
      logout,
      reloadSession: loadPermissionsAndProfile,
    }),
    [
      auth,
      roles,
      permissions,
      isLoading,
      isSuperadmin,
      hasPermission,
      hasAnyPermission,
      login,
      logout,
      loadPermissionsAndProfile,
    ],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used inside AuthProvider');
  }
  return ctx;
}
