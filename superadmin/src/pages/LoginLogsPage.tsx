import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Search } from 'lucide-react';
import { api, requestData } from '@/lib/api';
import { formatDateTime } from '@/lib/format';
import type { LoginLogItem, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { Badge } from '@/components/ui/badge';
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

export function LoginLogsPage() {
  const [page, setPage] = useState(1);
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');
  const [successFilter, setSuccessFilter] = useState('ALL');
  const [dateFrom, setDateFrom] = useState('');
  const [dateTo, setDateTo] = useState('');

  const query = useQuery({
    queryKey: ['admin', 'login-logs', { page, search, success: successFilter, dateFrom, dateTo }],
    queryFn: () =>
      requestData<PaginatedResult<LoginLogItem>>(
        api.get('/admin/login-logs', {
          params: {
            page,
            limit: 15,
            search: search || undefined,
            success: successFilter === 'ALL' ? undefined : successFilter,
            dateFrom: dateFrom || undefined,
            dateTo: dateTo || undefined,
          },
        }),
      ),
  });

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(1);
    setSearch(searchInput.trim());
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Log Aktivitas Login"
        description="Pantau percobaan login berhasil, gagal, maupun akun terkunci (waktu WIB)."
      />

      <Card>
        <CardContent className="p-4">
          <form onSubmit={handleSearch} className="flex flex-wrap items-center gap-3">
            <div className="relative flex-1 min-w-[200px]">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Cari email..."
                className="pl-9"
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
              />
            </div>

            <Select
              value={successFilter}
              onValueChange={(v) => {
                setSuccessFilter(v);
                setPage(1);
              }}
            >
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Status Login" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Hasil</SelectItem>
                <SelectItem value="true">Berhasil</SelectItem>
                <SelectItem value="false">Gagal</SelectItem>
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

            <Button type="submit" variant="secondary">
              Cari
            </Button>
          </form>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat log login...</div>
        ) : !query.data?.items.length ? (
          <EmptyState title="Belum ada log login" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Waktu</TableHead>
                  <TableHead>Email & Role</TableHead>
                  <TableHead>Hasil</TableHead>
                  <TableHead>Alasan</TableHead>
                  <TableHead>IP & Perangkat</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {query.data.items.map((log) => (
                  <TableRow key={log.id}>
                    <TableCell className="whitespace-nowrap text-xs text-muted-foreground">
                      {formatDateTime(log.createdAt)}
                    </TableCell>
                    <TableCell>
                      <div className="text-xs font-medium">{log.email}</div>
                      {log.role ? (
                        <div className="mt-0.5">
                          <StatusBadge status={log.role} />
                        </div>
                      ) : null}
                    </TableCell>
                    <TableCell>
                      <Badge variant={log.success ? 'success' : 'destructive'}>
                        {log.success ? 'Berhasil' : 'Gagal'}
                      </Badge>
                    </TableCell>
                    <TableCell className="font-mono text-xs text-muted-foreground">
                      {log.reason || '-'}
                    </TableCell>
                    <TableCell className="max-w-xs text-xs">
                      <div className="font-mono">{log.ipAddress || '-'}</div>
                      {log.userAgent ? (
                        <div
                          className="truncate text-[11px] text-muted-foreground"
                          title={log.userAgent}
                        >
                          {log.userAgent}
                        </div>
                      ) : null}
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
