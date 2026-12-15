import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Edit, Plus, Trash2 } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import type { VehicleTypeItem } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { EmptyState } from '@/components/shared/EmptyState';
import { ConfirmDialog } from '@/components/shared/ConfirmDialog';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import {
  Dialog,
  DialogContent,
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

export function VehicleTypesPage() {
  const qc = useQueryClient();
  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<VehicleTypeItem | null>(null);
  const [name, setName] = useState('');
  const [seatLayout, setSeatLayout] = useState<string>('2-2');
  const [seatCount, setSeatCount] = useState('14');
  const [deleting, setDeleting] = useState<VehicleTypeItem | null>(null);

  const query = useQuery({
    queryKey: ['master', 'vehicle-types'],
    queryFn: () => requestData<VehicleTypeItem[]>(api.get('/vehicle-types')),
  });

  const saveMutation = useMutation({
    mutationFn: () => {
      const payload = {
        name: name.trim(),
        seatLayout: seatLayout === 'NONE' ? undefined : seatLayout,
        seatCount: Number(seatCount),
      };
      return editing
        ? requestWithMessage(api.patch(`/vehicle-types/${editing.id}`, payload))
        : requestWithMessage(api.post('/vehicle-types', payload));
    },
    onSuccess: (res) => {
      toast.success(res.message);
      setFormOpen(false);
      setEditing(null);
      qc.invalidateQueries({ queryKey: ['master', 'vehicle-types'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => requestWithMessage(api.delete(`/vehicle-types/${id}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      setDeleting(null);
      qc.invalidateQueries({ queryKey: ['master', 'vehicle-types'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const openCreate = () => {
    setEditing(null);
    setName('');
    setSeatLayout('2-2');
    setSeatCount('14');
    setFormOpen(true);
  };

  const openEdit = (v: VehicleTypeItem) => {
    setEditing(v);
    setName(v.name);
    setSeatLayout(v.seatLayout ?? 'NONE');
    setSeatCount(String(v.seatCount));
    setFormOpen(true);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Master Data: Tipe Kendaraan"
        description="Kelola armada kendaraan beserta susunan dan jumlah kursi."
        actions={
          <Button onClick={openCreate}>
            <Plus className="h-4 w-4" />
            Tambah Kendaraan
          </Button>
        }
      />

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat tipe kendaraan...</div>
        ) : !query.data?.length ? (
          <EmptyState title="Belum ada tipe kendaraan" />
        ) : (
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Nama Kendaraan</TableHead>
                <TableHead>Susunan Kursi</TableHead>
                <TableHead>Kapasitas Kursi</TableHead>
                <TableHead className="text-right">Aksi</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {query.data.map((v) => (
                <TableRow key={v.id}>
                  <TableCell className="font-medium">{v.name}</TableCell>
                  <TableCell>
                    {v.seatLayout ? (
                      <Badge variant="outline" className="font-mono">
                        {v.seatLayout}
                      </Badge>
                    ) : (
                      '-'
                    )}
                  </TableCell>
                  <TableCell className="font-mono text-xs tabular-nums">
                    {v.seatCount} kursi
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex items-center gap-1">
                      <Button variant="ghost" size="icon" onClick={() => openEdit(v)}>
                        <Edit className="h-4 w-4" />
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="text-red-600 hover:text-red-700"
                        onClick={() => setDeleting(v)}
                      >
                        <Trash2 className="h-4 w-4" />
                      </Button>
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      <Dialog open={formOpen} onOpenChange={setFormOpen}>
        <DialogContent className="max-w-md">
          <DialogHeader>
            <DialogTitle>{editing ? 'Edit Tipe Kendaraan' : 'Tambah Tipe Kendaraan'}</DialogTitle>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              saveMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label>Nama Kendaraan</Label>
              <Input
                required
                maxLength={80}
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Toyota HiAce Commuter"
              />
            </div>
            <div className="grid gap-3 sm:grid-cols-2">
              <div className="space-y-1.5">
                <Label>Susunan Kursi</Label>
                <Select value={seatLayout} onValueChange={setSeatLayout}>
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="1-2">1-2</SelectItem>
                    <SelectItem value="2-2">2-2</SelectItem>
                    <SelectItem value="2-3">2-3</SelectItem>
                    <SelectItem value="NONE">Tidak Ditentukan</SelectItem>
                  </SelectContent>
                </Select>
              </div>
              <div className="space-y-1.5">
                <Label>Jumlah Kursi (1-100)</Label>
                <Input
                  type="number"
                  min={1}
                  max={100}
                  required
                  value={seatCount}
                  onChange={(e) => setSeatCount(e.target.value)}
                />
              </div>
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setFormOpen(false)}>
                Batal
              </Button>
              <Button type="submit" disabled={saveMutation.isPending}>
                {saveMutation.isPending ? 'Menyimpan...' : 'Simpan'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!deleting}
        onOpenChange={(o) => !o && setDeleting(null)}
        title="Hapus Tipe Kendaraan"
        description={`Yakin ingin menghapus kendaraan "${deleting?.name}"?`}
        confirmLabel="Hapus"
        isPending={deleteMutation.isPending}
        onConfirm={() => deleting && deleteMutation.mutate(deleting.id)}
      />
    </div>
  );
}
