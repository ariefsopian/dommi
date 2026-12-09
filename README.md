# Dommi

Aplikasi catatan keuangan keluarga (Dompet Family) untuk suami dan istri.
Satu kode Flutter untuk web, Android, dan iOS, dengan Supabase sebagai backend.

## Fitur saat ini (Langkah 2)

- Daftar dan masuk dengan email + kata sandi, atau Google
- Buat keluarga atau gabung dengan kode undangan 6 huruf
- Tambah, ubah, dan hapus pemasukan/pengeluaran (kategori, tanggal, catatan, siapa yang mencatat)
- Beranda: sisa bulan ini, total masuk/keluar, grafik 7 hari, 5 transaksi terakhir
- Daftar transaksi per bulan dengan filter jenis, kategori, anggota, dan pencarian catatan
- Data langsung tersinkron antar HP suami dan istri (Supabase Realtime)

Laporan mingguan/bulanan dan statistik dibangun di Langkah 3.

## Menyiapkan Supabase (sekali saja)

1. Buat proyek gratis di https://supabase.com
2. Buka **SQL Editor**, tempel isi `supabase/schema.sql`, lalu **Run**.
3. Buka **Project Settings > API Keys**, salin **Project URL** dan **Publishable key**.
4. (Opsional, untuk login Google) **Authentication > Sign In / Providers > Google**: aktifkan dan isi Client ID dari Google Cloud.
   Tambahkan `id.dommi.dommi://login-callback` dan alamat web Anda di **Authentication > URL Configuration > Redirect URLs**.
5. (Opsional saat uji coba) **Authentication > Sign In / Providers > Email**: matikan *Confirm email* agar bisa langsung masuk setelah daftar.

## Menjalankan

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
```

Ganti `-d chrome` dengan id HP Android/iOS dari `flutter devices`.

## Struktur kode

```
lib/
  main.dart                 inisialisasi Supabase dan locale Indonesia
  config.dart               kunci Supabase dari --dart-define
  app/                      tema biru muda, router, sesi login + keluarga
  data/                     model dan akses database (repository)
  shared/                   format rupiah/tanggal, widget bersama
  features/
    auth/                   masuk / daftar
    family/                 buat atau gabung keluarga
    home/                   beranda
    transactions/           daftar dan form transaksi
    reports/                laporan (Langkah 3)
    account/                akun, kode undangan, anggota
supabase/schema.sql         tabel, aturan akses (RLS), fungsi, kategori default
```

## Uji

```bash
flutter analyze
flutter test
```
