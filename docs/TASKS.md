# Daftar Task Pengembangan: KosFinder (V1)

Dokumen ini disusun berdasarkan [PRD.md](PRD.md), [ARCHITECTURE.md](ARCHITECTURE.md), dan [AGENTS.md](../AGENTS.md).
Task diurutkan dalam **vertical slice** dari `T01` sampai `T13`. **Setiap slice wajib menghasilkan aplikasi yang dapat dikompilasi dan dijalankan** (`flutter analyze` bersih, `flutter test` lulus, dan dapat dijalankan dengan `--dart-define`).

**Legenda Status:** `TODO` | `IN_PROGRESS` | `DONE`

---

## Slice 1: Daftar dan Detail Kos
*Hasil akhir slice: Pencari kos dapat membuka aplikasi tanpa login, melihat daftar kos terbaru dari Supabase (beserta badge **"Penuh"** dan `AboutScreen`), membuka detail kos, menyalin nomor, dan membuka WhatsApp.*

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T01** | Tambah package (`supabase_flutter`, `provider`, `url_launcher`), konfigurasi `--dart-define` & inisialisasi Supabase di `main.dart`, serta buat `AboutScreen` (identitas pengembang) dan kerangka `HomeScreen` agar aplikasi langsung bisa dijalankan. | Persiapan arsitektur, NFR Privasi, Ketentuan `AboutScreen` (`AGENTS.md`) | `pubspec.yaml`, `lib/main.dart`, `lib/core/config/supabase_config.dart`, `lib/screens/home_screen.dart`, `lib/screens/about_screen.dart`, `test/widget_test.dart` | `flutter analyze`, `flutter test`, dan `flutter run --dart-define=...` menampilkan `HomeScreen` awal serta navigasi ke `AboutScreen` berisi `2415051076 - I Kadek Agus Dwi Adnyana`. | TODO |
| **T02** | Buat model `Kos` (`fromJson`, `toJson`, properti `isFull`) dan helper format harga `Rp .../bulan` serta normalisasi nomor WhatsApp (`08...` -> `628...`). | US01 (US01-AC1), US03 (US03-AC1) | `lib/models/kos.dart`, `lib/core/utils/formatters.dart`, `test/models/kos_test.dart` | `flutter analyze` dan `flutter test test/models/kos_test.dart` memverifikasi parsing JSON, `isFull` saat `available_rooms == 0`, format `Rp 1.500.000/bulan`, dan konversi nomor `wa.me/62...`. | TODO |
| **T03** | Buat `KosRepository` (query daftar kos publik urut `updated_at` desc) dan `KosProvider` (state loading, daftar kos, pesan error koneksi Bahasa Indonesia). | US01 (US01-AC1, US01-AC2, US01-AC3), NFR Keandalan | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `lib/main.dart`, `test/providers/kos_provider_test.dart` | `flutter analyze` dan unit test `KosProvider` dengan mock repository (sukses, data kosong, dan error koneksi menghasilkan pesan Bahasa Indonesia). | DONE |
| **T04** | Bangun UI daftar kos pada `HomeScreen`: kartu kos (ikon tipe `Putra`/`Putri`/`Campur`, harga `Rp .../bulan`, badge **"Penuh"** jika `available_rooms == 0`), empty state, error state + tombol **"Coba Lagi"**, pull-to-refresh, dan akses ke `AboutScreen`. | US01 (US01-AC1, US01-AC2, US01-AC3), NFR Performa & Keandalan | `lib/screens/home_screen.dart`, `lib/widgets/kos_card.dart`, `test/screens/home_screen_test.dart` | `flutter analyze`, widget test `HomeScreen` (list, badge "Penuh", empty state, error + "Coba Lagi"), dan jalankan di device/emulator terhadap data `public.kos`. | DONE |
| **T05** | Bangun `KosDetailScreen` (info lengkap kos & fasilitas), tombol **Salin Nomor** (clipboard + SnackBar), tombol **Hubungi via WhatsApp** (`https://wa.me/62...` via `url_launcher`), dan hubungkan klik item dari `HomeScreen`. | US03 (US03-AC1, US03-AC2) | `lib/screens/kos_detail_screen.dart`, `lib/screens/home_screen.dart`, `test/screens/kos_detail_screen_test.dart` | `flutter analyze`, widget test tombol Salin Nomor & WhatsApp, dan uji manual di device: klik kos -> salin nomor muncul notifikasi -> klik Hubungi via WhatsApp membuka `wa.me/62...`. | DONE |

---

## Slice 2: Pencarian dan Filter
*Hasil akhir slice: Pencari kos dapat mencari kos berdasarkan teks (nama, area, alamat) serta memfilter tipe kos, harga maksimum, dan fasilitas (logika AND), termasuk menangani hasil kosong dengan reset filter.*

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T06** | Tambah parameter pencarian teks (*case-insensitive* pada `name`, `area`, `address`), filter `type`, `maxPrice`, dan `facilities` (logika **AND**) pada `KosRepository` dan state filter + reset di `KosProvider`. | US02 (US02-AC1, US02-AC2) | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/providers/kos_filter_test.dart` | `flutter analyze` dan unit test `KosProvider` memverifikasi kombinasi pencarian `"singaraja"` + `Putra` + maks `2000000` + `WiFi` & `AC` (logika AND) serta reset filter. | TODO |
| **T07** | Tambah UI kolom pencarian, filter tipe (`Semua`/`Putra`/`Putri`/`Campur`), input harga maksimum, dan chip fasilitas tetap (`WiFi`, `AC`, `Kamar Mandi Dalam`, `Kasur & Lemari`, `Parkir Motor`, `Dapur Bersama`), serta tampilan hasil kosong + tombol reset filter di `HomeScreen`. | US02 (US02-AC1, US02-AC2), NFR Kemudahan Pakai | `lib/screens/home_screen.dart`, `lib/widgets/kos_filter_sheet.dart`, `test/screens/home_filter_test.dart` | `flutter analyze`, widget test filter & hasil kosong + reset, dan uji langsung di device/emulator sesuai skenario US02-AC1 dan US02-AC2. | TODO |

---

## Slice 3: Login Pemilik
*Hasil akhir slice: Pemilik kos dapat mendaftar atau masuk dengan email dan password dari tombol area pemilik di `HomeScreen`, diarahkan ke `OwnerDashboardScreen`, atau melihat pesan error Bahasa Indonesia jika gagal.*

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T08** | Buat `AuthRepository` (`signUp`, `signInWithPassword`, `signOut`, `currentUser`) dan `AuthProvider` (state sesi pemilik `isLoggedIn`, loading, error Bahasa Indonesia untuk kredensial salah/koneksi gagal). | US04 (US04-AC1, US04-AC2) | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `lib/main.dart`, `test/providers/auth_provider_test.dart` | `flutter analyze` dan unit test `AuthProvider` (daftar berhasil, login berhasil, password salah & error jaringan menghasilkan pesan Bahasa Indonesia). | TODO |
| **T09** | Bangun `OwnerLoginScreen` (tab/mode Masuk & Daftar email + password tanpa verifikasi email) dan kerangka `OwnerDashboardScreen` (**Kelola Kos Saya** + tombol Keluar), serta tombol navigasi area pemilik di `HomeScreen` (auto-redirect sesuai status login). | US04 (US04-AC1, US04-AC2) | `lib/screens/owner_login_screen.dart`, `lib/screens/owner_dashboard_screen.dart`, `lib/screens/home_screen.dart`, `test/screens/owner_login_screen_test.dart` | `flutter analyze`, widget test form login/daftar, dan uji di device: daftar akun baru langsung masuk ke `OwnerDashboardScreen`, login password salah tetap di `OwnerLoginScreen` dengan pesan error. | TODO |

---

## Slice 4: Tambah, Ubah, Hapus Kos Milik Sendiri
*Hasil akhir slice: Pemilik kos yang sudah login dapat melihat daftar kos miliknya, menambah kos baru, mengubah detail kos, dan menghapus kos miliknya dengan dialog konfirmasi, sementara akses ke kos milik orang lain ditolak RLS.*

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T10** | Tambah method `fetchOwnerKos`, `createKos`, `updateKos`, dan `deleteKos` di `KosRepository` dan `KosProvider` (beserta sinkronisasi daftar publik & daftar pemilik serta pesan error RLS/jaringan Bahasa Indonesia). | US05 (US05-AC1), US06 (US06-AC1, US06-AC2, US06-AC3) | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/providers/kos_crud_test.dart` | `flutter analyze` dan unit test `KosProvider` untuk operasi fetch owner, create, update, delete, serta penanganan error otorisasi. | TODO |
| **T11** | Bangun `KosFormScreen` untuk tambah & ubah kos (field wajib: `name`, `area`, `address`, `type`, `price_per_month`, `total_rooms`, `available_rooms`, `facilities`, `description`, `owner_name`, `owner_whatsapp`; validasi `0 <= available_rooms <= total_rooms`) dan hubungkan dari `OwnerDashboardScreen`. | US05 (US05-AC1, US05-AC2), US06 (US06-AC1) | `lib/screens/kos_form_screen.dart`, `lib/screens/owner_dashboard_screen.dart`, `test/screens/kos_form_screen_test.dart` | `flutter analyze`, widget test validasi `available_rooms > total_rooms` / negatif ditolak, dan uji di device: tambah & ubah kos tersimpan ke Supabase dan tampil di beranda. | TODO |
| **T12** | Lengkapi `OwnerDashboardScreen` dengan daftar kos milik `auth.uid()`, tombol ubah ke `KosFormScreen`, tombol hapus dengan dialog konfirmasi (*"Apakah Anda yakin ingin menghapus kos ini?"* -> **"Hapus"**), serta verifikasi kebijakan RLS lintas pemilik. | US06 (US06-AC2, US06-AC3), NFR Keamanan | `lib/screens/owner_dashboard_screen.dart`, `test/screens/owner_dashboard_screen_test.dart` | `flutter analyze`, widget test dialog konfirmasi hapus, uji di device hapus permanen dari tabel `kos`, dan uji request API Supabase dengan token Pemilik A mencoba `UPDATE`/`DELETE` kos Pemilik B ditolak RLS. | TODO |

---

## Slice 5 (Bonus): Ketersediaan Kamar
*Hasil akhir slice: Pemilik kos dapat memperbarui jumlah `available_rooms` secara instan dari `OwnerDashboardScreen` (tombol `-` / `+` atau **"Tandai Penuh"**) dalam hitungan detik dan perubahan langsung terlihat di `HomeScreen`.*

| ID | Tujuan | Story & AC Terkait | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T13** | Tambah kontrol cepat ketersediaan kamar (`-` / `+` dengan batas `0..total_rooms` dan aksi **"Tandai Penuh"** -> `available_rooms = 0`) pada kartu kos di `OwnerDashboardScreen` yang langsung memanggil `updateKos` dan me-refresh `HomeScreen`. | US06 (US06-AC1), Tujuan Terukur #2 (≤ 2 menit) | `lib/screens/owner_dashboard_screen.dart`, `lib/providers/kos_provider.dart`, `test/screens/owner_availability_test.dart` | `flutter analyze`, widget test batas `0..total_rooms`, dan uji di device: tekan `-` hingga `0` / **"Tandai Penuh"** lalu kembali ke `HomeScreen` dan verifikasi badge **"Penuh"** langsung muncul. | TODO |
