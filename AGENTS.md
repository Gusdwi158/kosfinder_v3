# AGENTS.md — Aturan Kerja Agen AI

Dokumen ini menjadi pedoman wajib bagi agen AI saat bekerja pada proyek **KosFinder**.

## 1. Konteks Proyek & Dokumen Acuan
- **Proyek:** KosFinder — aplikasi mobile Flutter (Bahasa Indonesia) untuk pencarian informasi kos oleh pencari kos (tanpa login) serta pengelolaan data kos oleh pemilik kos (dengan autentikasi).
- **Dokumen Acuan:**
  - `docs/PRD.md` — Product Requirements Document (masalah, tujuan, scope V1, NFR, user stories, acceptance criteria).
  - `docs/ARCHITECTURE.md` — Rancangan arsitektur, struktur folder, model data, dan integrasi backend.
  - `docs/TASKS.md` — Daftar task, ID task, dan urutan pengerjaan.
- Selalu rujuk dokumen acuan di atas sebelum memulai implementasi. Jika ada bagian yang belum jelas atau bertentangan, konfirmasi ke pengguna sebelum bertindak.

## 2. Cara Kerja
1. **Satu task per permintaan:** Kerjakan hanya satu task sesuai ID/permintaan yang diberikan.
2. **Jangan mengubah file di luar task:** Batasi perubahan hanya pada file yang relevan dengan task aktif. Jangan melakukan refactor atau perubahan kosmetik di luar cakupan task.
3. **Rencanakan dulu untuk perubahan besar:** Untuk perubahan yang menyentuh banyak file, arsitektur, atau alur utama, susun dan sampaikan rencana singkat terlebih dahulu sebelum menulis kode.
4. **Pilih solusi paling sederhana:** Utamakan implementasi yang sederhana, jelas, dan langsung memenuhi kebutuhan tanpa over-engineering.
5. **Jangan menambah package tanpa persetujuan pengguna:** Dilarang menambahkan dependency baru di `pubspec.yaml` sebelum mendapat persetujuan eksplisit dari pengguna.

## 3. Teknologi
- **Framework:** Flutter
- **State Management:** Provider
- **Backend & Auth:** Supabase

## 4. Keamanan
- **Tidak ada key atau password di kode:** Jangan pernah menulis API key, URL rahasia, token, atau password secara hardcode di kode sumber maupun file aset (gunakan `--dart-define` saat build/run).
- **`service_role` key dilarang di aplikasi:** Aplikasi klien hanya boleh menggunakan `anon` / `publishable` key; `service_role` key tidak pernah dipakai di aplikasi.
- **Row Level Security (RLS):** Seluruh hak akses baca/tulis/ubah/hapus data ditegakkan melalui kebijakan Row Level Security di Supabase, bukan hanya validasi di sisi UI.

## 5. Aturan Git
- **Satu task satu commit:** Setiap penyelesaian satu task dibuat dalam satu commit tersendiri.
- **Format pesan commit:** Pesan commit wajib menyebut ID task (misalnya: `feat(T01): ...` atau `[T01] ...`).

## 6. Definition of Done (DoD)
Sebuah task dianggap selesai hanya jika seluruh kriteria berikut terpenuhi:
1. `flutter analyze` bersih (tanpa error maupun warning).
2. `flutter test` lulus seluruhnya.
3. Aplikasi berhasil dijalankan dan diverifikasi di device (atau emulator).
4. Laporan akhir secara jujur menyebutkan apa saja yang sudah diuji dan **apa yang belum diuji**.

## 7. Ketentuan Halaman About
- Halaman **About** aplikasi wajib menampilkan NIM dan Nama pengembang berikut:
  `2415051076 - I Kadek Agus Dwi Adnyana`
