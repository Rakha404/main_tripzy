import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { api, requestData } from '@/lib/api';
import { formatDateTime } from '@/lib/format';
import type { BookingLogItem, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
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

export function BookingLogsPage() {
  const [page, setPage] = useState(1);
  const [toStatus, setToStatus] = useState('ALL');
  const [dateFrom, setDateFrom] = useState('');
  const [dateTo, setDateTo] = useState('');

  const query = useQuery({
    queryKey: ['admin', 'booking-logs', { page, toStatus, dateFrom, dateTo }],
    queryFn: () =>
      requestData<PaginatedResult<BookingLogItem>>(
        api.get('/admin/booking-logs', {
          params: {
            page,
            limit: 15,
            toStatus: toStatus !== 'ALL' ? toStatus : undefined,
            dateFrom: dateFrom || undefined,
            dateTo: dateTo || undefined,
          },
        }),
      ),
  });

  return (
    <div className="space-y-6">
      <PageHeader
        title="Log Perubahan Status Booking"
        description="Jejak audit setiap transisi status pesanan (read-only)."
      />

      <Card>
        <CardContent className="flex flex-wrap items-center gap-3 p-4">
          <Select
            value={toStatus}
            onValueChange={(v) => {
              setToStatus(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-48">
              <SelectValue placeholder="Status Tujuan" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Status Tujuan</SelectItem>
              <SelectItem value="PENDING_PAYMENT">PENDING_PAYMENT</SelectItem>
              <SelectItem value="PAID">PAID</SelectItem>
              <SelectItem value="EXPIRED">EXPIRED</SelectItem>
              <SelectItem value="CANCELLED">CANCELLED</SelectItem>
            </SelectContent>
          </Select>

          <Input
            type="date"
            className="w-40"
            value={dateFrom}
            onChange={(e) => {
              setDateFrom(e.target.value);
              setPage(1);
            }}
          />
          <span className="text-xs text-muted-foreground">s/d</span>
          <Input
            type="date"
            className="w-40"
            value={dateTo}
            onChange={(e) => {
              setDateTo(e.target.value);
              setPage(1);
            }}
          />
          {(toStatus !== 'ALL' || dateFrom || dateTo) && (
            <Button
              variant="ghost"
              size="sm"
              onClick={() => {
                setToStatus('ALL');
                setDateFrom('');
                setDateTo('');
                setPage(1);
              }}
            >
              Reset
            </Button>
          )}
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat log booking...</div>
        ) : !query.data?.items.length ? (
          <EmptyState title="Belum ada log booking" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Waktu</TableHead>
                  <TableHead>Kode Booking</TableHead>
                  <TableHead>Dari</TableHead>
                  <TableHead>Menjadi</TableHead>
                  <TableHead>Catatan</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {query.data.items.map((log) => (
                  <TableRow key={log.id}>
                    <TableCell className="whitespace-nowrap text-xs text-muted-foreground">
                      {formatDateTime(log.createdAt)}
                    </TableCell>
                    <TableCell className="font-mono text-xs font-semibold">
                      {log.bookingCode ?? log.bookingId.slice(0, 8)}
                    </TableCell>
                    <TableCell>
                      {log.fromStatus ? (
                        <StatusBadge status={log.fromStatus} />
                      ) : (
                        <span className="text-xs text-muted-foreground">-</span>
                      )}
                    </TableCell>
                    <TableCell>
                      <StatusBadge status={log.toStatus} />
                    </TableCell>
                    <TableCell className="text-xs text-muted-foreground">
                      {log.note || '-'}
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
            <Pagination meta={query.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>
    </div>
  );
}
