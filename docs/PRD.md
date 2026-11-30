# PRD: KosFinder (Versi 1)

## 1. Masalah dan Tujuan Terukur
- **Masalah:** Informasi kos tersebar di media sosial, grup WhatsApp, dan mulut ke mulut sehingga pencari sulit membandingkan harga dan fasilitas, sementara pemilik kesulitan memperbarui ketersediaan kamar secara cepat.
- **Tujuan Terukur:**
  1. Pencari dapat menemukan, memfilter, dan melihat detail kos (harga, fasilitas, ketersediaan, kontak WhatsApp) tanpa login dalam **≤ 3 langkah** dari beranda.
  2. Pemilik dapat mendaftar, menambah kos, dan memperbarui jumlah kamar tersedia (`available_rooms`) dalam **≤ 2 menit**, dengan perubahan langsung terlihat oleh pencari.

## 2. Pengguna
- **Pencari Kos:** Mahasiswa atau masyarakat umum; dapat mengakses seluruh fitur pencarian dan detail **tanpa login**.
- **Pemilik Kos:** Pemilik/pengelola kos; **wajib login** (email + password) untuk menambah, mengubah, dan menghapus kos miliknya sendiri.

## 3. Scope Versi 1
- **Masuk Scope (V1):**
  - Aplikasi Android (Flutter) dengan backend Supabase dan antarmuka penuh Bahasa Indonesia.
  - Beranda pencari kos: daftar kos (urut `updated_at` terbaru), placeholder ikon berdasarkan tipe kos (`Putra`/`Putri`/`Campur`), badge **"Penuh"** jika `available_rooms == 0`.
  - Pencarian teks bebas (*case-insensitive* pada nama kos, area/kampus terdekat, alamat), filter **Tipe Kos** (`Semua`/`Putra`/`Putri`/`Campur`), filter batas **harga maksimum** (Rp/bulan), dan filter fasilitas tetap (`WiFi`, `AC`, `Kamar Mandi Dalam`, `Kasur & Lemari`, `Parkir Motor`, `Dapur Bersama`) dengan logika **AND**.
  - Halaman detail kos dengan info lengkap, tombol **Salin Nomor**, dan **Hubungi via WhatsApp** (`wa.me/62...` via `url_launcher`).
  - Autentikasi pemilik (daftar & masuk dengan email + password tanpa verifikasi email) dan CRUD kos milik sendiri pada tabel `kos` (termasuk `owner_name` dan `owner_whatsapp`, validasi `0 <= available_rooms <= total_rooms`, hard delete dengan dialog konfirmasi).
- **TIDAK Masuk Scope (V1):**
  - Pembayaran online, fitur chat dalam aplikasi, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto maupun URL gambar eksternal, peta, serta tabel `profiles` terpisah.

## 4. Non-Functional Requirements (NFR)
- **Keamanan:** Kebijakan Row Level Security (RLS) Supabase wajib memblokir operasi `INSERT`/`UPDATE`/`DELETE` pada tabel `kos` oleh pengguna yang bukan pemiliknya (`owner_id != auth.uid()`), dapat diuji via request API langsung.
- **Keandalan:** Ketika koneksi internet terputus atau permintaan ke Supabase gagal, aplikasi tidak *crash*, menampilkan pesan error Bahasa Indonesia, dan menyediakan aksi coba lagi.
- **Kemudahan Pakai:** Pengguna baru dapat membuka daftar kos dan melakukan pencarian/filter pertama tanpa panduan dan tanpa login dalam ≤ 30 detik.
- **Performa:** Daftar kos beranda dan hasil filter dari Supabase termuat dan tampil di layar dalam **≤ 3 detik** pada koneksi 4G/WiFi normal (untuk ≤ 100 data kos).
- **Privasi:** Kredensial Supabase dibaca melalui `--dart-define` saat kompilasi/menjalankan aplikasi tanpa menyimpan key di kode sumber maupun file aset; hanya data publik kos (`owner_name`, `owner_whatsapp`, info kos) yang dapat dibaca publik, sedangkan email/password akun pemilik tidak diekspos ke pencari.

## 5. User Stories
- **US01:** Sebagai pencari kos, saya ingin melihat daftar kos terbaru beserta status ketersediaannya tanpa login, agar saya bisa langsung memantau pilihan kos yang ada.
- **US02:** Sebagai pencari kos, saya ingin mencari kos berdasarkan area serta menyaring tipe kos, harga maksimum, dan fasilitas, agar saya cepat menemukan kos yang sesuai kebutuhan dan anggaran.
- **US03:** Sebagai pencari kos, saya ingin melihat detail kos dan menghubungi pemilik melalui WhatsApp atau menyalin nomornya, agar saya bisa menanyakan kamar secara langsung.
- **US04:** Sebagai pemilik kos, saya ingin mendaftar dan masuk dengan email dan password, agar saya bisa mengakses menu pengelolaan kos saya.
- **US05:** Sebagai pemilik kos, saya ingin menambahkan data kos baru beserta fasilitas, harga, `owner_name`, `owner_whatsapp`, dan jumlah kamar, agar kos saya dapat ditemukan pencari.
- **US06:** Sebagai pemilik kos, saya ingin mengubah ketersediaan kamar/detail serta menghapus kos milik saya sendiri, agar informasi kos selalu akurat.

## 6. Acceptance Criteria

- **US01-AC1 (Daftar & Status Penuh):** *Given* terdapat data kos di Supabase dengan `available_rooms = 0` dan `available_rooms > 0`, *When* pencari membuka beranda tanpa login, *Then* seluruh kos tampil urut `updated_at` terbaru, harga berformat `Rp .../bulan`, dan kos dengan `available_rooms = 0` tetap tampil dengan badge **"Penuh"**.
- **US01-AC2 (Data Kosong):** *Given* tabel `kos` di Supabase kosong, *When* pencari membuka beranda, *Then* aplikasi menampilkan pesan kosong yang jelas (mis. *"Belum ada data kos tersedia"*).
- **US01-AC3 (Koneksi Gagal):** *Given* perangkat tidak memiliki koneksi internet, *When* pencari membuka atau me-refresh beranda, *Then* aplikasi menampilkan pesan kegagalan koneksi dan tombol **"Coba Lagi"** tanpa *crash*.

- **US02-AC1 (Cari Area & Filter AND):** *Given* terdapat kos `Putra` di area "Singaraja" seharga Rp 1.500.000 dengan fasilitas `WiFi` dan `AC`, serta kos lain yang hanya memiliki `WiFi`, *When* pencari mengetik `"singaraja"`, memilih tipe `Putra`, mengisi harga maksimum `2000000`, dan mencentang `WiFi` serta `AC`, *Then* hanya kos yang memenuhi seluruh kriteria (logika **AND**) yang tampil.
- **US02-AC2 (Hasil Filter Kosong):** *Given* kombinasi kata kunci, tipe, harga maksimum, dan fasilitas tidak cocok dengan kos mana pun, *When* pencari menerapkan pencarian/filter, *Then* aplikasi menampilkan status hasil kosong dan opsi reset filter.

- **US03-AC1 (Buka WhatsApp):** *Given* pencari berada di halaman detail kos dengan `owner_whatsapp = 081234567890`, *When* pencari menekan **"Hubungi via WhatsApp"**, *Then* aplikasi membuka tautan eksternal `https://wa.me/6281234567890`.
- **US03-AC2 (Salin Nomor):** *Given* pencari berada di halaman detail kos, *When* pencari menekan **"Salin Nomor"**, *Then* nomor WhatsApp tersalin ke clipboard dan muncul notifikasi singkat konfirmasi.

- **US04-AC1 (Daftar & Masuk Berhasil):** *Given* pemilik belum memiliki akun, *When* pemilik mengisi email dan password valid lalu menekan daftar, *Then* akun dibuat di Supabase Auth tanpa verifikasi email dan pemilik langsung masuk ke halaman **Kelola Kos Saya**.
- **US04-AC2 (Kredensial Salah / Koneksi Gagal):** *Given* pemilik memasukkan password salah atau koneksi terputus saat login, *When* pemilik menekan masuk, *Then* aplikasi menampilkan pesan error Bahasa Indonesia yang sesuai dan tetap berada di halaman login.

- **US05-AC1 (Tambah Kos Valid):** *Given* pemilik sudah login di halaman **Kelola Kos Saya**, *When* pemilik mengisi seluruh field wajib (`nama`, `area/alamat`, `tipe`, `harga`, `total_rooms >= available_rooms >= 0`, `fasilitas`, `owner_name`, `owner_whatsapp`) dan menyimpan, *Then* data tersimpan di tabel `kos` Supabase dan muncul di daftar kos.
- **US05-AC2 (Validasi Jumlah Kamar):** *Given* pemilik mengisi `available_rooms` lebih besar dari `total_rooms` atau bernilai negatif, *When* pemilik menekan simpan, *Then* form menolak penyimpanan dan menampilkan pesan validasi.

- **US06-AC1 (Ubah Ketersediaan):** *Given* pemilik memiliki kos terdaftar, *When* pemilik mengubah `available_rooms` menjadi `0` dan menyimpan, *Then* `updated_at` diperbarui dan di beranda pencari kos tersebut langsung berlabel **"Penuh"**.
- **US06-AC2 (Hapus dengan Konfirmasi):** *Given* pemilik menekan tombol hapus pada kos miliknya, *When* dialog *"Apakah Anda yakin ingin menghapus kos ini?"* dikonfirmasi **"Hapus"**, *Then* data kos terhapus permanen dari tabel `kos` Supabase.
- **US06-AC3 (Akses Milik Orang Lain Ditolak):** *Given* Pemilik A mencoba mengubah atau menghapus data kos milik Pemilik B (baik melalui UI maupun permintaan langsung ke API Supabase), *When* permintaan dijalankan, *Then* Supabase RLS menolak aksi tersebut dengan error otorisasi dan data Pemilik B tidak berubah.
