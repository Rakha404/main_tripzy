import React, { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { CheckCircle2, Eye, FileText, Search, XCircle } from 'lucide-react';
import {
  api,
  fetchProtectedBlob,
  getApiErrorMessage,
  requestData,
  requestWithMessage,
} from '@/lib/api';
import { formatDateTime } from '@/lib/format';
import type { BureauItem, PaginatedResult, VerificationStatus } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { Pagination } from '@/components/shared/Pagination';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { EmptyState } from '@/components/shared/EmptyState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Tabs, TabsList, TabsTrigger } from '@/components/ui/tabs';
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
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';

export function BureausPage() {
  const qc = useQueryClient();
  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState<string>('PENDING');
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');

  const [detailId, setDetailId] = useState<string | null>(null);
  const [verifyAction, setVerifyAction] = useState<'VERIFIED' | 'REJECTED' | null>(null);
  const [verifyNote, setVerifyNote] = useState('');
  const [docPreview, setDocPreview] = useState<{
    title: string;
    url: string;
    contentType: string;
  } | null>(null);
  const [loadingDocId, setLoadingDocId] = useState<string | null>(null);

  const listQuery = useQuery({
    queryKey: ['admin', 'bureaus', { page, status: statusFilter, search }],
    queryFn: () =>
      requestData<PaginatedResult<BureauItem>>(
        api.get('/admin/bureaus', {
          params: {
            page,
            limit: 10,
            status: statusFilter !== 'ALL' ? (statusFilter as VerificationStatus) : undefined,
            search: search || undefined,
          },
        }),
      ),
  });

  const detailQuery = useQuery({
    queryKey: ['admin', 'bureaus', detailId],
    queryFn: () => requestData<BureauItem>(api.get(`/admin/bureaus/${detailId}`)),
    enabled: !!detailId,
  });

  const verifyMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.patch(`/admin/bureaus/${detailId}/verification`, {
          status: verifyAction,
          note: verifyNote.trim() || undefined,
        }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setVerifyAction(null);
      setVerifyNote('');
      qc.invalidateQueries({ queryKey: ['admin', 'bureaus'] });
      qc.invalidateQueries({ queryKey: ['dashboard'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const openDocument = async (docId: string, docType: string, downloadUrl?: string) => {
    setLoadingDocId(docId);
    try {
      const targetUrl =
        downloadUrl && downloadUrl.endsWith('/file')
          ? downloadUrl
          : `/bureaus/documents/${docId}/file`;
      const blob = await fetchProtectedBlob(targetUrl);
      setDocPreview({ title: `Dokumen ${docType}`, ...blob });
    } catch (err) {
      toast.error(getApiErrorMessage(err, 'Gagal membuka dokumen'));
    } finally {
      setLoadingDocId(null);
    }
  };

  const closeDocPreview = () => {
    if (docPreview?.url) URL.revokeObjectURL(docPreview.url);
    setDocPreview(null);
  };

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(1);
    setSearch(searchInput.trim());
  };

  const detail = detailQuery.data;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Verifikasi Biro Perjalanan"
        description="Periksa legalitas dokumen (NIB, NPWP, KTP PJ, SIUP) dan setujui atau tolak pendaftaran biro."
      />

      <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
        <Tabs
          value={statusFilter}
          onValueChange={(v) => {
            setStatusFilter(v);
            setPage(1);
          }}
        >
          <TabsList>
            <TabsTrigger value="PENDING">Antrean Pending</TabsTrigger>
            <TabsTrigger value="VERIFIED">Terverifikasi</TabsTrigger>
            <TabsTrigger value="REJECTED">Ditolak</TabsTrigger>
            <TabsTrigger value="UNVERIFIED">Belum Ajukan</TabsTrigger>
            <TabsTrigger value="ALL">Semua</TabsTrigger>
          </TabsList>
        </Tabs>

        <form onSubmit={handleSearch} className="flex gap-2">
          <div className="relative w-full sm:w-64">
            <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
            <Input
              placeholder="Cari nama biro / email..."
              className="pl-9"
              value={searchInput}
              onChange={(e) => setSearchInput(e.target.value)}
            />
          </div>
          <Button type="submit" variant="secondary">
            Cari
          </Button>
        </form>
      </div>

      <Card className="overflow-hidden">
        {listQuery.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat daftar biro...</div>
        ) : !listQuery.data?.items.length ? (
          <EmptyState
            title="Tidak ada biro pada status ini"
            description="Antrean verifikasi akan tampil di sini saat biro mengunggah dokumen."
          />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Perusahaan Biro</TableHead>
                  <TableHead>Kontak</TableHead>
                  <TableHead>Kota</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Diperbarui</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {listQuery.data.items.map((b) => (
                  <TableRow key={b.id}>
                    <TableCell>
                      <div className="font-medium text-foreground">{b.companyName}</div>
                      <div className="text-xs text-muted-foreground">{b.user?.email ?? '-'}</div>
                    </TableCell>
                    <TableCell className="text-xs font-mono">{b.companyPhone}</TableCell>
                    <TableCell className="text-xs">{b.city || '-'}</TableCell>
                    <TableCell>
                      <StatusBadge status={b.verificationStatus} />
                    </TableCell>
                    <TableCell className="text-xs text-muted-foreground">
                      {formatDateTime(b.updatedAt)}
                    </TableCell>
                    <TableCell className="text-right">
                      <Button variant="outline" size="sm" onClick={() => setDetailId(b.id)}>
                        <Eye className="h-3.5 w-3.5" />
                        Detail & Dokumen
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

      {/* Bureau Detail & Documents Modal */}
      <Dialog open={!!detailId} onOpenChange={(o) => !o && setDetailId(null)}>
        <DialogContent className="max-w-2xl">
          <DialogHeader>
            <DialogTitle>{detail?.companyName ?? 'Detail Biro'}</DialogTitle>
            <DialogDescription>
              Periksa kelengkapan profil dan dokumen legalitas sebelum memutuskan verifikasi.
            </DialogDescription>
          </DialogHeader>

          {detailQuery.isLoading || !detail ? (
            <div className="py-6 text-center text-sm text-muted-foreground">Memuat detail biro...</div>
          ) : (
            <div className="space-y-5">
              <div className="grid gap-3 rounded-lg border bg-muted/30 p-4 text-sm sm:grid-cols-2">
                <div>
                  <div className="text-xs text-muted-foreground">Status Verifikasi</div>
                  <div className="mt-1">
                    <StatusBadge status={detail.verificationStatus} />
                  </div>
                </div>
                <div>
                  <div className="text-xs text-muted-foreground">Akun Pemilik</div>
                  <div className="font-medium">{detail.user?.name}</div>
                  <div className="text-xs text-muted-foreground">{detail.user?.email}</div>
                </div>
                <div>
                  <div className="text-xs text-muted-foreground">Telepon Perusahaan</div>
                  <div className="font-mono text-xs">{detail.companyPhone}</div>
                </div>
                <div>
                  <div className="text-xs text-muted-foreground">Kota / Alamat</div>
                  <div className="text-xs">
                    {detail.city || '-'} {detail.address ? `• ${detail.address}` : ''}
                  </div>
                </div>
                {detail.verificationNote ? (
                  <div className="sm:col-span-2">
                    <div className="text-xs text-muted-foreground">Catatan Verifikasi</div>
                    <div className="text-xs font-medium text-foreground">
                      {detail.verificationNote}
                    </div>
                  </div>
                ) : null}
              </div>

              <div className="space-y-2">
                <Label>Dokumen Terunggah ({detail.documents?.length ?? 0})</Label>
                {!detail.documents?.length ? (
                  <p className="rounded-lg border border-dashed p-4 text-center text-xs text-muted-foreground">
                    Biro belum mengunggah dokumen verifikasi.
                  </p>
                ) : (
                  <div className="space-y-2">
                    {detail.documents.map((doc) => (
                      <div
                        key={doc.id}
                        className="flex items-center justify-between rounded-lg border px-3 py-2.5"
                      >
                        <div className="flex items-center gap-2.5">
                          <FileText className="h-4 w-4 text-primary" />
                          <div>
                            <div className="text-sm font-medium">{doc.docType}</div>
                            <div className="text-[11px] text-muted-foreground">
                              Diunggah {formatDateTime(doc.createdAt)}
                            </div>
                          </div>
                        </div>
                        <Button
                          size="sm"
                          variant="secondary"
                          disabled={loadingDocId === doc.id}
                          onClick={() => openDocument(doc.id, doc.docType, doc.downloadUrl)}
                        >
                          {loadingDocId === doc.id ? 'Membuka...' : 'Lihat File'}
                        </Button>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              {detail.verificationStatus === 'PENDING' ? (
                <DialogFooter className="gap-2 border-t pt-4">
                  <Button
                    variant="destructive"
                    onClick={() => {
                      setVerifyAction('REJECTED');
                      setVerifyNote('');
                    }}
                  >
                    <XCircle className="h-4 w-4" />
                    Tolak Biro
                  </Button>
                  <Button
                    onClick={() => {
                      setVerifyAction('VERIFIED');
                      setVerifyNote('');
                    }}
                  >
                    <CheckCircle2 className="h-4 w-4" />
                    Setujui (Verifikasi)
                  </Button>
                </DialogFooter>
              ) : null}
            </div>
          )}
        </DialogContent>
      </Dialog>

      {/* Approve / Reject Decision Dialog */}
      <Dialog open={!!verifyAction} onOpenChange={(o) => !o && setVerifyAction(null)}>
        <DialogContent className="max-w-md">
          <DialogHeader>
            <DialogTitle>
              {verifyAction === 'VERIFIED' ? 'Setujui Verifikasi Biro' : 'Tolak Verifikasi Biro'}
            </DialogTitle>
            <DialogDescription>
              {verifyAction === 'VERIFIED'
                ? 'Biro akan mendapat notifikasi dan dapat mulai membuat trip.'
                : 'Alasan penolakan wajib diisi agar biro tahu dokumen apa yang harus diperbaiki.'}
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              verifyMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label>
                {verifyAction === 'REJECTED' ? 'Alasan Penolakan (Wajib)' : 'Catatan (Opsional)'}
              </Label>
              <Textarea
                required={verifyAction === 'REJECTED'}
                rows={3}
                value={verifyNote}
                onChange={(e) => setVerifyNote(e.target.value)}
                placeholder={
                  verifyAction === 'REJECTED'
                    ? 'Contoh: Foto NPWP buram, mohon unggah ulang yang jelas'
                    : 'Catatan tambahan untuk biro...'
                }
              />
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setVerifyAction(null)}>
                Batal
              </Button>
              <Button
                type="submit"
                variant={verifyAction === 'REJECTED' ? 'destructive' : 'default'}
                disabled={verifyMutation.isPending}
              >
                {verifyMutation.isPending ? 'Memproses...' : 'Kirim Keputusan'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* Protected File Preview Modal */}
      <Dialog open={!!docPreview} onOpenChange={(o) => !o && closeDocPreview()}>
        <DialogContent className="max-w-4xl">
          <DialogHeader>
            <DialogTitle>{docPreview?.title}</DialogTitle>
          </DialogHeader>
          {docPreview ? (
            docPreview.contentType.includes('pdf') ? (
              <iframe
                src={docPreview.url}
                title={docPreview.title}
                className="h-[70vh] w-full rounded-md border"
              />
            ) : (
              <img
                src={docPreview.url}
                alt={docPreview.title}
                className="max-h-[70vh] w-full rounded-md object-contain"
              />
            )
          ) : null}
        </DialogContent>
      </Dialog>
    </div>
  );
}
