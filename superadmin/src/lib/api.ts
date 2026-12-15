import axios, { AxiosError, type InternalAxiosRequestConfig } from 'axios';
import type { AuthUser, ErrorResponse, RefreshResponse, StandardResponse } from '@/types/api';

const STORAGE_KEY = 'tripzy_superadmin_auth';

export interface StoredAuth {
  accessToken: string;
  refreshToken: string;
  user: AuthUser;
}

export function getStoredAuth(): StoredAuth | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as StoredAuth;
    if (!parsed?.accessToken || !parsed?.refreshToken || !parsed?.user) return null;
    return parsed;
  } catch {
    return null;
  }
}

export function setStoredAuth(auth: StoredAuth | null): void {
  if (!auth) {
    localStorage.removeItem(STORAGE_KEY);
    return;
  }
  localStorage.setItem(STORAGE_KEY, JSON.stringify(auth));
}

export const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api';

export const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  },
});

let refreshPromise: Promise<string | null> | null = null;

async function refreshAccessToken(): Promise<string | null> {
  const current = getStoredAuth();
  if (!current?.refreshToken) return null;

  try {
    const res = await axios.post<StandardResponse<RefreshResponse>>(
      `${API_BASE_URL}/auth/refresh`,
      { refreshToken: current.refreshToken },
      { headers: { 'Content-Type': 'application/json' } },
    );
    const data = res.data.data;
    const updated: StoredAuth = {
      accessToken: data.accessToken,
      refreshToken: data.refreshToken,
      user: current.user,
    };
    setStoredAuth(updated);
    window.dispatchEvent(new CustomEvent('tripzy:auth-updated', { detail: updated }));
    return data.accessToken;
  } catch {
    setStoredAuth(null);
    window.dispatchEvent(new Event('tripzy:auth-expired'));
    return null;
  }
}

api.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const auth = getStoredAuth();
  if (auth?.accessToken && !config.headers.Authorization) {
    config.headers.Authorization = `Bearer ${auth.accessToken}`;
  }
  return config;
});

api.interceptors.response.use(
  (response) => response,
  async (error: AxiosError<ErrorResponse>) => {
    const original = error.config as (InternalAxiosRequestConfig & { _retry?: boolean }) | undefined;
    const isAuthEndpoint =
      original?.url?.includes('/auth/login') || original?.url?.includes('/auth/refresh');

    if (error.response?.status === 401 && original && !original._retry && !isAuthEndpoint) {
      original._retry = true;
      if (!refreshPromise) {
        refreshPromise = refreshAccessToken().finally(() => {
          refreshPromise = null;
        });
      }
      const newToken = await refreshPromise;
      if (newToken) {
        original.headers.Authorization = `Bearer ${newToken}`;
        return api(original);
      }
    }

    return Promise.reject(error);
  },
);

export async function requestData<T>(promise: Promise<{ data: StandardResponse<T> }>): Promise<T> {
  const res = await promise;
  return res.data.data;
}

export async function requestWithMessage<T>(
  promise: Promise<{ data: StandardResponse<T> }>,
): Promise<{ message: string; data: T }> {
  const res = await promise;
  return { message: res.data.message, data: res.data.data };
}

export function getApiErrorMessage(error: unknown, fallback = 'Terjadi kesalahan pada server'): string {
  if (axios.isAxiosError<ErrorResponse>(error)) {
    const data = error.response?.data;
    if (data && typeof data === 'object') {
      if (data.errors && data.errors.length > 0) {
        return data.errors[0].message;
      }
      if (data.message) {
        return data.message;
      }
    }
    if (error.response?.status && error.response.status >= 500 && !data?.errorCode) {
      return 'Server backend tidak merespons. Pastikan API be_tripzy sudah berjalan di http://localhost:3000 (atau cek VITE_PROXY_TARGET).';
    }
    if (error.message === 'Network Error') {
      return 'Tidak dapat terhubung ke server backend. Pastikan API Tripzy sedang berjalan.';
    }
  }
  if (error instanceof Error && error.message) return error.message;
  return fallback;
}

export function resolveApiAssetUrl(path: string | null | undefined): string | null {
  if (!path) return null;
  if (path.startsWith('http://') || path.startsWith('https://')) return path;
  const cleanBase = API_BASE_URL.replace(/\/$/, '');
  const cleanPath = path.startsWith('/') ? path : `/${path}`;
  return `${cleanBase}${cleanPath}`;
}

export async function fetchProtectedBlob(path: string): Promise<{ url: string; contentType: string }> {
  const cleanPath = path.startsWith('/') ? path : `/${path}`;
  const res = await api.get<Blob>(cleanPath, { responseType: 'blob' });
  const contentType = String(
    res.headers['content-type'] || res.data.type || 'application/octet-stream',
  );
  return {
    url: URL.createObjectURL(res.data),
    contentType,
  };
}
