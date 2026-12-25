# Galeri Foto — Kelompok 1 (Kelas 3B)

Proyek kelompok mata kuliah **Pemrograman Berorientasi Objek (DTI3019)** kelas **D4 TI / 3B** (Pertemuan 13–15) yang membangun aplikasi galeri foto menggunakan **Flutter**, **Supabase**, dan **SQLite**.

## Anggota Kelompok

| No | NIM | Nama | Peran | Branch P13 |
| :---: | :--- | :--- | :--- | :--- |
| 1 | 25090052 | Yusuf Zainul Muttaqin | Mahasiswa A — Repo & Integrasi | `main` |
| 2 | 25090061 | M. Fairul Amri | Mahasiswa B — Data & Halaman Galeri | `setup/supabase` |
| 3 | 25090060 | Fayaz Albaihaqi | Mahasiswa C — Form & Dokumentasi | `docs/readme` |

## Struktur Proyek

- `lib/models/photo.dart` — model data bersama `Photo` (`id`, `title`, `description`, `imageUrl`, `imagePath`, `createdAt`)
- `lib/services/photo_service.dart` — kontrak layanan foto (`streamPhotos`, `getPhotos`, `createPhoto`, `updatePhoto`, `deletePhoto`) versi Supabase
- `lib/pages/` — halaman aplikasi (galeri, detail, dan form tambah/edit foto yang dikembangkan mulai Minggu 2)
- `lib/app_info.dart` — konstanta judul aplikasi bersama (`appTitle`)
- `supabase/setup.sql` — skrip SQL untuk membuat tabel `photos`, kebijakan RLS, aktivasi Realtime, dan Storage bucket `photos`
- `env.example.json` — templat konfigurasi environment tanpa kunci asli

## Setup Supabase

1. Buat proyek baru di [Supabase Dashboard](https://supabase.com/).
2. Buka menu **SQL Editor** pada proyek Supabase tersebut.
3. Salin seluruh isi skrip pada berkas `supabase/setup.sql` lalu jalankan untuk menyiapkan:
   - Tabel `photos` (`id`, `title`, `description`, `image_url`, `image_path`, `created_at`)
   - Kebijakan **Row Level Security (RLS)** agar aplikasi dapat mengakses data
   - Aktivasi **Realtime** pada publikasi `supabase_realtime` untuk tabel `photos`
   - Storage **Bucket** publik bernama `photos` beserta policy baca/unggah/ubah/hapus
4. Ambil **Project URL** dan **`anon` public key** dari menu **Project Settings → API** (jangan pernah menggunakan atau membagikan `service_role` key).

## Cara Menjalankan Proyek (`env.json`)

1. Pastikan Flutter SDK sudah terpasang, lalu unduh seluruh dependensi:
   ```bash
   flutter pub get
   ```
2. Salin templat `env.example.json` menjadi `env.json` di root proyek:
   - **Windows (PowerShell):**
     ```powershell
     Copy-Item env.example.json env.json
     ```
   - **macOS / Linux / Git Bash:**
     ```bash
     cp env.example.json env.json
     ```
3. Buka berkas `env.json` dan isi `SUPABASE_URL` serta `SUPABASE_ANON_KEY` menggunakan kredensial proyek Supabase kelompok yang dibagikan secara internal di luar GitHub.
4. Jalankan aplikasi Flutter dengan membaca konfigurasi dari `env.json`:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```

> **Catatan Keamanan:** Berkas `env.json` sudah tercantum pada `.gitignore` sehingga tidak ikut ter-commit ke repositori GitHub publik. Jangan pernah memasukkan `service_role` key ke dalam kode maupun berkas konfigurasi klien.
