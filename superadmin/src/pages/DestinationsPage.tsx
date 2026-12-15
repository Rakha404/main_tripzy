import React, { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Edit, Plus, Search, Trash2 } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import type { DestinationItem } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { EmptyState } from '@/components/shared/EmptyState';
import { ConfirmDialog } from '@/components/shared/ConfirmDialog';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Switch } from '@/components/ui/switch';
import {
  Dialog,
  DialogContent,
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

interface DestinationFormState {
  name: string;
  province: string;
  city: string;
  latitude: string;
  longitude: string;
  elevation: string;
  weatherStationCity: string;
  isLensSupported: boolean;
  lensClassName: string;
}

const INITIAL_FORM: DestinationFormState = {
  name: '',
  province: '',
  city: '',
  latitude: '',
  longitude: '',
  elevation: '',
  weatherStationCity: '',
  isLensSupported: false,
  lensClassName: '',
};

export function DestinationsPage() {
  const qc = useQueryClient();
  const [provinceInput, setProvinceInput] = useState('');
  const [province, setProvince] = useState('');

  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<DestinationItem | null>(null);
  const [form, setForm] = useState<DestinationFormState>(INITIAL_FORM);
  const [deleting, setDeleting] = useState<DestinationItem | null>(null);

  const query = useQuery({
    queryKey: ['master', 'destinations', province],
    queryFn: () =>
      requestData<DestinationItem[]>(
        api.get('/destinations', { params: province ? { province } : undefined }),
      ),
  });

  const saveMutation = useMutation({
    mutationFn: () => {
      const payload = {
        name: form.name.trim(),
        province: form.province.trim(),
        city: form.city.trim() || undefined,
        latitude: Number(form.latitude),
        longitude: Number(form.longitude),
        elevation: form.elevation.trim() ? Number(form.elevation) : undefined,
        weatherStationCity: form.weatherStationCity.trim() || undefined,
        isLensSupported: form.isLensSupported,
        lensClassName: form.lensClassName.trim() || undefined,
      };
      return editing
        ? requestWithMessage(api.patch(`/destinations/${editing.id}`, payload))
        : requestWithMessage(api.post('/destinations', payload));
    },
    onSuccess: (res) => {
      toast.success(res.message);
      setFormOpen(false);
      setEditing(null);
      qc.invalidateQueries({ queryKey: ['master', 'destinations'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => requestWithMessage(api.delete(`/destinations/${id}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      setDeleting(null);
      qc.invalidateQueries({ queryKey: ['master', 'destinations'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const openCreate = () => {
    setEditing(null);
    setForm(INITIAL_FORM);
    setFormOpen(true);
  };

  const openEdit = (d: DestinationItem) => {
    setEditing(d);
    setForm({
      name: d.name,
      province: d.province,
      city: d.city ?? '',
      latitude: String(d.latitude),
      longitude: String(d.longitude),
      elevation: d.elevation !== null && d.elevation !== undefined ? String(d.elevation) : '',
      weatherStationCity: d.weatherStationCity ?? '',
      isLensSupported: d.isLensSupported,
      lensClassName: d.lensClassName ?? '',
    });
    setFormOpen(true);
  };

  const handleFilter = (e: React.FormEvent) => {
    e.preventDefault();
    setProvince(provinceInput.trim());
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Master Data: Destinasi"
        description="Kelola titik destinasi Jawa-Bali, koordinat cuaca Open-Meteo, dan dukungan Tripzy Lens."
        actions={
          <Button onClick={openCreate}>
            <Plus className="h-4 w-4" />
            Tambah Destinasi
          </Button>
        }
      />

      <Card>
        <CardContent className="p-4">
          <form onSubmit={handleFilter} className="flex gap-2">
            <div className="relative flex-1 max-w-sm">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Filter berdasarkan provinsi (contoh: Bali)..."
                className="pl-9"
                value={provinceInput}
                onChange={(e) => setProvinceInput(e.target.value)}
              />
            </div>
            <Button type="submit" variant="secondary">
              Filter
            </Button>
            {province ? (
              <Button
                type="button"
                variant="ghost"
                onClick={() => {
                  setProvinceInput('');
                  setProvince('');
                }}
              >
                Reset
              </Button>
            ) : null}
          </form>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {query.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat destinasi...</div>
        ) : !query.data?.length ? (
          <EmptyState title="Belum ada destinasi" />
        ) : (
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Destinasi</TableHead>
                <TableHead>Provinsi / Kota</TableHead>
                <TableHead>Koordinat & Elevasi</TableHead>
                <TableHead>Tripzy Lens</TableHead>
                <TableHead className="text-right">Aksi</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {query.data.map((d) => (
                <TableRow key={d.id}>
                  <TableCell>
                    <div className="font-medium">{d.name}</div>
                    {d.weatherStationCity ? (
                      <div className="text-[11px] text-muted-foreground">
                        Stasiun cuaca: {d.weatherStationCity}
                      </div>
                    ) : null}
                  </TableCell>
                  <TableCell className="text-xs">
                    <div>{d.province}</div>
                    {d.city ? <div className="text-muted-foreground">{d.city}</div> : null}
                  </TableCell>
                  <TableCell className="font-mono text-xs">
                    <div>
                      {d.latitude}, {d.longitude}
                    </div>
                    {d.elevation !== null && d.elevation !== undefined ? (
                      <div className="text-muted-foreground">{d.elevation} mdpl</div>
                    ) : null}
                  </TableCell>
                  <TableCell>
                    {d.isLensSupported ? (
                      <Badge variant="success">
                        Didukung {d.lensClassName ? `(${d.lensClassName})` : ''}
                      </Badge>
                    ) : (
                      <Badge variant="secondary">Tidak</Badge>
                    )}
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex items-center gap-1">
                      <Button variant="ghost" size="icon" onClick={() => openEdit(d)}>
                        <Edit className="h-4 w-4" />
                      </Button>
                      <Button
                        variant="ghost"
                        size="icon"
                        className="text-red-600 hover:text-red-700"
                        onClick={() => setDeleting(d)}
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
        <DialogContent className="max-w-xl">
          <DialogHeader>
            <DialogTitle>{editing ? 'Edit Destinasi' : 'Tambah Destinasi'}</DialogTitle>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              saveMutation.mutate();
            }}
            className="space-y-3"
          >
            <div className="grid gap-3 sm:grid-cols-2">
              <div className="space-y-1.5">
                <Label>Nama Destinasi</Label>
                <Input
                  required
                  value={form.name}
                  onChange={(e) => setForm((f) => ({ ...f, name: e.target.value }))}
                  placeholder="Gunung Bromo"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Provinsi</Label>
                <Input
                  required
                  value={form.province}
                  onChange={(e) => setForm((f) => ({ ...f, province: e.target.value }))}
                  placeholder="Jawa Timur"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Kota / Kabupaten</Label>
                <Input
                  value={form.city}
                  onChange={(e) => setForm((f) => ({ ...f, city: e.target.value }))}
                  placeholder="Probolinggo"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Kota Stasiun Cuaca</Label>
                <Input
                  value={form.weatherStationCity}
                  onChange={(e) => setForm((f) => ({ ...f, weatherStationCity: e.target.value }))}
                  placeholder="Malang"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Latitude</Label>
                <Input
                  type="number"
                  step="any"
                  required
                  value={form.latitude}
                  onChange={(e) => setForm((f) => ({ ...f, latitude: e.target.value }))}
                  placeholder="-7.942493"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Longitude</Label>
                <Input
                  type="number"
                  step="any"
                  required
                  value={form.longitude}
                  onChange={(e) => setForm((f) => ({ ...f, longitude: e.target.value }))}
                  placeholder="112.953012"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Elevasi (mdpl)</Label>
                <Input
                  type="number"
                  value={form.elevation}
                  onChange={(e) => setForm((f) => ({ ...f, elevation: e.target.value }))}
                  placeholder="2329"
                />
              </div>
              <div className="space-y-1.5">
                <Label>Nama Class AI Lens</Label>
                <Input
                  value={form.lensClassName}
                  onChange={(e) => setForm((f) => ({ ...f, lensClassName: e.target.value }))}
                  placeholder="bromo"
                />
              </div>
            </div>

            <div className="flex items-center justify-between rounded-lg border p-3">
              <div>
                <div className="text-sm font-medium">Didukung Tripzy Lens (AI Visual)</div>
                <div className="text-xs text-muted-foreground">
                  Aktifkan jika model AI mengenali landmark destinasi ini
                </div>
              </div>
              <Switch
                checked={form.isLensSupported}
                onCheckedChange={(v) => setForm((f) => ({ ...f, isLensSupported: v }))}
              />
            </div>

            <DialogFooter className="pt-2">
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
        title="Hapus Destinasi"
        description={`Yakin ingin menghapus destinasi "${deleting?.name}"?`}
        confirmLabel="Hapus"
        isPending={deleteMutation.isPending}
        onConfirm={() => deleting && deleteMutation.mutate(deleting.id)}
      />
    </div>
  );
}
