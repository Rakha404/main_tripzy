import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Eye, EyeOff, Star } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import { formatDateTime } from '@/lib/format';
import type { AdminRatingItem, PaginatedResult } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { EmptyState } from '@/components/shared/EmptyState';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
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

export function RatingsPage() {
  const qc = useQueryClient();
  const [page, setPage] = useState(1);
  const [hiddenFilter, setHiddenFilter] = useState('ALL');
  const [maxScoreFilter, setMaxScoreFilter] = useState('ALL');

  const query = useQuery({
    queryKey: ['admin', 'ratings', { page, hidden: hiddenFilter, maxScore: maxScoreFilter }],
    queryFn: () =>
      requestData<PaginatedResult<AdminRatingItem>>(
        api.get('/admin/ratings', {
          params: {
            page,
            limit: 12,
            isHidden: hiddenFilter === 'ALL' ? undefined : hiddenFilter,
            maxScore: maxScoreFilter === 'ALL' ? undefined : Number(maxScoreFilter),
          },
        }),
      ),
  });

  const toggleMutation = useMutation({
    mutationFn: ({ id, hide }: { id: string; hide: boolean }) =>
      requestWithMessage(api.patch(`/admin/ratings/${id}/${hide ? 'hide' : 'unhide'}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      qc.invalidateQueries({ queryKey: ['admin', 'ratings'] });
      qc.invalidateQueries({ queryKey: ['dashboard'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  return (
    <div className="space-y-6">
      <PageHeader
        title="Moderasi Rating & Ulasan"
        description="Tinjau ulasan wisatawan dan sembunyikan ulasan yang melanggar etika atau spam."
      />

      <Card>
        <CardContent className="flex flex-wrap items-center gap-3 p-4">
          <Select
            value={hiddenFilter}
            onValueChange={(v) => {
              setHiddenFilter(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-48">
              <SelectValue placeholder="Status Visibilitas" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Visibilitas</SelectItem>
              <SelectItem value="false">Tampil</SelectItem>
              <SelectItem value="true">Disembunyikan</SelectItem>
            </SelectContent>
          </Select>

          <Select
            value={maxScoreFilter}
            onValueChange={(v) => {
              setMaxScoreFilter(v);
              setPage(1);
            }}
          >
            <SelectTrigger className="w-48">
              <SelectValue placeholder="Filter Skor" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="ALL">Semua Skor (1-5)</SelectItem>
              <SelectItem value="2">Skor Rendah (≤ 2)</SelectItem>
              <SelectItem value="3">Skor ≤ 3</SelectItem>
            </SelectContent>
          </Select>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat ulasan...</div>
        ) : !query.data?.items.length ? (
          <EmptyState title="Tidak ada ulasan ditemukan" />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Skor</TableHead>
                  <TableHead>Pengulas & Trip</TableHead>
                  <TableHead>Komentar</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Tanggal</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {query.data.items.map((r) => (
                  <TableRow key={r.id}>
                    <TableCell>
                      <div className="inline-flex items-center gap-1 font-semibold tabular-nums">
                        <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-500" />
                        {r.score}
                      </div>
                    </TableCell>
                    <TableCell>
                      <div className="text-xs font-medium">{r.reviewer.name}</div>
                      <div className="text-[11px] text-muted-foreground">{r.trip.title}</div>
                    </TableCell>
                    <TableCell className="max-w-md text-xs">
                      {r.comment || <span className="text-muted-foreground italic">Tanpa komentar</span>}
                    </TableCell>
                    <TableCell>
                      <Badge variant={r.isHidden ? 'destructive' : 'success'}>
                        {r.isHidden ? 'Disembunyikan' : 'Tampil'}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-xs text-muted-foreground">
                      {formatDateTime(r.createdAt)}
                    </TableCell>
                    <TableCell className="text-right">
                      <Button
                        size="sm"
                        variant={r.isHidden ? 'outline' : 'ghost'}
                        className={!r.isHidden ? 'text-red-600 hover:text-red-700' : undefined}
                        disabled={toggleMutation.isPending}
                        onClick={() => toggleMutation.mutate({ id: r.id, hide: !r.isHidden })}
                      >
                        {r.isHidden ? (
                          <>
                            <Eye className="h-3.5 w-3.5" /> Tampilkan
                          </>
                        ) : (
                          <>
                            <EyeOff className="h-3.5 w-3.5" /> Sembunyikan
                          </>
                        )}
                      </Button>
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
