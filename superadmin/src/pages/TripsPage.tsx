import React, { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Eye, EyeOff, Search } from 'lucide-react';
import {
  api,
  getApiErrorMessage,
  requestData,
  requestWithMessage,
  resolveApiAssetUrl,
} from '@/lib/api';
import { formatDate, formatRupiah } from '@/lib/format';
import type { PaginatedResult, TripCardView, TripDetailView } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { ConfirmDialog } from '@/components/shared/ConfirmDialog';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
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

export function TripsPage() {
  const qc = useQueryClient();
  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState('ALL');
  const [hiddenFilter, setHiddenFilter] = useState('ALL');
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');

  const [detailId, setDetailId] = useState<string | null>(null);
  const [hidingTrip, setHidingTrip] = useState<TripCardView | null>(null);
  const [hideReason, setHideReason] = useState('');
  const [unhidingTrip, setUnhidingTrip] = useState<TripCardView | null>(null);

  const listQuery = useQuery({
    queryKey: ['admin', 'trips', { page, status: statusFilter, hidden: hiddenFilter, search }],
    queryFn: () =>
      requestData<PaginatedResult<TripCardView>>(
        api.get('/admin/trips', {
          params: {
            page,
            limit: 10,
            status: statusFilter !== 'ALL' ? statusFilter : undefined,
            isHidden: hiddenFilter === 'ALL' ? undefined : hiddenFilter,
            search: search || undefined,
          },
        }),
      ),
  });

  const detailQuery = useQuery({
    queryKey: ['admin', 'trips', detailId],
    queryFn: () => requestData<TripDetailView>(api.get(`/admin/trips/${detailId}`)),
    enabled: !!detailId,
  });

  const hideMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.patch(`/admin/trips/${hidingTrip!.id}/hide`, { reason: hideReason.trim() }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setHidingTrip(null);
      setHideReason('');
      qc.invalidateQueries({ queryKey: ['admin', 'trips'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const unhideMutation = useMutation({
    mutationFn: (id: string) => requestWithMessage(api.patch(`/admin/trips/${id}/unhide`)),
    onSuccess: (res) => {
      toast.success(res.message);
      setUnhidingTrip(null);
      qc.invalidateQueries({ queryKey: ['admin', 'trips'] });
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
        title="Moderasi Trip"
        description="Pantau seluruh trip dari semua biro dan sembunyikan trip yang melanggar kebijakan."
      />

      <Card>
        <CardContent className="p-4">
          <form onSubmit={handleSearch} className="flex flex-col gap-3 sm:flex-row">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Cari judul trip, destinasi, atau nama biro..."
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
              <SelectTrigger className="w-full sm:w-44">
                <SelectValue placeholder="Status Trip" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Status</SelectItem>
                <SelectItem value="PUBLISHED">PUBLISHED</SelectItem>
                <SelectItem value="DRAFT">DRAFT</SelectItem>
                <SelectItem value="CLOSED">CLOSED</SelectItem>
                <SelectItem value="COMPLETED">COMPLETED</SelectItem>
                <SelectItem value="CANCELLED">CANCELLED</SelectItem>
              </SelectContent>
            </Select>
            <Select
              value={hiddenFilter}
              onValueChange={(v) => {
                setHiddenFilter(v);
                setPage(1);
              }}
            >
              <SelectTrigger className="w-full sm:w-44">
                <SelectValue placeholder="Moderasi" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Visibilitas</SelectItem>
                <SelectItem value="false">Tampil</SelectItem>
                <SelectItem value="true">Disembunyikan</SelectItem>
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
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat daftar trip...</div>
        ) : !listQuery.data?.items.length ? (
          <EmptyState title="Tidak ada trip ditemukan" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Trip & Destinasi</TableHead>
                  <TableHead>Biro</TableHead>
                  <TableHead>Berangkat</TableHead>
                  <TableHead>Harga / Sisa</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {listQuery.data.items.map((t) => {
                  const isHidden = !!t.moderation?.isHidden;
                  return (
                    <TableRow key={t.id}>
                      <TableCell>
                        <div className="font-medium text-foreground">{t.title}</div>
                        <div className="text-xs text-muted-foreground">{t.destination.label}</div>
                      </TableCell>
                      <TableCell className="text-xs">{t.bureau.companyName}</TableCell>
                      <TableCell className="text-xs text-muted-foreground">
                        {formatDate(t.departureDate)}
                      </TableCell>
                      <TableCell>
                        <div className="text-xs font-semibold tabular-nums">
                          {formatRupiah(t.price)}
                        </div>
                        <div className="text-[11px] text-muted-foreground tabular-nums">
                          Sisa {t.seatsLeft} / {t.capacity} kursi
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="flex flex-wrap gap-1">
                          <StatusBadge status={t.status} />
                          {isHidden ? <Badge variant="destructive">Disembunyikan</Badge> : null}
                        </div>
                      </TableCell>
                      <TableCell className="text-right">
                        <div className="inline-flex items-center gap-1">
                          <Button variant="ghost" size="sm" onClick={() => setDetailId(t.id)}>
                            <Eye className="h-3.5 w-3.5" />
                            Detail
                          </Button>
                          {isHidden ? (
                            <Button
                              variant="outline"
                              size="sm"
                              onClick={() => setUnhidingTrip(t)}
                            >
                              Tampilkan
                            </Button>
                          ) : (
                            <Button
                              variant="ghost"
                              size="sm"
                              className="text-red-600 hover:text-red-700"
                              onClick={() => {
                                setHidingTrip(t);
                                setHideReason('');
                              }}
                            >
                              <EyeOff className="h-3.5 w-3.5" />
                              Sembunyikan
                            </Button>
                          )}
                        </div>
                      </TableCell>
                    </TableRow>
                  );
                })}
              </TableBody>
            </Table>
            <Pagination meta={listQuery.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>

      {/* Trip Detail Modal */}
      <Dialog open={!!detailId} onOpenChange={(o) => !o && setDetailId(null)}>
        <DialogContent className="max-w-2xl">
          <DialogHeader>
            <DialogTitle>{detail?.title ?? 'Detail Trip'}</DialogTitle>
            <DialogDescription>
              {detail?.bureau.companyName} • {detail?.destination.label}
            </DialogDescription>
          </DialogHeader>
          {detailQuery.isLoading || !detail ? (
            <div className="py-6 text-center text-sm text-muted-foreground">Memuat detail trip...</div>
          ) : (
            <div className="space-y-4 text-sm">
              {detail.coverImageUrl ? (
                <img
                  src={resolveApiAssetUrl(detail.coverImageUrl) ?? undefined}
                  alt={detail.title}
                  className="h-48 w-full rounded-lg object-cover border"
                />
              ) : null}

              {detail.moderation?.isHidden ? (
                <div className="rounded-lg border border-red-200 bg-red-50 p-3 text-xs text-red-700">
                  <div className="font-semibold">Trip Sedang Disembunyikan</div>
                  <div>Alasan: {detail.moderation.hiddenReason}</div>
                </div>
              ) : null}

              <div className="grid gap-3 rounded-lg border bg-muted/30 p-3 sm:grid-cols-2">
                <div>
                  <span className="text-xs text-muted-foreground">Harga</span>
                  <div className="font-semibold">{formatRupiah(detail.price)}</div>
                </div>
                <div>
                  <span className="text-xs text-muted-foreground">Jadwal</span>
                  <div>
                    {formatDate(detail.departureDate)} s/d {formatDate(detail.returnDate)}
                  </div>
                </div>
                <div>
                  <span className="text-xs text-muted-foreground">Kendaraan</span>
                  <div>
                    {detail.vehicle
                      ? `${detail.vehicle.name} (${detail.vehicle.seatCount} kursi)`
                      : '-'}
                  </div>
                </div>
                <div>
                  <span className="text-xs text-muted-foreground">Akomodasi</span>
                  <div>{detail.accommodation?.name || '-'}</div>
                </div>
              </div>

              {detail.description ? (
                <div>
                  <Label className="text-xs text-muted-foreground">Deskripsi</Label>
                  <p className="mt-1 whitespace-pre-line text-xs leading-relaxed">
                    {detail.description}
                  </p>
                </div>
              ) : null}

              {detail.benefits.length > 0 ? (
                <div>
                  <Label className="text-xs text-muted-foreground">Benefit Paket</Label>
                  <div className="mt-1 flex flex-wrap gap-1.5">
                    {detail.benefits.map((b, i) => (
                      <Badge key={i} variant="secondary">
                        {b}
                      </Badge>
                    ))}
                  </div>
                </div>
              ) : null}
            </div>
          )}
        </DialogContent>
      </Dialog>

      {/* Hide Trip Modal */}
      <Dialog open={!!hidingTrip} onOpenChange={(o) => !o && setHidingTrip(null)}>
        <DialogContent className="max-w-md">
          <DialogHeader>
            <DialogTitle>Sembunyikan Trip</DialogTitle>
            <DialogDescription>
              Trip &ldquo;{hidingTrip?.title}&rdquo; tidak akan tampil ke wisatawan dan Biro akan
              menerima notifikasi alasan penarikan.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              hideMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label>Alasan (Wajib)</Label>
              <Textarea
                required
                rows={3}
                value={hideReason}
                onChange={(e) => setHideReason(e.target.value)}
                placeholder="Contoh: Foto tidak sesuai dengan destinasi atau harga menyesatkan"
              />
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setHidingTrip(null)}>
                Batal
              </Button>
              <Button type="submit" variant="destructive" disabled={hideMutation.isPending}>
                {hideMutation.isPending ? 'Memproses...' : 'Sembunyikan Trip'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!unhidingTrip}
        onOpenChange={(o) => !o && setUnhidingTrip(null)}
        title="Tampilkan Kembali Trip"
        description={`Trip "${unhidingTrip?.title}" akan ditampilkan kembali sesuai status aslinya (${unhidingTrip?.status}).`}
        confirmLabel="Tampilkan"
        variant="default"
        isPending={unhideMutation.isPending}
        onConfirm={() => unhidingTrip && unhideMutation.mutate(unhidingTrip.id)}
      />
    </div>
  );
}
