import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowUpRight,
  BellRing,
  Building2,
  Compass,
  CreditCard,
  RefreshCw,
  Star,
  Users,
} from 'lucide-react';
import { api, getApiErrorMessage, requestData } from '@/lib/api';
import { formatDateTime, formatNumber, formatRupiah } from '@/lib/format';
import type { AdminDashboardSummary } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Skeleton } from '@/components/ui/skeleton';

function StatBreakdown({
  title,
  items,
}: {
  title: string;
  items: { label: string; value: number; tone?: string }[];
}) {
  return (
    <Card>
      <CardHeader className="pb-3">
        <CardTitle className="text-sm font-semibold">{title}</CardTitle>
      </CardHeader>
      <CardContent className="space-y-2.5">
        {items.map((item) => (
          <div key={item.label} className="flex items-center justify-between text-sm">
            <span className="text-muted-foreground">{item.label}</span>
            <span className={`font-semibold tabular-nums ${item.tone ?? 'text-foreground'}`}>
              {formatNumber(item.value)}
            </span>
          </div>
        ))}
      </CardContent>
    </Card>
  );
}

export function DashboardPage() {
  const query = useQuery({
    queryKey: ['dashboard', 'admin', 'summary'],
    queryFn: () => requestData<AdminDashboardSummary>(api.get('/dashboard/admin/summary')),
  });

  const data = query.data;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Dashboard Superadmin"
        description={
          data?.generatedAt
            ? `Ringkasan operasional real-time • Diperbarui ${formatDateTime(data.generatedAt)}`
            : 'Ringkasan metrik operasional platform open trip Tripzy'
        }
        actions={
          <Button
            variant="outline"
            size="sm"
            onClick={() => query.refetch()}
            disabled={query.isFetching}
          >
            <RefreshCw className={`h-3.5 w-3.5 ${query.isFetching ? 'animate-spin' : ''}`} />
            Muat Ulang
          </Button>
        }
      />

      {query.isError ? (
        <Card className="border-red-200 bg-red-50">
          <CardContent className="py-5 text-sm text-red-700">
            {getApiErrorMessage(query.error)}
          </CardContent>
        </Card>
      ) : null}

      {query.isLoading || !data ? (
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {Array.from({ length: 4 }).map((_, i) => (
            <Skeleton key={i} className="h-32 rounded-xl" />
          ))}
        </div>
      ) : (
        <>
          {/* Primary KPI Row */}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <CardDescription>Pendapatan Booking Lunas</CardDescription>
                <CreditCard className="h-4 w-4 text-primary" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold tabular-nums">
                  {formatRupiah(data.revenue.paidBookingsAmount)}
                </div>
                <p className="mt-1 text-xs text-muted-foreground">
                  {formatNumber(data.revenue.paidParticipants)} peserta lunas
                </p>
              </CardContent>
            </Card>

            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <CardDescription>Antrean Verifikasi Biro</CardDescription>
                <Building2 className="h-4 w-4 text-amber-600" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold tabular-nums">
                  {formatNumber(data.bureaus.PENDING)}
                </div>
                <div className="mt-1 flex items-center justify-between text-xs">
                  <span className="text-muted-foreground">
                    Total terverifikasi: {formatNumber(data.bureaus.VERIFIED)}
                  </span>
                  <Link
                    to="/bureaus"
                    className="inline-flex items-center font-medium text-primary hover:underline"
                  >
                    Tinjau <ArrowUpRight className="ml-0.5 h-3 w-3" />
                  </Link>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <CardDescription>Refund Menunggu</CardDescription>
                <AlertTriangle className="h-4 w-4 text-red-600" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold tabular-nums">
                  {formatNumber(data.refunds.pendingCount)}
                </div>
                <div className="mt-1 flex items-center justify-between text-xs">
                  <span className="text-muted-foreground">
                    {formatRupiah(data.refunds.pendingAmount)}
                  </span>
                  <Link
                    to="/bookings?refundStatus=PENDING"
                    className="inline-flex items-center font-medium text-primary hover:underline"
                  >
                    Proses <ArrowUpRight className="ml-0.5 h-3 w-3" />
                  </Link>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <CardDescription>Rata-rata Rating Trip</CardDescription>
                <Star className="h-4 w-4 text-amber-500" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold tabular-nums">
                  {data.ratings.average.toFixed(2)}{' '}
                  <span className="text-sm font-normal text-muted-foreground">/ 5.0</span>
                </div>
                <div className="mt-1 flex items-center justify-between text-xs">
                  <span className="text-muted-foreground">
                    {formatNumber(data.ratings.lowScoreVisible)} ulasan bintang ≤ 2
                  </span>
                  <Link
                    to="/ratings"
                    className="inline-flex items-center font-medium text-primary hover:underline"
                  >
                    Moderasi <ArrowUpRight className="ml-0.5 h-3 w-3" />
                  </Link>
                </div>
              </CardContent>
            </Card>
          </div>

          {/* Breakdown Row */}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <StatBreakdown
              title="Pengguna Platform"
              items={[
                { label: 'Wisatawan', value: data.users.WISATAWAN },
                { label: 'Biro Perjalanan', value: data.users.BIRO },
                { label: 'Admin / Superadmin', value: data.users.ADMIN },
              ]}
            />
            <StatBreakdown
              title="Status Biro"
              items={[
                { label: 'Menunggu Verifikasi', value: data.bureaus.PENDING, tone: 'text-amber-600' },
                { label: 'Terverifikasi', value: data.bureaus.VERIFIED, tone: 'text-emerald-600' },
                { label: 'Ditolak', value: data.bureaus.REJECTED, tone: 'text-red-600' },
                { label: 'Belum Ajukan', value: data.bureaus.UNVERIFIED },
              ]}
            />
            <StatBreakdown
              title="Status Trip"
              items={[
                { label: 'Dipublikasi', value: data.trips.PUBLISHED, tone: 'text-emerald-600' },
                { label: 'Draft', value: data.trips.DRAFT },
                { label: 'Ditutup', value: data.trips.CLOSED },
                { label: 'Selesai', value: data.trips.COMPLETED, tone: 'text-sky-600' },
                { label: 'Dibatalkan', value: data.trips.CANCELLED, tone: 'text-red-600' },
              ]}
            />
            <StatBreakdown
              title="Status Booking"
              items={[
                { label: 'Menunggu Pembayaran', value: data.bookings.PENDING_PAYMENT, tone: 'text-amber-600' },
                { label: 'Lunas', value: data.bookings.PAID, tone: 'text-emerald-600' },
                { label: 'Kedaluwarsa', value: data.bookings.EXPIRED },
                { label: 'Dibatalkan', value: data.bookings.CANCELLED, tone: 'text-red-600' },
              ]}
            />
          </div>

          {/* Secondary Operational Row */}
          <div className="grid gap-4 lg:grid-cols-3">
            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <div>
                  <CardTitle className="text-sm font-semibold">Automasi Refund</CardTitle>
                  <CardDescription className="text-xs">Status antrean Midtrans</CardDescription>
                </div>
                <Compass className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Antrean Otomatis</span>
                  <span className="font-semibold tabular-nums">
                    {formatNumber(data.refundAutomation.autoQueue)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Butuh Proses Manual</span>
                  <span className="font-semibold text-red-600 tabular-nums">
                    {formatNumber(data.refundAutomation.needsManual)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Sudah Di-refund</span>
                  <span className="font-semibold text-emerald-600 tabular-nums">
                    {formatNumber(data.refundAutomation.refunded)}
                  </span>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <div>
                  <CardTitle className="text-sm font-semibold">Pengiriman Email & Push</CardTitle>
                  <CardDescription className="text-xs">Pipeline notifikasi</CardDescription>
                </div>
                <BellRing className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Terkirim</span>
                  <span className="font-semibold text-emerald-600 tabular-nums">
                    {formatNumber(data.notificationDeliveries.SENT)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Menunggu</span>
                  <span className="font-semibold tabular-nums">
                    {formatNumber(data.notificationDeliveries.PENDING)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Gagal</span>
                  <Link
                    to="/notifications"
                    className="font-semibold text-red-600 hover:underline tabular-nums"
                  >
                    {formatNumber(data.notificationDeliveries.FAILED)}
                  </Link>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardHeader className="flex flex-row items-center justify-between pb-2">
                <div>
                  <CardTitle className="text-sm font-semibold">Request Trip & Penawaran</CardTitle>
                  <CardDescription className="text-xs">Marketplace custom trip</CardDescription>
                </div>
                <Users className="h-4 w-4 text-muted-foreground" />
              </CardHeader>
              <CardContent className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Request Terbuka</span>
                  <span className="font-semibold tabular-nums">
                    {formatNumber(data.tripRequests.OPEN)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Request Terpenuhi</span>
                  <span className="font-semibold text-emerald-600 tabular-nums">
                    {formatNumber(data.tripRequests.AWARDED)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Penawaran Masuk / Diterima</span>
                  <span className="font-semibold tabular-nums">
                    {formatNumber(data.tripOffers.SUBMITTED)} /{' '}
                    {formatNumber(data.tripOffers.ACCEPTED)}
                  </span>
                </div>
              </CardContent>
            </Card>
          </div>
        </>
      )}
    </div>
  );
}
