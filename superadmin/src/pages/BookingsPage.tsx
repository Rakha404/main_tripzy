import React, { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useSearchParams } from 'react-router-dom';
import { toast } from 'sonner';
import { CheckCircle2, Eye, RefreshCw, Search } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import { formatDate, formatDateTime, formatRupiah } from '@/lib/format';
import { useAuth } from '@/context/AuthContext';
import type { AdminBookingDetail, AdminBookingItem, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';

export function BookingsPage() {
  const [searchParams] = useSearchParams();
  const { hasPermission } = useAuth();
  const canProcessRefund = hasPermission('refund.process');
  const qc = useQueryClient();

  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState('ALL');
  const [refundFilter, setRefundFilter] = useState(
    searchParams.get('refundStatus') ?? 'ALL',
  );
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');

  const [detailId, setDetailId] = useState<string | null>(null);
  const [manualRefundOpen, setManualRefundOpen] = useState(false);
  const [refundNote, setRefundNote] = useState('');

  const listQuery = useQuery({
    queryKey: ['admin', 'bookings', { page, status: statusFilter, refund: refundFilter, search }],
    queryFn: () =>
      requestData<PaginatedResult<AdminBookingItem>>(
        api.get('/admin/bookings', {
          params: {
            page,
            limit: 10,
            status: statusFilter !== 'ALL' ? statusFilter : undefined,
            refundStatus: refundFilter !== 'ALL' ? refundFilter : undefined,
            search: search || undefined,
          },
        }),
      ),
  });

  const detailQuery = useQuery({
    queryKey: ['admin', 'bookings', detailId],
    queryFn: () => requestData<AdminBookingDetail>(api.get(`/admin/bookings/${detailId}`)),
    enabled: !!detailId,
  });

  const autoRefundMutation = useMutation({
    mutationFn: (id: string) =>
      requestData<{ outcome: string }>(api.post(`/admin/bookings/${id}/refund/auto`)),
    onSuccess: (res) => {
      toast.info(`Hasil proses refund otomatis Midtrans: ${res.outcome}`);
      qc.invalidateQueries({ queryKey: ['admin', 'bookings'] });
      qc.invalidateQueries({ queryKey: ['dashboard'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const manualRefundMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.patch(`/admin/bookings/${detailId}/refund`, { note: refundNote.trim() }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setManualRefundOpen(false);
      setRefundNote('');
      qc.invalidateQueries({ queryKey: ['admin', 'bookings'] });
      qc.invalidateQueries({ queryKey: ['dashboard'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(1);
    setSearch(searchInput.trim());
  };

  const detail = detailQuery.data;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Booking & Pengembalian Dana (Refund)"
        description="Pantau seluruh transaksi booking, riwayat pembayaran Midtrans, dan proses refund wisatawan."
      />

      <Card>
        <CardContent className="p-4">
          <form onSubmit={handleSearch} className="flex flex-col gap-3 sm:flex-row">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Cari kode booking (TRZ-...), nama, atau email..."
                className="pl-9"
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
              />
            </div>
            <Select
              value={statusFilter}
              onValueChange={(v) => {
                setStatusFilter(v);
                setPage(1);
              }}
            >
              <SelectTrigger className="w-full sm:w-48">
                <SelectValue placeholder="Status Booking" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Status Booking</SelectItem>
                <SelectItem value="PENDING_PAYMENT">PENDING_PAYMENT</SelectItem>
                <SelectItem value="PAID">PAID</SelectItem>
                <SelectItem value="EXPIRED">EXPIRED</SelectItem>
                <SelectItem value="CANCELLED">CANCELLED</SelectItem>
              </SelectContent>
            </Select>
            <Select
              value={refundFilter}
              onValueChange={(v) => {
                setRefundFilter(v);
                setPage(1);
              }}
            >
              <SelectTrigger className="w-full sm:w-44">
                <SelectValue placeholder="Status Refund" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Refund</SelectItem>
                <SelectItem value="PENDING">Refund Menunggu</SelectItem>
                <SelectItem value="REFUNDED">Sudah Refund</SelectItem>
                <SelectItem value="NONE">Tanpa Refund</SelectItem>
              </SelectContent>
            </Select>
            <Button type="submit" variant="secondary">
              Cari
            </Button>
          </form>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {listQuery.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat daftar booking...</div>
        ) : !listQuery.data?.items.length ? (
          <EmptyState title="Tidak ada pesanan ditemukan" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Kode & Pemesan</TableHead>
                  <TableHead>Trip</TableHead>
                  <TableHead>Total</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Refund</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {listQuery.data.items.map((b) => (
                  <TableRow key={b.id}>
                    <TableCell>
                      <div className="font-mono text-xs font-bold text-foreground">
                        {b.bookingCode}
                      </div>
                      <div className="text-xs font-medium">{b.user.name}</div>
                      <div className="text-[11px] text-muted-foreground">{b.user.email}</div>
                    </TableCell>
                    <TableCell>
                      <div className="text-xs font-medium">{b.trip.title}</div>
                      <div className="text-[11px] text-muted-foreground">
                        Berangkat {formatDate(b.trip.departureDate)} • {b.participantCount} org
                      </div>
                    </TableCell>
                    <TableCell className="text-xs font-semibold tabular-nums">
                      {formatRupiah(b.totalAmount)}
                    </TableCell>
                    <TableCell>
                      <StatusBadge status={b.status} />
                    </TableCell>
                    <TableCell>
                      <div className="space-y-0.5">
                        <StatusBadge status={b.refundStatus} />
                        {b.refundAmount ? (
                          <div className="text-[11px] text-muted-foreground tabular-nums">
                            {formatRupiah(b.refundAmount)}
                          </div>
                        ) : null}
                      </div>
                    </TableCell>
                    <TableCell className="text-right">
                      <Button variant="outline" size="sm" onClick={() => setDetailId(b.id)}>
                        <Eye className="h-3.5 w-3.5" />
                        Detail
                      </Button>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
            <Pagination meta={listQuery.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>

      {/* Booking Detail & Refund Modal */}
      <Dialog open={!!detailId} onOpenChange={(o) => !o && setDetailId(null)}>
        <DialogContent className="max-w-3xl">
          <DialogHeader>
            <DialogTitle className="font-mono">
              {detail?.bookingCode ?? 'Detail Pesanan'}
            </DialogTitle>
            <DialogDescription>
              {detail?.trip.title} • Pemesan: {detail?.user.name} ({detail?.user.phone})
            </DialogDescription>
          </DialogHeader>

          {detailQuery.isLoading || !detail ? (
            <div className="py-6 text-center text-sm text-muted-foreground">
              Memuat detail pesanan...
            </div>
          ) : (
            <div className="space-y-5 text-sm">
              <div className="grid gap-3 rounded-lg border bg-muted/30 p-4 sm:grid-cols-3">
                <div>
                  <div className="text-xs text-muted-foreground">Status Booking</div>
                  <div className="mt-1">
                    <StatusBadge status={detail.status} />
                  </div>
                </div>
                <div>
                  <div className="text-xs text-muted-foreground">Total Tagihan</div>
                  <div className="mt-1 font-semibold tabular-nums">
                    {formatRupiah(detail.totalAmount)} ({detail.participantCount} peserta)
                  </div>
                </div>
                <div>
                  <div className="text-xs text-muted-foreground">Status Refund</div>
                  <div className="mt-1 flex items-center gap-2">
                    <StatusBadge status={detail.refund.status} />
                    {detail.refund.amount ? (
                      <span className="text-xs font-semibold tabular-nums">
                        {formatRupiah(detail.refund.amount)}
                      </span>
                    ) : null}
                  </div>
                </div>
                {detail.cancelReason ? (
                  <div className="sm:col-span-3">
                    <div className="text-xs text-muted-foreground">Alasan Pembatalan</div>
                    <div className="text-xs font-medium text-red-700">{detail.cancelReason}</div>
                  </div>
                ) : null}
                {detail.refund.account ? (
                  <div className="sm:col-span-3">
                    <div className="text-xs text-muted-foreground">Rekening Tujuan Refund</div>
                    <pre className="mt-1 rounded bg-background p-2 font-mono text-xs border">
                      {typeof detail.refund.account === 'string'
                        ? detail.refund.account
                        : JSON.stringify(detail.refund.account, null, 2)}
                    </pre>
                  </div>
                ) : null}
              </div>

              {detail.passengers.length > 0 ? (
                <div className="space-y-2">
                  <Label className="text-xs text-muted-foreground">
                    Daftar Peserta ({detail.passengers.length})
                  </Label>
                  <div className="grid gap-2 sm:grid-cols-2">
                    {detail.passengers.map((p) => (
                      <div
                        key={p.id}
                        className="flex items-center justify-between rounded-md border px-3 py-2 text-xs"
                      >
                        <div>
                          <div className="font-medium">{p.fullName}</div>
                          <div className="text-muted-foreground">{p.phone || '-'}</div>
                        </div>
                        <Badge variant={p.isCheckedIn ? 'success' : 'secondary'}>
                          {p.isCheckedIn ? 'Check-in' : 'Belum'}
                        </Badge>
                      </div>
                    ))}
                  </div>
                </div>
              ) : null}

              {detail.payments.length > 0 ? (
                <div className="space-y-2">
                  <Label className="text-xs text-muted-foreground">Riwayat Pembayaran</Label>
                  <div className="space-y-1.5">
                    {detail.payments.map((pay) => (
                      <div
                        key={pay.orderId}
                        className="flex flex-wrap items-center justify-between gap-2 rounded-md border px-3 py-2 text-xs"
                      >
                        <div>
                          <span className="font-mono font-semibold">{pay.orderId}</span>
                          {pay.paymentMethod ? ` • ${pay.paymentMethod}` : ''}
                        </div>
                        <div className="flex items-center gap-2">
                          <span className="font-semibold tabular-nums">
                            {formatRupiah(pay.amount)}
                          </span>
                          <StatusBadge status={pay.status} />
                        </div>
                      </div>
                    ))}
                  </div>
                </div>
              ) : null}

              {detail.history.length > 0 ? (
                <div className="space-y-2">
                  <Label className="text-xs text-muted-foreground">Log Perubahan Status</Label>
                  <div className="space-y-1.5">
                    {detail.history.map((h, i) => (
                      <div key={i} className="rounded-md border px-3 py-2 text-xs">
                        <div className="flex items-center justify-between">
                          <span className="font-medium">
                            {h.fromStatus ?? 'NEW'} → {h.toStatus}
                          </span>
                          <span className="text-muted-foreground">
                            {formatDateTime(h.createdAt)}
                          </span>
                        </div>
                        {h.note ? <div className="mt-0.5 text-muted-foreground">{h.note}</div> : null}
                      </div>
                    ))}
                  </div>
                </div>
              ) : null}

              {canProcessRefund && detail.refund.status === 'PENDING' ? (
                <DialogFooter className="gap-2 border-t pt-4">
                  <Button
                    variant="outline"
                    disabled={autoRefundMutation.isPending}
                    onClick={() => autoRefundMutation.mutate(detail.id)}
                  >
                    <RefreshCw
                      className={`h-4 w-4 ${autoRefundMutation.isPending ? 'animate-spin' : ''}`}
                    />
                    Coba Auto Refund (Midtrans)
                  </Button>
                  <Button
                    onClick={() => {
                      setRefundNote('');
                      setManualRefundOpen(true);
                    }}
                  >
                    <CheckCircle2 className="h-4 w-4" />
                    Tandai Refund Manual Selesai
                  </Button>
                </DialogFooter>
              ) : null}
            </div>
          )}
        </DialogContent>
      </Dialog>

      {/* Mark Manual Refund Done Dialog */}
      <Dialog open={manualRefundOpen} onOpenChange={setManualRefundOpen}>
        <DialogContent className="max-w-md">
          <DialogHeader>
            <DialogTitle>Konfirmasi Refund Manual Selesai</DialogTitle>
            <DialogDescription>
              Pastikan dana sebesar {formatRupiah(detail?.refund.amount)} sudah ditransfer ke
              rekening wisatawan.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              manualRefundMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label>Keterangan / Bukti Referensi Transfer (maks 150 karakter)</Label>
              <Input
                required
                maxLength={150}
                value={refundNote}
                onChange={(e) => setRefundNote(e.target.value)}
                placeholder="Transfer BCA 14 Des 14.20, ref 8812"
              />
            </div>
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => setManualRefundOpen(false)}
              >
                Batal
              </Button>
              <Button type="submit" disabled={manualRefundMutation.isPending}>
                {manualRefundMutation.isPending ? 'Menyimpan...' : 'Tandai Selesai'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  );
}
