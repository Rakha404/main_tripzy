import React, { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Edit, Plus, Search, Shield, Trash2 } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import { formatDate } from '@/lib/format';
import { useAuth } from '@/context/AuthContext';
import type { PaginatedResult, RoleItem, UserItem, UserRole, UserRolesResponse } from '@/types/api';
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
import { Switch } from '@/components/ui/switch';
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

export function UsersPage() {
  const { user: currentUser, hasPermission } = useAuth();
  const qc = useQueryClient();

  const canCreate = hasPermission('user.create');
  const canUpdate = hasPermission('user.update');
  const canDelete = hasPermission('user.delete');
  const canReadRoles = hasPermission('role.read');
  const canAssignRole = hasPermission('role.assign');

  const [page, setPage] = useState(1);
  const [roleFilter, setRoleFilter] = useState<string>('ALL');
  const [searchInput, setSearchInput] = useState('');
  const [search, setSearch] = useState('');

  // Create modal
  const [createOpen, setCreateOpen] = useState(false);
  const [createForm, setCreateForm] = useState({
    name: '',
    email: '',
    phone: '',
    password: '',
    role: 'WISATAWAN' as UserRole,
  });

  // Edit modal
  const [editingUser, setEditingUser] = useState<UserItem | null>(null);
  const [editForm, setEditForm] = useState({
    name: '',
    email: '',
    phone: '',
    password: '',
    isActive: true,
  });

  // Delete confirm
  const [deletingUser, setDeletingUser] = useState<UserItem | null>(null);

  // User RBAC roles modal
  const [roleModalUser, setRoleModalUser] = useState<UserItem | null>(null);
  const [selectedRoleId, setSelectedRoleId] = useState<string>('');

  const usersQuery = useQuery({
    queryKey: ['users', { page, role: roleFilter, search }],
    queryFn: () =>
      requestData<PaginatedResult<UserItem>>(
        api.get('/users', {
          params: {
            page,
            limit: 10,
            role: roleFilter !== 'ALL' ? roleFilter : undefined,
            search: search || undefined,
          },
        }),
      ),
  });

  const allRolesQuery = useQuery({
    queryKey: ['rbac', 'roles'],
    queryFn: () => requestData<{ items: RoleItem[] }>(api.get('/roles')),
    enabled: !!roleModalUser && canReadRoles,
  });

  const userRolesQuery = useQuery({
    queryKey: ['users', roleModalUser?.id, 'roles'],
    queryFn: () =>
      requestData<UserRolesResponse>(api.get(`/users/${roleModalUser!.id}/roles`)),
    enabled: !!roleModalUser && canReadRoles,
  });

  const createMutation = useMutation({
    mutationFn: () => requestWithMessage(api.post('/users', createForm)),
    onSuccess: (res) => {
      toast.success(res.message);
      setCreateOpen(false);
      setCreateForm({ name: '', email: '', phone: '', password: '', role: 'WISATAWAN' });
      qc.invalidateQueries({ queryKey: ['users'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const updateMutation = useMutation({
    mutationFn: () => {
      const payload: Record<string, unknown> = {
        name: editForm.name.trim(),
        email: editForm.email.trim(),
        phone: editForm.phone.trim(),
        isActive: editForm.isActive,
      };
      if (editForm.password.trim()) {
        payload.password = editForm.password;
      }
      return requestWithMessage(api.patch(`/users/${editingUser!.id}`, payload));
    },
    onSuccess: (res) => {
      toast.success(res.message);
      setEditingUser(null);
      qc.invalidateQueries({ queryKey: ['users'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => requestWithMessage(api.delete(`/users/${id}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      setDeletingUser(null);
      qc.invalidateQueries({ queryKey: ['users'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const assignRoleMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.post(`/users/${roleModalUser!.id}/roles`, { roleId: selectedRoleId }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setSelectedRoleId('');
      qc.invalidateQueries({ queryKey: ['users', roleModalUser?.id, 'roles'] });
      qc.invalidateQueries({ queryKey: ['rbac', 'roles'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const revokeRoleMutation = useMutation({
    mutationFn: (roleId: string) =>
      requestWithMessage(api.delete(`/users/${roleModalUser!.id}/roles/${roleId}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      qc.invalidateQueries({ queryKey: ['users', roleModalUser?.id, 'roles'] });
      qc.invalidateQueries({ queryKey: ['rbac', 'roles'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const openEdit = (u: UserItem) => {
    setEditingUser(u);
    setEditForm({
      name: u.name,
      email: u.email,
      phone: u.phone,
      password: '',
      isActive: u.isActive,
    });
  };

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setPage(1);
    setSearch(searchInput.trim());
  };

  const compatibleRoles = (allRolesQuery.data?.items ?? []).filter(
    (r) =>
      r.isActive &&
      r.baseRole === roleModalUser?.role &&
      !(userRolesQuery.data?.roles ?? []).some((ur) => ur.id === r.id),
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Kelola Pengguna"
        description="Kelola akun Wisatawan, Biro, dan Admin beserta status aktif dan penugasan role RBAC."
        actions={
          canCreate ? (
            <Button onClick={() => setCreateOpen(true)}>
              <Plus className="h-4 w-4" />
              Tambah User
            </Button>
          ) : null
        }
      />

      <Card>
        <CardContent className="p-4">
          <form onSubmit={handleSearch} className="flex flex-col gap-3 sm:flex-row">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-2.5 h-4 w-4 text-muted-foreground" />
              <Input
                placeholder="Cari nama atau email..."
                className="pl-9"
                value={searchInput}
                onChange={(e) => setSearchInput(e.target.value)}
              />
            </div>
            <Select
              value={roleFilter}
              onValueChange={(v) => {
                setRoleFilter(v);
                setPage(1);
              }}
            >
              <SelectTrigger className="w-full sm:w-44">
                <SelectValue placeholder="Semua Role" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="ALL">Semua Role</SelectItem>
                <SelectItem value="WISATAWAN">WISATAWAN</SelectItem>
                <SelectItem value="BIRO">BIRO</SelectItem>
                <SelectItem value="ADMIN">ADMIN</SelectItem>
              </SelectContent>
            </Select>
            <Button type="submit" variant="secondary">
              Cari
            </Button>
          </form>
        </CardContent>
      </Card>

      <Card className="overflow-hidden">
        {usersQuery.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat daftar pengguna...</div>
        ) : !usersQuery.data?.items.length ? (
          <EmptyState title="Tidak ada pengguna" description="Coba ubah filter atau kata kunci." />
        ) : (
          <>
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Pengguna</TableHead>
                  <TableHead>No. HP</TableHead>
                  <TableHead>Role</TableHead>
                  <TableHead>Status</TableHead>
                  <TableHead>Terdaftar</TableHead>
                  <TableHead className="text-right">Aksi</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {usersQuery.data.items.map((u) => (
                  <TableRow key={u.id}>
                    <TableCell>
                      <div className="font-medium text-foreground">{u.name}</div>
                      <div className="text-xs text-muted-foreground">{u.email}</div>
                      {u.bureau ? (
                        <div className="mt-0.5 text-[11px] text-primary">
                          Biro: {u.bureau.companyName} ({u.bureau.verificationStatus})
                        </div>
                      ) : null}
                    </TableCell>
                    <TableCell className="text-xs font-mono">{u.phone}</TableCell>
                    <TableCell>
                      <StatusBadge status={u.role} />
                    </TableCell>
                    <TableCell>
                      <Badge variant={u.isActive ? 'success' : 'destructive'}>
                        {u.isActive ? 'Aktif' : 'Nonaktif'}
                      </Badge>
                    </TableCell>
                    <TableCell className="text-xs text-muted-foreground">
                      {formatDate(u.createdAt)}
                    </TableCell>
                    <TableCell className="text-right">
                      <div className="inline-flex items-center gap-1">
                        {canReadRoles ? (
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={() => {
                              setRoleModalUser(u);
                              setSelectedRoleId('');
                            }}
                            title="Kelola Role RBAC"
                          >
                            <Shield className="h-3.5 w-3.5" />
                            Role
                          </Button>
                        ) : null}
                        {canUpdate ? (
                          <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => openEdit(u)}
                            title="Edit User"
                          >
                            <Edit className="h-4 w-4" />
                          </Button>
                        ) : null}
                        {canDelete && u.id !== currentUser?.id ? (
                          <Button
                            variant="ghost"
                            size="icon"
                            className="text-red-600 hover:text-red-700"
                            onClick={() => setDeletingUser(u)}
                            title="Hapus User"
                          >
                            <Trash2 className="h-4 w-4" />
                          </Button>
                        ) : null}
                      </div>
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
            <Pagination meta={usersQuery.data.meta} onPageChange={setPage} />
          </>
        )}
      </Card>

      {/* Create User Modal */}
      <Dialog open={createOpen} onOpenChange={setCreateOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Tambah Pengguna Baru</DialogTitle>
            <DialogDescription>
              Password minimal 8 karakter dengan kombinasi huruf besar, kecil, dan angka.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              createMutation.mutate();
            }}
            className="space-y-3"
          >
            <div className="space-y-1.5">
              <Label>Nama</Label>
              <Input
                required
                value={createForm.name}
                onChange={(e) => setCreateForm((f) => ({ ...f, name: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>Email</Label>
              <Input
                type="email"
                required
                value={createForm.email}
                onChange={(e) => setCreateForm((f) => ({ ...f, email: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>No. HP (format Indonesia)</Label>
              <Input
                required
                placeholder="081234567890"
                value={createForm.phone}
                onChange={(e) => setCreateForm((f) => ({ ...f, phone: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>Role Akun</Label>
              <Select
                value={createForm.role}
                onValueChange={(v) => setCreateForm((f) => ({ ...f, role: v as UserRole }))}
              >
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="WISATAWAN">WISATAWAN</SelectItem>
                  <SelectItem value="BIRO">BIRO</SelectItem>
                  <SelectItem value="ADMIN">ADMIN</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-1.5">
              <Label>Password</Label>
              <Input
                type="password"
                required
                value={createForm.password}
                onChange={(e) => setCreateForm((f) => ({ ...f, password: e.target.value }))}
              />
            </div>
            <DialogFooter className="pt-2">
              <Button type="button" variant="outline" onClick={() => setCreateOpen(false)}>
                Batal
              </Button>
              <Button type="submit" disabled={createMutation.isPending}>
                {createMutation.isPending ? 'Menyimpan...' : 'Simpan User'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* Edit User Modal */}
      <Dialog open={!!editingUser} onOpenChange={(o) => !o && setEditingUser(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Edit Pengguna</DialogTitle>
            <DialogDescription>
              Role akun ({editingUser?.role}) tidak dapat diubah melalui form ini. Untuk
              pengaturan permission terperinci gunakan menu Role RBAC.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              updateMutation.mutate();
            }}
            className="space-y-3"
          >
            <div className="space-y-1.5">
              <Label>Nama</Label>
              <Input
                required
                value={editForm.name}
                onChange={(e) => setEditForm((f) => ({ ...f, name: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>Email</Label>
              <Input
                type="email"
                required
                value={editForm.email}
                onChange={(e) => setEditForm((f) => ({ ...f, email: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>No. HP</Label>
              <Input
                required
                value={editForm.phone}
                onChange={(e) => setEditForm((f) => ({ ...f, phone: e.target.value }))}
              />
            </div>
            <div className="space-y-1.5">
              <Label>Password Baru (opsional)</Label>
              <Input
                type="password"
                placeholder="Kosongkan jika tidak ingin mengganti"
                value={editForm.password}
                onChange={(e) => setEditForm((f) => ({ ...f, password: e.target.value }))}
              />
            </div>
            <div className="flex items-center justify-between rounded-lg border p-3">
              <div>
                <div className="text-sm font-medium">Status Akun Aktif</div>
                <div className="text-xs text-muted-foreground">
                  Nonaktifkan untuk memblokir login pengguna ini
                </div>
              </div>
              <Switch
                disabled={editingUser?.id === currentUser?.id}
                checked={editForm.isActive}
                onCheckedChange={(v) => setEditForm((f) => ({ ...f, isActive: v }))}
              />
            </div>
            <DialogFooter className="pt-2">
              <Button type="button" variant="outline" onClick={() => setEditingUser(null)}>
                Batal
              </Button>
              <Button type="submit" disabled={updateMutation.isPending}>
                {updateMutation.isPending ? 'Memperbarui...' : 'Simpan Perubahan'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* RBAC Role Assignment Modal */}
      <Dialog open={!!roleModalUser} onOpenChange={(o) => !o && setRoleModalUser(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Role RBAC: {roleModalUser?.name}</DialogTitle>
            <DialogDescription>
              Jenis akun dasar: <span className="font-semibold">{roleModalUser?.role}</span>
            </DialogDescription>
          </DialogHeader>

          {userRolesQuery.isLoading ? (
            <div className="py-4 text-sm text-muted-foreground">Memuat role pengguna...</div>
          ) : (
            <div className="space-y-4">
              <div className="space-y-2">
                <Label>Role Eksplisit yang Dimiliki</Label>
                {userRolesQuery.data?.usingDefaultRole ? (
                  <p className="rounded-md border border-dashed p-3 text-xs text-muted-foreground">
                    Belum ada role eksplisit. Akun memakai role bawaan{' '}
                    <span className="font-semibold">{userRolesQuery.data.baseRole}</span>.
                  </p>
                ) : (
                  <div className="space-y-2">
                    {userRolesQuery.data?.roles.map((r) => (
                      <div
                        key={r.id}
                        className="flex items-center justify-between rounded-lg border px-3 py-2"
                      >
                        <div className="flex items-center gap-2">
                          <Badge>{r.name}</Badge>
                          {!r.isActive ? <Badge variant="destructive">Nonaktif</Badge> : null}
                        </div>
                        {canAssignRole ? (
                          <Button
                            size="sm"
                            variant="ghost"
                            className="text-red-600 hover:text-red-700"
                            disabled={revokeRoleMutation.isPending}
                            onClick={() => revokeRoleMutation.mutate(r.id)}
                          >
                            Cabut
                          </Button>
                        ) : null}
                      </div>
                    ))}
                  </div>
                )}
              </div>

              {canAssignRole ? (
                <div className="space-y-2 border-t pt-3">
                  <Label>Berikan Role Baru (khusus {roleModalUser?.role})</Label>
                  <div className="flex gap-2">
                    <Select value={selectedRoleId} onValueChange={setSelectedRoleId}>
                      <SelectTrigger className="flex-1">
                        <SelectValue placeholder="Pilih role yang cocok..." />
                      </SelectTrigger>
                      <SelectContent>
                        {compatibleRoles.length === 0 ? (
                          <SelectItem value="__none" disabled>
                            Tidak ada role tersedia
                          </SelectItem>
                        ) : (
                          compatibleRoles.map((r) => (
                            <SelectItem key={r.id} value={r.id}>
                              {r.name}
                            </SelectItem>
                          ))
                        )}
                      </SelectContent>
                    </Select>
                    <Button
                      disabled={!selectedRoleId || assignRoleMutation.isPending}
                      onClick={() => assignRoleMutation.mutate()}
                    >
                      Berikan
                    </Button>
                  </div>
                </div>
              ) : null}
            </div>
          )}
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!deletingUser}
        onOpenChange={(o) => !o && setDeletingUser(null)}
        title="Hapus Pengguna"
        description={`Yakin ingin menghapus akun "${deletingUser?.name}" (${deletingUser?.email})?`}
        confirmLabel="Hapus Akun"
        isPending={deleteMutation.isPending}
        onConfirm={() => deletingUser && deleteMutation.mutate(deletingUser.id)}
      />
    </div>
  );
}
