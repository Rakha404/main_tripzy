import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { RefreshCw, RotateCcw } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import { formatDateTime, formatNumber } from '@/lib/format';
import type { DeliveryItem, DeliverySummary, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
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

export function NotificationDeliveriesPage() {
  const qc = useQueryClient();
  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState('ALL');
  const [channelFilter, setChannelFilter] = useState('ALL');

  const summaryQuery = useQuery({
    queryKey: ['admin', 'deliveries', 'summary'],
    queryFn: () => requestData<DeliverySummary>(api.get('/admin/notification-deliveries/summary')),
  });

  const listQuery = useQuery({
    queryKey: ['admin', 'deliveries', { page, status: statusFilter, channel: channelFilter }],
    queryFn: () =>
      requestData<PaginatedResult<DeliveryItem>>(
        api.get('/admin/notification-deliveries', {
          params: {
            page,
            limit: 15,
            status: statusFilter !== 'ALL' ? statusFilter : undefined,
            channel: channelFilter !== 'ALL' ? channelFilter : undefined,
          },
        }),
      ),
  });

  const retryAllMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(api.post('/admin/notification-deliveries/retry-failed')),
    onSuccess: (res) => {
      toast.success(res.message);
      qc.invalidateQueries({ queryKey: ['admin', 'deliveries'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const retryOneMutation = useMutation({
    mutationFn: (id: string) =>
      requestWithMessage(api.post(`/admin/notification-deliveries/${id}/retry`)),
    onSuccess: (res) => {
      toast.success(res.message);
      qc.invalidateQueries({ queryKey: ['admin', 'deliveries'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const summary = summaryQuery.data;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Pemantau Pengiriman Email & Push"
        description="Pantau antrean SMTP email dan push notification Firebase beserta pengiriman ulang."
        actions={
          <Button
            variant="outline"
            disabled={retryAllMutation.isPending}
            onClick={() => retryAllMutation.mutate()}
          >
            <RotateCcw className="h-4 w-4" />
            Kirim Ulang Semua yang Gagal
          </Button>
        }
      />

      {summary ? (
        <div className="grid gap-4 sm:grid-cols-2">
          {(['EMAIL', 'PUSH'] as const).map((ch) => (
            <Card key={ch}>
              <CardHeader className="pb-2">
                <CardTitle className="text-sm font-semibold">Kanal {ch}</CardTitle>
              </CardHeader>
              <CardContent className="grid grid-cols-4 gap-2 text-center text-xs">
                <div className="rounded-md bg-emerald-50 p-2">
                  <div className="text-emerald-700">Terkirim</div>
                  <div className="mt-0.5 text-base font-bold text-emerald-800 tabular-nums">
                    {formatNumber(summary[ch].SENT)}
                  </div>
                </div>
                <div className="rounded-md bg-amber-50 p-2">
                  <div className="text-amber-700">Pending</div>
                  <div className="mt-0.5 text-base font-bold text-amber-800 tabular-nums">
                    {formatNumber(summary[ch].PENDING)}
                  </div>
                </div>
                <div className="rounded-md bg-red-50 p-2">
                  <div className="text-red-700">Gagal</div>
                  <div className="mt-0.5 text-base font-bold text-red-800 tabular-nums">
                    {formatNumber(summary[ch].FAILED)}
                  </div>
                </div>
                <div className="rounded-md bg-muted p-2">
                  <div className="text-muted-foreground">Dilewati</div>
                  <div className="mt-0.5 text-base font-bold tabular-nums">
                    {formatNumber(summary[ch].SKIPPED)}
                  </div>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      ) : null}

      <Card>
        <CardContent className="flex flex-wrap items-center gap-3 p-4">
          <Select
            value={channelFilter}
            onValueChange={(v) => {
              setChannelFilter(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-40">
              <SelectValue placeholder="Kanal" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Kanal</SelectItem>
              <SelectItem value="EMAIL">EMAIL</SelectItem>
              <SelectItem value="PUSH">PUSH</SelectItem>
            </SelectContent>
          </Select>

          <Select
            value={statusFilter}
            onValueChange={(v) => {
              setStatusFilter(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-44">
              <SelectValue placeholder="Status" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Status</SelectItem>
              <SelectItem value="PENDING">PENDING</SelectItem>
              <SelectItem value="SENT">SENT</SelectItem>
              <SelectItem value="FAILED">FAILED</SelectItem>
              <SelectItem value="SKIPPED">SKIPPED</SelectItem>
            </SelectContent>
          </Select>

          <Button
            variant="ghost"
            size="sm"
            onClick={() => {
              summaryQuery.refetch();
              listQuery.refetch();
            }}
          >
            <RefreshCw className="h-3.5 w-3.5" />
            Refresh
          </Button>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {listQuery.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">
            Memuat daftar pengiriman...
          </div>
        ) : !listQuery.data?.items.length ? (
          <EmptyState title="Belum ada data pengiriman" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Kanal & Status</TableHead>
                  <TableHead>Penerima</TableHead>
                  <TableHead>Notifikasi</TableHead>
                  <TableHead>Percobaan & Error</TableHead>
                  <TableHead>Waktu</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {listQuery.data.items.map((d) => (
                  <TableRow key={d.id}>
                    <TableCell>
                      <div className="flex flex-wrap gap-1">
                        <StatusBadge status={d.channel} />
                        <StatusBadge status={d.status} />
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="text-xs font-medium">{d.recipient.name}</div>
                      <div className="text-[11px] text-muted-foreground">{d.recipient.email}</div>
                    </TableCell>
                    <TableCell>
                      <div className="text-xs font-medium">{d.notification.title}</div>
                      <div className="font-mono text-[11px] text-muted-foreground">
                        {d.notification.type}
                      </div>
                    </TableCell>
                    <TableCell className="max-w-xs text-xs">
                      <div>Percobaan: {d.attempts}x</div>
                      {d.lastError ? (
                        <div className="mt-0.5 truncate text-[11px] text-red-600" title={d.lastError}>
                          {d.lastError}
                        </div>
                      ) : null}
                    </TableCell>
                    <TableCell className="text-xs text-muted-foreground">
                      {formatDateTime(d.sentAt ?? d.createdAt)}
                    </TableCell>
                    <TableCell className="text-right">
                      {d.status === 'FAILED' || d.status === 'SKIPPED' ? (
                        <Button
                          size="sm"
                          variant="outline"
                          disabled={retryOneMutation.isPending}
                          onClick={() => retryOneMutation.mutate(d.id)}
                        >
                          <RotateCcw className="h-3.5 w-3.5" />
                          Kirim Ulang
                        </Button>
                      ) : (
                        <span className="text-xs text-muted-foreground">-</span>
                      )}
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
            <Pagination meta={listQuery.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>
    </div>
  );
}
