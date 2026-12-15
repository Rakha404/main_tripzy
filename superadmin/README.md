# Tripzy Superadmin Web

Panel web Admin & Superadmin untuk backend **Tripzy** (`be_tripzy`).

## Stack
- React 18 + TypeScript + Vite
- Tailwind CSS + komponen UI bergaya shadcn/ui (Radix UI + Lucide Icons)
- TanStack Query + Axios (auto-unwrap format `{ success, message, statusCode, data }` & auto-refresh JWT)
- React Router v7 (proteksi rute berbasis permission RBAC dari `GET /me/permissions`)

## Modul yang Tersedia
- **Autentikasi**: Login Admin/Superadmin, Lupa Password OTP, Ganti Password, Edit Profil
- **Dashboard**: Ringkasan KPI pendapatan, antrean verifikasi biro, refund pending, rating, automasi refund, pengiriman notifikasi, dan trip request/offer
- **Operasional**: Verifikasi Biro + preview dokumen legalitas terproteksi, Moderasi Trip (hide/unhide), Booking & Refund (auto Midtrans + manual mark refunded), Log Perubahan Status Booking, Moderasi Rating & Ulasan
- **Master Data**: CRUD Kategori Trip, Destinasi (+ koordinat cuaca & Tripzy Lens), dan Tipe Kendaraan
- **Akses & Sistem**: Kelola User, Role & Permission RBAC, Audit Log RBAC, Pemantau Pengiriman Email & Push (retry satuan/massal), Log Login

## Menjalankan Lokal
1. Pastikan backend `be_tripzy` berjalan di `http://localhost:3000`.
2. Opsional, salin `.env.example` menjadi `.env` jika URL backend berbeda. Secara default Vite mem-proxy `/api/*` ke `http://localhost:3000`.
3. Jalankan:
   ```bash
   npm install
   npm run dev
   ```
4. Buka `http://localhost:5173`.
