# Sistem Pengelolaan Sampah - DLH Kabupaten Sukabumi

Aplikasi web untuk mengelola pengangkutan sampah di Dinas Lingkungan Hidup (DLH) Kabupaten Sukabumi: data TPS, jalur layanan, armada, petugas, jadwal pengangkutan, pemeriksaan kendaraan, serta laporan sampah dari masyarakat lengkap dengan foto, lokasi di peta, notifikasi, dan penilaian.

Aplikasi terdiri dari dua bagian:

- **Backend** (folder utama repo): REST API Node.js + Express, berjalan di `http://localhost:3000`.
- **Frontend** (`frontend/`): React + Vite, berjalan di `http://localhost:5173`. Request ke backend lewat proxy Vite (`/be`), jadi cukup membuka satu alamat.

## Fitur per Pengguna

### Admin Korwil
- Dashboard ringkasan armada, jadwal, dan laporan
- Kelola data TPS, jalur layanan, kendaraan, dan petugas (sopir dan kru)
- Jadwal rutin dan jadwal pengangkutan, dengan pengecekan jadwal bentrok
- Laporan masyarakat: tentukan prioritas, jadwalkan pengangkutan, catat laporan dari telepon/WhatsApp
- Melihat hasil pemeriksaan kendaraan

### Sopir (ketua tim)
- Jadwal dan armada yang ditugaskan
- Pemeriksaan kendaraan sebelum berangkat dan sesudah pulang (dengan foto)
- Menyelesaikan pengangkutan dengan catatan dan foto kegiatan
- Melihat laporan masyarakat yang dijadwalkan kepadanya

### Pengawas Bidang
- Dashboard pengawasan, memantau jadwal dan laporan
- Memberi teguran pada laporan yang terlambat ditangani

### Masyarakat
- Daftar dan masuk dengan email (kode OTP) atau akun Google
- Membuat laporan sampah: foto dari kamera, lokasi otomatis (Geolocation API), titik dapat digeser di peta Mapbox, alamat terisi otomatis (Nominatim)
- Laporan Saya: memantau status dan memberi penilaian
- Cek status laporan dengan kode laporan dan nomor telepon

Notifikasi untuk semua peran dikirim secara realtime melalui Socket.IO, dan kabar laporan dikirim ke email pelapor.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Backend | Node.js, Express 4, better-sqlite3 (SQLite), express-session, bcryptjs, Multer, Nodemailer, Socket.IO |
| Frontend | React 19, Vite 8, React Router, Axios, Socket.IO Client, Mapbox GL JS 3, Lucide React |
| Layanan luar | Mapbox (peta), Nominatim OpenStreetMap (alamat dari koordinat), Gmail SMTP (email OTP), Google Identity Services (masuk dengan Google) |

## Tahapan Instalasi

### 1. Siapkan perangkat lunak
- **Node.js versi 20.12 atau lebih baru** (disarankan versi LTS terbaru). Cek dengan `node -v`.
- **Git**.
- Browser modern yang mendukung Geolocation API, kamera, dan WebGL (misalnya Google Chrome).
- Koneksi internet (untuk peta Mapbox, alamat Nominatim, email, dan login Google).

### 2. Unduh repo
```bash
git clone https://github.com/dzakyfarrasfauzan/Sistem-Pengelolaan-Sampah.git
cd Sistem-Pengelolaan-Sampah
```

### 3. Pasang library
```bash
npm install
cd frontend
npm install
cd ..
```

### 4. Isi konfigurasi `.env`

File `.env` berisi data rahasia, jadi tidak ikut diunggah ke GitHub. Buat dari contohnya:

**Backend** - salin `.env.example` menjadi `.env` di folder utama, lalu isi:

| Variabel | Isi |
|---|---|
| `EMAIL_PENGIRIM` | Alamat Gmail pengirim kode OTP dan kabar laporan |
| `EMAIL_APP_PASSWORD` | App Password Gmail (16 huruf) dari pengaturan Keamanan akun Google |
| `GOOGLE_CLIENT_ID` | Client ID OAuth dari Google Cloud Console untuk tombol "Masuk dengan Google" (tambahkan `http://localhost:5173` ke Authorized JavaScript origins) |
| `PORT` *(opsional)* | Port backend, bawaan `3000` |
| `FRONTEND_URL` *(opsional)* | Alamat frontend yang diizinkan CORS, bawaan `http://localhost:5173` |

**Frontend** - salin `frontend/.env.example` menjadi `frontend/.env`, lalu isi:

| Variabel | Isi |
|---|---|
| `VITE_MAPBOX_TOKEN` | Token publik Mapbox (diawali `pk.`) dari https://account.mapbox.com > Tokens |
| `VITE_API_URL` *(opsional)* | Kosongkan agar request lewat proxy Vite ke `http://localhost:3000` |

Tanpa `EMAIL_*` aplikasi tetap jalan, tetapi email OTP tidak terkirim. Tanpa `VITE_MAPBOX_TOKEN` peta tidak tampil.

### 5. Jalankan aplikasi

**Cara cepat (Windows):** klik dua kali `jalankan.bat`. File ini menghentikan aplikasi lama di port 3000/5173, memasang library yang belum ada, menjalankan backend dan frontend di dua jendela, lalu membuka browser.

**Cara manual (dua terminal):**
```bash
# Terminal 1 - backend
npm start

# Terminal 2 - frontend
cd frontend
npm run dev
```

Buka **http://localhost:5173**. Halaman masuk petugas ada di **http://localhost:5173/login**.

> Kamera dan lokasi hanya diizinkan browser pada konteks aman. Buka aplikasi lewat `http://localhost`, bukan lewat alamat IP.

## Database

Database SQLite ada di `database/database.sqlite` dan **sudah berisi data uji coba**: data TPS, jalur layanan, armada, petugas, jadwal, laporan masyarakat (termasuk LP-20261205-001 dan LP-20261215-002), pemeriksaan kendaraan, notifikasi, dan penilaian. Foto laporan dan kegiatan yang dirujuk database ada di `public/uploads/`.

- Struktur tabel ada di `database/schema.sql`. Koneksi, migrasi kolom, dan data awal ada di `database/db.js`.
- Saat berjalan, SQLite membuat file sementara `database.sqlite-wal` dan `database.sqlite-shm`. Keduanya tidak diunggah.
- **Mulai dari database kosong:** hentikan aplikasi, hapus `database/database.sqlite`, lalu jalankan lagi. Database baru akan dibuat otomatis dari `schema.sql` beserta akun contoh (`admin`, `pengawas`, `sopir1`, `sopir2`).

### Akun pada database uji coba

| Peran | Username | Password |
|---|---|---|
| Admin Korwil | `admin` | `admin123` |
| Pengawas Bidang | `pengawas` | `pengawas123` |
| Sopir | `irlan`, `eki`, `rifki`, `hidayat`, `maman`, `gia`, `alip`, `ahyan`, `dudu` | `sopir123` |

Akun masyarakat dibuat sendiri lewat halaman **Daftar** (email + kode OTP) atau **Masuk dengan Google**.

## Ringkasan Endpoint API

| Prefix | Akses | Keterangan |
|---|---|---|
| `POST /login`, `POST /logout`, `GET /me` | Petugas | Login dan logout berbasis session |
| `/api/public/*` | Publik | Kirim laporan dan cek status laporan |
| `/masyarakat/*` | Masyarakat | Daftar, OTP, login Google, profil, laporan saya, penilaian |
| `/admin/*` | Admin | Dashboard, TPS, jalur, kendaraan, petugas, jadwal, laporan masyarakat, pemeriksaan |
| `/sopir/*` | Sopir | Jadwal, pemeriksaan kendaraan, penyelesaian pengangkutan |
| `/pengawas/*` | Pengawas | Dashboard, jadwal, laporan, teguran |
| `/api/*` | Login | Detail data dan notifikasi |
| `/uploads/*` | Publik | File foto |

## Struktur Folder

```text
├── database/          # schema.sql, db.js (koneksi, migrasi, seed), database.sqlite
├── middleware/        # Cek login/peran dan konfigurasi upload foto
├── models/            # Kelas model (User, Admin, Sopir, Pengawas, Masyarakat, Tps, Kendaraan, JadwalPengangkutan, LaporanMasyarakat, dll.)
├── routes/            # Controller Express per peran (Admin, Sopir, Pengawas, Masyarakat, Public, Auth, Api)
├── utils/             # Email, notifikasi, Socket.IO, jadwal, bentrok jadwal, waktu
├── public/uploads/    # Foto laporan, pemeriksaan, dan kegiatan
├── server.js          # Entry point backend
├── jalankan.bat       # Menjalankan backend + frontend sekaligus (Windows)
└── frontend/
    ├── src/
    │   ├── components/    # Layout per peran, notifikasi, pilih foto, grafik, dll.
    │   ├── pages/         # Beranda, Lapor Sampah, Cek Status, Login
    │   │   ├── admin/     # Halaman Admin Korwil
    │   │   ├── sopir/     # Halaman Sopir
    │   │   ├── pengawas/  # Halaman Pengawas
    │   │   └── masyarakat/# Daftar, Masuk, Verifikasi, Lupa Password, Laporan Saya
    │   ├── config.js      # Alamat API dan token Mapbox
    │   └── App.jsx        # Routing
    └── vite.config.js     # Proxy /be ke backend
```

## Lisensi
Dibuat untuk keperluan Dinas Lingkungan Hidup Kabupaten Sukabumi sebagai bagian dari penelitian skripsi.
