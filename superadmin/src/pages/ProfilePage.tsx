import React, { useEffect, useState } from 'react';
import { useMutation } from '@tanstack/react-query';
import { toast } from 'sonner';
import { KeyRound, ShieldCheck, User as UserIcon } from 'lucide-react';
import { api, getApiErrorMessage, requestWithMessage } from '@/lib/api';
import { useAuth } from '@/context/AuthContext';
import { PageHeader } from '@/components/shared/PageHeader';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';

export function ProfilePage() {
  const { user, roles, permissions, reloadSession } = useAuth();

  const [name, setName] = useState(user?.name ?? '');
  const [phone, setPhone] = useState(user?.phone ?? '');
  const [city, setCity] = useState(user?.city ?? '');
  const [province, setProvince] = useState(user?.province ?? '');

  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmNewPassword, setConfirmNewPassword] = useState('');

  useEffect(() => {
    if (user) {
      setName(user.name ?? '');
      setPhone(user.phone ?? '');
      setCity(user.city ?? '');
      setProvince(user.province ?? '');
    }
  }, [user]);

  const updateProfileMutation = useMutation({
    mutationFn: async () => {
      return requestWithMessage(
        api.patch('/users/me', {
          name: name.trim(),
          phone: phone.trim(),
          city: city.trim() || undefined,
          province: province.trim() || undefined,
        }),
      );
    },
    onSuccess: async (res) => {
      toast.success(res.message);
      await reloadSession();
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const changePasswordMutation = useMutation({
    mutationFn: async () => {
      return requestWithMessage(
        api.patch('/auth/change-password', {
          currentPassword,
          newPassword,
          confirmNewPassword,
        }),
      );
    },
    onSuccess: (res) => {
      toast.success(res.message);
      setCurrentPassword('');
      setNewPassword('');
      setConfirmNewPassword('');
    },
    onError: (err) => toast.error(getApiErrorMessage(err)),
  });

  const handleProfileSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    updateProfileMutation.mutate();
  };

  const handlePasswordSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    changePasswordMutation.mutate();
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Profil & Keamanan Akun"
        description="Kelola data akun admin Anda, ganti password, dan tinjau hak akses efektif."
      />

      <div className="grid gap-6 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <UserIcon className="h-4 w-4 text-primary" />
              Informasi Profil
            </CardTitle>
            <CardDescription>Email: {user?.email}</CardDescription>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleProfileSubmit} className="space-y-4">
              <div className="space-y-1.5">
                <Label htmlFor="prof-name">Nama Lengkap</Label>
                <Input
                  id="prof-name"
                  required
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="prof-phone">Nomor HP</Label>
                <Input
                  id="prof-phone"
                  required
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                />
              </div>
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-1.5">
                  <Label htmlFor="prof-city">Kota</Label>
                  <Input
                    id="prof-city"
                    value={city}
                    onChange={(e) => setCity(e.target.value)}
                    placeholder="Opsional"
                  />
                </div>
                <div className="space-y-1.5">
                  <Label htmlFor="prof-prov">Provinsi</Label>
                  <Input
                    id="prof-prov"
                    value={province}
                    onChange={(e) => setProvince(e.target.value)}
                    placeholder="Opsional"
                  />
                </div>
              </div>
              <Button type="submit" disabled={updateProfileMutation.isPending}>
                {updateProfileMutation.isPending ? 'Menyimpan...' : 'Simpan Profil'}
              </Button>
            </form>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <KeyRound className="h-4 w-4 text-primary" />
              Ganti Password
            </CardTitle>
            <CardDescription>
              Setelah mengganti password, semua sesi perangkat lain akan dikeluarkan.
            </CardDescription>
          </CardHeader>
          <CardContent>
            <form onSubmit={handlePasswordSubmit} className="space-y-4">
              <div className="space-y-1.5">
                <Label htmlFor="curr-pass">Password Saat Ini</Label>
                <Input
                  id="curr-pass"
                  type="password"
                  required
                  value={currentPassword}
                  onChange={(e) => setCurrentPassword(e.target.value)}
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="new-pass">Password Baru</Label>
                <Input
                  id="new-pass"
                  type="password"
                  required
                  value={newPassword}
                  onChange={(e) => setNewPassword(e.target.value)}
                />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="conf-pass">Konfirmasi Password Baru</Label>
                <Input
                  id="conf-pass"
                  type="password"
                  required
                  value={confirmNewPassword}
                  onChange={(e) => setConfirmNewPassword(e.target.value)}
                />
              </div>
              <Button type="submit" disabled={changePasswordMutation.isPending}>
                {changePasswordMutation.isPending ? 'Memperbarui...' : 'Perbarui Password'}
              </Button>
            </form>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <ShieldCheck className="h-4 w-4 text-primary" />
            Role & Permission Efektif
          </CardTitle>
          <CardDescription>
            Diambil langsung dari <code className="font-mono text-xs">GET /me/permissions</code>
          </CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-xs font-medium text-muted-foreground">Role aktif:</span>
            {roles.map((r) => (
              <Badge key={r}>{r}</Badge>
            ))}
          </div>
          <div className="flex flex-wrap gap-1.5">
            {permissions.map((perm) => (
              <span
                key={perm}
                className="rounded-md border bg-muted/50 px-2 py-0.5 font-mono text-xs text-foreground"
              >
                {perm}
              </span>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
