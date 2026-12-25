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
