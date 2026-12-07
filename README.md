# SchoolCare

Aplikasi Flutter untuk memantau kehadiran, aktivitas, dan perkembangan akademik siswa. Ada empat tampilan sesuai peran pengguna: **Orang Tua**, **Guru**, **Wali Kelas**, dan **Pihak Sekolah**. Backend memakai **Supabase**.

---

## Fitur Utama

| Peran | Fitur |
|---|---|
| **Orang Tua** | Beranda dengan pemilih anak, kalender kehadiran berbasis emotikon, progress kehadiran bulanan, riwayat status (balon chat dari guru), catatan kehadiran per mapel, pengajuan Form Izin dengan lampiran surat |
| **Guru** | Jadwal mengajar, Absen Mengajar (foto bukti + berita acara), absensi siswa per jam pelajaran, ubah status siswa (Hadir/Terlambat/Izin/Sakit/Alpa) beserta catatan, tugas |
| **Wali Kelas** | Absensi pagi, daftar dan detail siswa, tab Catatan Guru dari guru mapel |
| **Pihak Sekolah** | Manajemen akun, pengumuman, kalender, jadwal kelas, laporan |

---

## Cara Menjalankan

### 1. Ambil kode terbaru

```powershell
cd D:\SchoolCare        # sesuaikan dengan lokasi folder project
git switch main
git pull
```

> Kalau memakai **Command Prompt (cmd)**, pindah drive harus dengan `cd /d D:\SchoolCare`.

### 2. Buat file `.env`

Buat file `.env` di root project (sejajar dengan `pubspec.yaml`):

```env
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=isi_dengan_anon_atau_publishable_key
```

Ambil nilainya dari Supabase → Project Settings → API.

> ⚠️ Pakai **anon/publishable key** saja. **Jangan** memakai `service_role`/secret key, dan **jangan pernah commit file `.env`**. Repo ini publik. Yang boleh ada di repo hanya `.env.example`.

### 3. Install dependency & jalankan

```powershell
flutter pub get
flutter run -d chrome
```

Kalau build gagal karena folder TEMP (misalnya nama user Windows mengandung spasi), arahkan TEMP ke folder lain dulu:

```powershell
# PowerShell
$env:TEMP="D:\tmp"; $env:TMP="D:\tmp"
```

```bat
:: Command Prompt
set TEMP=D:\tmp
set TMP=D:\tmp
```

Selama aplikasi berjalan: tekan **`R`** untuk hot restart setelah mengubah kode, **`q`** untuk berhenti.

### 4. Login

Akun dibuat oleh **Pihak Sekolah** lewat menu **Akun** (memakai Edge Function `supabase/functions/create-user/`).

#### Akun uji

| Peran | Keterangan | Email |
|---|---|---|
| Pihak Sekolah (Admin) | Kelola akun, pengumuman, kalender, jadwal | `admin@schoolcare.test` |
| Guru | Guru mapel PJOK | `guru.pjok2@schoolcare.test` |
| Wali Kelas | Wali kelas 5A | `guru.5a@schoolcare.test` |
| Orang Tua | Orang tua Fajar (kelas 5A) | `ortu.5a.1@schoolcare.test` |

Password semua akun: `SchoolCare123`

---

## Struktur Folder

```
lib/
├── core/              # tema (AppColors, font, ukuran), konfigurasi, util
│   └── theme/
├── shared/            # widget & service yang dipakai bersama
│   └── widgets/       # termasuk gemes.dart (BalonChat, KotakGlossy, dll.)
└── features/          # satu folder per fitur/peran
    ├── auth/
    ├── orang_tua/
    ├── guru/
    ├── wali_kelas/
    └── ...            # Pihak Sekolah, laporan, dll.
        ├── data/      # *_repository.dart → satu-satunya tempat query Supabase
        ├── models/
        ├── pages/
        └── widgets/
assets/
├── emotikon/          # 5 emotikon kehadiran
└── maskot/            # maskot Tasi
docs/
└── DESIGN_HANDOFF.md  # panduan desain UI
supabase/
└── functions/create-user/
```

---

## Aturan Tim

1. **Import Material** lewat `package:material_ui/material_ui.dart`, bukan langsung dari Flutter.
2. **Query Supabase hanya di `data/*_repository.dart`**, tidak di halaman atau widget.
3. **Jangan kerja langsung di `main`.** Selalu buat branch, lalu ajukan Pull Request.
4. Kalau mengedit file di `pages/` atau `widgets/`, **jangan hapus pembungkus tampilan** (`LembarPutih`, `Permukaan`, dll.). Ubah logikanya saja.
5. Mau mengedit file yang sedang dikerjakan anggota lain? **Kabari dulu** di grup supaya tidak bentrok.
6. Perubahan pada file bersama (`core/`, `shared/`, router, auth) harus lewat PR dan dicek anggota lain.

### Alur kerja Git

```powershell
git switch main
git pull
git switch -c feat/nama-fitur        # atau fix/nama-bug

# ... kerjakan, tes dengan flutter run ...

# cek tidak ada file rahasia yang ikut
git status --short | Select-String "\.env|web/|\.idea|\.iml"

git add .
git commit -m "pesan singkat perubahan"
git push -u origin feat/nama-fitur
```

Lalu buka GitHub → **Compare & pull request** → pastikan `base: main ← compare: feat/nama-fitur` → **Create pull request**. Setelah di-merge:

```powershell
git switch main
git pull
git branch -d feat/nama-fitur
```

---

## Komponen & Service Siap Pakai

| Kebutuhan | Gunakan |
|---|---|
| Login, sesi, peran pengguna | `auth_provider.dart` |
| Halaman profil | halaman profil bersama di `features/auth/` |
| Akses Supabase | client Supabase di `core/` (dipanggil dari repository) |
| Badge status kehadiran | `StatusBadge` |
| Tampilan loading / kosong / error | widget state view di `shared/widgets/` |
| Format tanggal Indonesia | util tanggal di `core/` |
| Buka WhatsApp / URL | service link di `shared/` |
| Kartu, frame, balon chat, tombol glossy | `LembarPutih`, `Permukaan`, `BalonChat`, `KotakGlossy` |
