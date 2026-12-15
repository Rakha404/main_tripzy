import { Badge, type BadgeProps } from '@/components/ui/badge';

const STATUS_MAP: Record<string, { label: string; variant: BadgeProps['variant'] }> = {
  // User Roles
  ADMIN: { label: 'ADMIN', variant: 'default' },
  SUPERADMIN: { label: 'SUPERADMIN', variant: 'default' },
  BIRO: { label: 'BIRO', variant: 'info' },
  WISATAWAN: { label: 'WISATAWAN', variant: 'secondary' },

  // Bureau Verification
  UNVERIFIED: { label: 'Belum Ajukan', variant: 'secondary' },
  PENDING: { label: 'Menunggu', variant: 'warning' },
  VERIFIED: { label: 'Terverifikasi', variant: 'success' },
  REJECTED: { label: 'Ditolak', variant: 'destructive' },

  // Trip Status
  DRAFT: { label: 'Draft', variant: 'secondary' },
  PUBLISHED: { label: 'Dipublikasi', variant: 'success' },
  CLOSED: { label: 'Ditutup', variant: 'warning' },
  CANCELLED: { label: 'Dibatalkan', variant: 'destructive' },
  COMPLETED: { label: 'Selesai', variant: 'info' },

  // Booking & Payment Status
  PENDING_PAYMENT: { label: 'Menunggu Bayar', variant: 'warning' },
  PAID: { label: 'Lunas', variant: 'success' },
  SETTLEMENT: { label: 'Lunas', variant: 'success' },
  EXPIRED: { label: 'Kedaluwarsa', variant: 'secondary' },
  NONE: { label: 'Tidak Ada', variant: 'secondary' },
  REFUNDED: { label: 'Sudah Refund', variant: 'info' },

  // Delivery Status
  SENT: { label: 'Terkirim', variant: 'success' },
  FAILED: { label: 'Gagal', variant: 'destructive' },
  SKIPPED: { label: 'Dilewati', variant: 'secondary' },

  // Channels
  EMAIL: { label: 'Email', variant: 'info' },
  PUSH: { label: 'Push', variant: 'default' },
};

export function StatusBadge({
  status,
  label,
}: {
  status: string;
  label?: string;
}) {
  const mapped = STATUS_MAP[status] ?? { label: status, variant: 'outline' as const };
  return <Badge variant={mapped.variant}>{label ?? mapped.label}</Badge>;
}
