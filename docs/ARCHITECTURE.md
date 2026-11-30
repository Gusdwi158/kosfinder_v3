# Arsitektur Aplikasi: KosFinder (V1)

Dokumen ini merangkum rancangan paling sederhana yang memenuhi [PRD.md](PRD.md) dan aturan pada [AGENTS.md](../AGENTS.md).

## 1. Komponen Aplikasi (Pola `Screen - Provider - Repository - Supabase`)

| Layer | Komponen | Tugas Utama | Story Terkait |
| :--- | :--- | :--- | :--- |
| **Model** | `Kos` | Representasi data tabel `kos` (`fromJson`, `toJson`, helper status penuh). | US01, US02, US03, US05, US06 |
| **Repository** | `KosRepository` | Membungkus query `SupabaseClient` ke tabel `kos` (list publik, filter AND, list milik owner, insert, update, delete). | US01, US02, US03, US05, US06 |
| **Repository** | `AuthRepository` | Membungkus `SupabaseClient.auth` (`signUp`, `signInWithPassword`, `signOut`, `currentUser`). | US04, US05, US06 |
| **Provider** | `KosProvider` | Menyimpan state daftar kos, filter aktif, status loading/error Bahasa Indonesia, serta aksi CRUD pemilik. | US01, US02, US05, US06 |
| **Provider** | `AuthProvider` | Menyimpan state sesi pemilik (`user`, `isLoggedIn`, loading/error) dan memicu aksi autentikasi. | US04, US05, US06 |
| **Screen** | UI Screens | Menampilkan data dari Provider, validasi input form, navigasi, salin clipboard, dan buka WhatsApp. | US01–US06, About |

## 2. Daftar Layar & Alur Navigasi

1. **`HomeScreen`** *(US01, US02)*: Beranda pencari tanpa login. Menampilkan daftar kos urut `updated_at` terbaru, badge **"Penuh"** jika `available_rooms == 0`, pencarian teks, filter (tipe, harga maksimum, fasilitas AND), serta akses ke `AboutScreen` dan area pemilik.
2. **`KosDetailScreen`** *(US03)*: Detail lengkap kos, tombol **Salin Nomor** (clipboard + notifikasi), dan **Hubungi via WhatsApp** (`https://wa.me/62...`).
3. **`OwnerLoginScreen`** *(US04)*: Form email & password untuk masuk atau daftar akun pemilik tanpa verifikasi email.
4. **`OwnerDashboardScreen`** *(US04, US05, US06)*: Halaman **Kelola Kos Saya** berisi daftar kos milik `auth.uid()`, tombol tambah, ubah, hapus (dengan dialog konfirmasi), dan keluar.
5. **`KosFormScreen`** *(US05, US06)*: Form tambah/ubah kos dengan validasi field wajib serta `0 <= available_rooms <= total_rooms`.
6. **`AboutScreen`** *(AGENTS.md)*: Informasi singkat aplikasi dan identitas pengembang (`2415051076 - I Kadek Agus Dwi Adnyana`).

**Alur Navigasi:**
```text
HomeScreen
 ├──> KosDetailScreen (klik item kos)
 ├──> AboutScreen (ikon info / menu Tentang)
 └──> OwnerLoginScreen (jika belum login) ──> OwnerDashboardScreen ──> KosFormScreen
      (jika sudah login, langsung ke OwnerDashboardScreen)
```

## 3. Rencana Database (Supabase PostgreSQL)

Tidak ada tabel `profiles` terpisah (sesuai batasan scope V1). Seluruh data kos disimpan pada satu tabel `public.kos`.

| Kolom | Tipe Data | Keterangan & Constraint |
| :--- | :--- | :--- |
| `id` | `uuid` | Primary Key, default `gen_random_uuid()` |
| `owner_id` | `uuid` | Foreign Key ke `auth.users(id)` (`ON DELETE CASCADE`), `NOT NULL`, default `auth.uid()` |
| `name` | `text` | Nama kos, `NOT NULL` |
| `type` | `text` | Tipe kos, `NOT NULL`, `CHECK (type IN ('Putra', 'Putri', 'Campur'))` |
| `area` | `text` | Area / kampus terdekat, `NOT NULL` |
| `address` | `text` | Alamat lengkap, `NOT NULL` |
| `price_per_month` | `integer` | Harga sewa/bulan (angka dalam Rupiah), `NOT NULL`, `CHECK (price_per_month >= 0)` |
| `total_rooms` | `integer` | Total kamar, `NOT NULL`, `CHECK (total_rooms >= 0)` |
| `available_rooms` | `integer` | Kamar tersedia, `NOT NULL`, `CHECK (available_rooms >= 0 AND available_rooms <= total_rooms)` |
| `facilities` | `text[]` | Daftar fasilitas tetap, `NOT NULL`, default `'{}'` |
| `description` | `text` | Deskripsi tambahan (opsional), default `''` |
| `owner_name` | `text` | Nama pemilik/pengelola untuk ditampilkan publik, `NOT NULL` |
| `owner_whatsapp` | `text` | Nomor WhatsApp pemilik, `NOT NULL` |
| `created_at` | `timestamptz` | Waktu dibuat, `NOT NULL`, default `now()` |
| `updated_at` | `timestamptz` | Diperbarui otomatis via trigger setiap `UPDATE`, `NOT NULL`, default `now()` |

**Aturan Akses (Row Level Security / RLS pada `public.kos`):**
- **Melihat (`SELECT`):** Semua pengguna (`anon` dan `authenticated`) boleh membaca seluruh baris `kos` (*US01, US02, US03*).
- **Menambah (`INSERT`):** Hanya pengguna `authenticated` dengan syarat `auth.uid() = owner_id` (*US05*).
- **Mengubah (`UPDATE`):** Hanya pengguna `authenticated` pemilik baris (`auth.uid() = owner_id`) (*US06*).
- **Menghapus (`DELETE`):** Hanya pengguna `authenticated` pemilik baris (`auth.uid() = owner_id`) (*US06*).

## 4. Cara Konfigurasi

URL dan `anon` key Supabase **tidak boleh** ditulis di kode sumber atau file aset. Keduanya dibaca saat runtime melalui `String.fromEnvironment`:

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
```

Contoh saat menjalankan aplikasi secara lokal:
```bash
flutter run --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

## 5. Cara Rilis (Build APK & GitHub Release)

1. Pastikan `flutter analyze` bersih dan `flutter test` lulus.
2. Build APK rilis dengan menyertakan `--dart-define`:
   ```bash
   flutter build apk --release --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_ANON_KEY=<anon-key>
   ```
3. Ambil hasil build di `build/app/outputs/flutter-apk/app-release.apk` (atau `split-per-abi` jika diperlukan).
4. Buat tag versi (mis. `v1.0.0`) lalu unggah `app-release.apk` beserta catatan rilis pada halaman **GitHub Releases** repositori.

## 6. Package yang Dibutuhkan

| Package | Alasan Penggunaan | Story Terkait |
| :--- | :--- | :--- |
| `supabase_flutter` | Klien resmi Supabase untuk autentikasi email/password dan query/CRUD tabel `kos`. | US01, US02, US04, US05, US06 |
| `provider` | State management sederhana (`ChangeNotifier`) sesuai standar arsitektur proyek. | US01, US02, US04, US05, US06 |
| `url_launcher` | Membuka tautan eksternal WhatsApp (`https://wa.me/62...`) dari halaman detail kos. | US03 |

*Catatan: Format harga `Rp .../bulan` dapat dibuat dengan fungsi helper Dart sederhana tanpa menambah package eksternal.*
