import { useMemo, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { toast } from 'sonner';
import { Edit, KeyRound, Plus, ShieldCheck, Trash2 } from 'lucide-react';
import { api, getApiErrorMessage, requestData, requestWithMessage } from '@/lib/api';
import { useAuth } from '@/context/AuthContext';
import type { PermissionItem, RoleDetail, RoleItem, UserRole } from '@/types/api';
import { PageHeader } from '@/components/shared/PageHeader';
import { StatusBadge } from '@/components/shared/StatusBadge';
import { ConfirmDialog } from '@/components/shared/ConfirmDialog';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Checkbox } from '@/components/ui/checkbox';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Switch } from '@/components/ui/switch';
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

export function RbacRolesPage() {
  const { hasPermission } = useAuth();
  const qc = useQueryClient();
  const canManage = hasPermission('role.manage');
  const canReadPerms = hasPermission('permission.read');

  const [createOpen, setCreateOpen] = useState(false);
  const [createForm, setCreateForm] = useState({
    name: '',
    description: '',
    baseRole: 'ADMIN' as UserRole,
    permissionCodes: [] as string[],
  });

  const [editingRole, setEditingRole] = useState<RoleItem | null>(null);
  const [editForm, setEditForm] = useState({ description: '', isActive: true });

  const [permRoleId, setPermRoleId] = useState<string | null>(null);
  const [checkedPerms, setCheckedPerms] = useState<string[]>([]);
  const [deletingRole, setDeletingRole] = useState<RoleItem | null>(null);

  const rolesQuery = useQuery({
    queryKey: ['rbac', 'roles'],
    queryFn: () => requestData<{ items: RoleItem[] }>(api.get('/roles')),
  });

  const permissionsQuery = useQuery({
    queryKey: ['rbac', 'permissions'],
    queryFn: () => requestData<{ items: PermissionItem[] }>(api.get('/permissions')),
    enabled: canReadPerms,
  });

  const roleDetailQuery = useQuery({
    queryKey: ['rbac', 'roles', permRoleId],
    queryFn: () => requestData<RoleDetail>(api.get(`/roles/${permRoleId}`)),
    enabled: !!permRoleId,
  });

  const groupedPermissions = useMemo(() => {
    const map = new Map<string, PermissionItem[]>();
    for (const p of permissionsQuery.data?.items ?? []) {
      const list = map.get(p.subject) ?? [];
      list.push(p);
      map.set(p.subject, list);
    }
    return [...map.entries()];
  }, [permissionsQuery.data]);

  const openPermissionsModal = async (role: RoleItem) => {
    setPermRoleId(role.id);
    try {
      const detail = await requestData<RoleDetail>(api.get(`/roles/${role.id}`));
      setCheckedPerms(detail.permissions.map((p) => p.code));
    } catch (err) {
      toast.error(getApiErrorMessage(err));
    }
  };

  const createMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.post('/roles', {
          name: createForm.name.trim().toUpperCase(),
          description: createForm.description.trim() || undefined,
          baseRole: createForm.baseRole,
          permissionCodes: createForm.permissionCodes,
        }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setCreateOpen(false);
      setCreateForm({ name: '', description: '', baseRole: 'ADMIN', permissionCodes: [] });
      qc.invalidateQueries({ queryKey: ['rbac'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const updateMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.patch(`/roles/${editingRole!.id}`, {
          description: editForm.description.trim(),
          isActive: editForm.isActive,
        }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setEditingRole(null);
      qc.invalidateQueries({ queryKey: ['rbac'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const setPermissionsMutation = useMutation({
    mutationFn: () =>
      requestWithMessage(
        api.patch(`/roles/${permRoleId}/permissions`, {
          permissionCodes: checkedPerms,
        }),
      ),
    onSuccess: (res) => {
      toast.success(res.message);
      setPermRoleId(null);
      qc.invalidateQueries({ queryKey: ['rbac'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const deleteMutation = useMutation({
    mutationFn: (id: string) => requestWithMessage(api.delete(`/roles/${id}`)),
    onSuccess: (res) => {
      toast.success(res.message);
      setDeletingRole(null);
      qc.invalidateQueries({ queryKey: ['rbac'] });
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const togglePerm = (list: string[], code: string): string[] =>
    list.includes(code) ? list.filter((c) => c !== code) : [...list, code];

  return (
    <div className="space-y-6">
      <PageHeader
        title="Role & Permission (RBAC)"
        description="Kelola role kustom dan matriks izin CASL. Perubahan tercatat otomatis di Audit Log RBAC."
        actions={
          canManage ? (
            <Button onClick={() => setCreateOpen(true)}>
              <Plus className="h-4 w-4" />
              Buat Role Baru
            </Button>
          ) : null
        }
      />

      <Card className="overflow-hidden">
        <CardHeader className="border-b pb-4">
          <CardTitle className="flex items-center gap-2">
            <ShieldCheck className="h-4 w-4 text-primary" />
            Daftar Role Sistem & Kustom
          </CardTitle>
          <CardDescription>
            Role sistem bawaan tidak dapat dihapus atau dinonaktifkan. Izin SUPERADMIN selalu penuh.
          </CardDescription>
        </CardHeader>
        {rolesQuery.isLoading ? (
          <div className="p-8 text-center text-sm text-muted-foreground">Memuat daftar role...</div>
        ) : (
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Nama Role</TableHead>
                <TableHead>Base Role</TableHead>
                <TableHead>Deskripsi</TableHead>
                <TableHead>Izin</TableHead>
                <TableHead>Pengguna</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Aksi</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {(rolesQuery.data?.items ?? []).map((role) => (
                <TableRow key={role.id}>
                  <TableCell>
                    <div className="flex items-center gap-2">
                      <span className="font-mono text-xs font-bold text-foreground">
                        {role.name}
                      </span>
                      {role.isSystem ? <Badge variant="secondary">Sistem</Badge> : null}
                    </div>
                  </TableCell>
                  <TableCell>
                    <StatusBadge status={role.baseRole} />
                  </TableCell>
                  <TableCell className="max-w-xs text-xs text-muted-foreground">
                    {role.description || '-'}
                  </TableCell>
                  <TableCell className="font-mono text-xs tabular-nums">
                    {role.permissionCount ?? 0}
                  </TableCell>
                  <TableCell className="font-mono text-xs tabular-nums">
                    {role.userCount ?? 0}
                  </TableCell>
                  <TableCell>
                    <Badge variant={role.isActive ? 'success' : 'destructive'}>
                      {role.isActive ? 'Aktif' : 'Nonaktif'}
                    </Badge>
                  </TableCell>
                  <TableCell className="text-right">
                    <div className="inline-flex items-center gap-1">
                      <Button
                        variant="ghost"
                        size="sm"
                        onClick={() => openPermissionsModal(role)}
                      >
                        <KeyRound className="h-3.5 w-3.5" />
                        Izin
                      </Button>
                      {canManage ? (
                        <>
                          <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => {
                              setEditingRole(role);
                              setEditForm({
                                description: role.description ?? '',
                                isActive: role.isActive,
                              });
                            }}
                            title="Ubah Role"
                          >
                            <Edit className="h-4 w-4" />
                          </Button>
                          {!role.isSystem ? (
                            <Button
                              variant="ghost"
                              size="icon"
                              className="text-red-600 hover:text-red-700"
                              onClick={() => setDeletingRole(role)}
                              title="Hapus Role"
                            >
                              <Trash2 className="h-4 w-4" />
                            </Button>
                          ) : null}
                        </>
                      ) : null}
                    </div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        )}
      </Card>

      {/* Create Role Modal */}
      <Dialog open={createOpen} onOpenChange={setCreateOpen}>
        <DialogContent className="max-w-2xl">
          <DialogHeader>
            <DialogTitle>Buat Role Baru</DialogTitle>
            <DialogDescription>
              Nama role harus huruf besar, angka, atau garis bawah (3–40 karakter), contoh:{' '}
              <code className="font-mono text-xs">ADMIN_KEUANGAN</code>.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              createMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="grid gap-4 sm:grid-cols-2">
              <div className="space-y-1.5">
                <Label>Nama Role</Label>
                <Input
                  required
                  placeholder="ADMIN_KEUANGAN"
                  value={createForm.name}
                  onChange={(e) =>
                    setCreateForm((f) => ({ ...f, name: e.target.value.toUpperCase() }))
                  }
                />
              </div>
              <div className="space-y-1.5">
                <Label>Base Role</Label>
                <Select
                  value={createForm.baseRole}
                  onValueChange={(v) => setCreateForm((f) => ({ ...f, baseRole: v as UserRole }))}
                >
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="ADMIN">ADMIN</SelectItem>
                    <SelectItem value="BIRO">BIRO</SelectItem>
                    <SelectItem value="WISATAWAN">WISATAWAN</SelectItem>
                  </SelectContent>
                </Select>
              </div>
            </div>

            <div className="space-y-1.5">
              <Label>Deskripsi</Label>
              <Textarea
                rows={2}
                value={createForm.description}
                onChange={(e) => setCreateForm((f) => ({ ...f, description: e.target.value }))}
                placeholder="Keterangan fungsi role ini..."
              />
            </div>

            <div className="space-y-2">
              <Label>Pilih Permission ({createForm.permissionCodes.length} dipilih)</Label>
              <div className="max-h-60 space-y-3 overflow-y-auto rounded-lg border p-3">
                {groupedPermissions.map(([subject, perms]) => (
                  <div key={subject} className="space-y-1.5">
                    <div className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                      {subject}
                    </div>
                    <div className="grid gap-2 sm:grid-cols-2">
                      {perms.map((p) => (
                        <label
                          key={p.code}
                          className="flex items-start gap-2 rounded-md border p-2 text-xs hover:bg-muted/40 cursor-pointer"
                        >
                          <Checkbox
                            checked={createForm.permissionCodes.includes(p.code)}
                            onCheckedChange={() =>
                              setCreateForm((f) => ({
                                ...f,
                                permissionCodes: togglePerm(f.permissionCodes, p.code),
                              }))
                            }
                          />
                          <div>
                            <div className="font-mono font-semibold">{p.code}</div>
                            <div className="text-muted-foreground">{p.description}</div>
                          </div>
                        </label>
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setCreateOpen(false)}>
                Batal
              </Button>
              <Button type="submit" disabled={createMutation.isPending}>
                {createMutation.isPending ? 'Menyimpan...' : 'Buat Role'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* Edit Role Modal */}
      <Dialog open={!!editingRole} onOpenChange={(o) => !o && setEditingRole(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Edit Role: {editingRole?.name}</DialogTitle>
            <DialogDescription>
              Hanya deskripsi dan status aktif yang dapat diubah.
            </DialogDescription>
          </DialogHeader>
          <form
            onSubmit={(e) => {
              e.preventDefault();
              updateMutation.mutate();
            }}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label>Deskripsi</Label>
              <Textarea
                rows={3}
                value={editForm.description}
                onChange={(e) => setEditForm((f) => ({ ...f, description: e.target.value }))}
              />
            </div>
            <div className="flex items-center justify-between rounded-lg border p-3">
              <div>
                <div className="text-sm font-medium">Role Aktif</div>
                <div className="text-xs text-muted-foreground">
                  {editingRole?.isSystem
                    ? 'Role sistem bawaan tidak bisa dinonaktifkan'
                    : 'Nonaktifkan agar role tidak bisa dipakai'}
                </div>
              </div>
              <Switch
                disabled={!!editingRole?.isSystem}
                checked={editForm.isActive}
                onCheckedChange={(v) => setEditForm((f) => ({ ...f, isActive: v }))}
              />
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setEditingRole(null)}>
                Batal
              </Button>
              <Button type="submit" disabled={updateMutation.isPending}>
                {updateMutation.isPending ? 'Menyimpan...' : 'Simpan'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* Set Role Permissions Modal */}
      <Dialog open={!!permRoleId} onOpenChange={(o) => !o && setPermRoleId(null)}>
        <DialogContent className="max-w-2xl">
          <DialogHeader>
            <DialogTitle>
              Matriks Permission: {roleDetailQuery.data?.name ?? '...'}
            </DialogTitle>
            <DialogDescription>
              {roleDetailQuery.data?.name === 'SUPERADMIN'
                ? 'Izin SUPERADMIN terkunci penuh dan tidak bisa diubah.'
                : 'Centang daftar permission yang dimiliki role ini.'}
            </DialogDescription>
          </DialogHeader>

          {roleDetailQuery.isLoading ? (
            <div className="py-6 text-center text-sm text-muted-foreground">
              Memuat detail permission...
            </div>
          ) : (
            <div className="max-h-[55vh] space-y-4 overflow-y-auto pr-1">
              {groupedPermissions.map(([subject, perms]) => (
                <div key={subject} className="space-y-2">
                  <div className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                    {subject}
                  </div>
                  <div className="grid gap-2 sm:grid-cols-2">
                    {perms.map((p) => {
                      const disabled =
                        !canManage || roleDetailQuery.data?.name === 'SUPERADMIN';
                      return (
                        <label
                          key={p.code}
                          className="flex items-start gap-2 rounded-md border p-2.5 text-xs hover:bg-muted/40 cursor-pointer"
                        >
                          <Checkbox
                            disabled={disabled}
                            checked={checkedPerms.includes(p.code)}
                            onCheckedChange={() =>
                              setCheckedPerms((prev) => togglePerm(prev, p.code))
                            }
                          />
                          <div>
                            <div className="font-mono font-semibold text-foreground">{p.code}</div>
                            <div className="text-muted-foreground">{p.description}</div>
                          </div>
                        </label>
                      );
                    })}
                  </div>
                </div>
              ))}
            </div>
          )}

          <DialogFooter>
            <Button variant="outline" onClick={() => setPermRoleId(null)}>
              Tutup
            </Button>
            {canManage && roleDetailQuery.data?.name !== 'SUPERADMIN' ? (
              <Button
                disabled={setPermissionsMutation.isPending}
                onClick={() => setPermissionsMutation.mutate()}
              >
                {setPermissionsMutation.isPending ? 'Menyimpan...' : 'Simpan Permission'}
              </Button>
            ) : null}
          </DialogFooter>
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!deletingRole}
        onOpenChange={(o) => !o && setDeletingRole(null)}
        title="Hapus Role"
        description={`Yakin ingin menghapus role "${deletingRole?.name}"? Role harus tidak sedang dipakai oleh pengguna mana pun.`}
        confirmLabel="Hapus Role"
        isPending={deleteMutation.isPending}
        onConfirm={() => deletingRole && deleteMutation.mutate(deletingRole.id)}
      />
    </div>
  );
}
