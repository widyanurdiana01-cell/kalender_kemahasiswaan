# Panduan Rilis & Notifikasi Update Otomatis (GitHub)

Aplikasi OrmaKta memeriksa rilis terbaru di GitHub Releases saat dibuka
(lewat `https://api.github.com/repos/widyanurdiana01-cell/kalender_kemahasiswaan/releases/latest`).
Jika ada versi yang lebih baru, semua pengguna otomatis melihat dialog
**"Pembaruan Tersedia"** dengan catatan rilis dan tombol **Perbarui Sekarang**
yang membuka tautan unduhan APK (diutamakan berkas `arm64`).

Jika pengguna menekan **Nanti**, versi itu tidak ditanyakan lagi; notifikasi
akan muncul lagi saat versi berikutnya dirilis.

## Langkah merilis versi baru

1. Naikkan versi di **dua tempat**:
   - `pubspec.yaml` → `version: 1.2.0+3` (nama versi + nomor build).
   - `lib/tentang_aplikasi.dart` → `versiAplikasi = '1.2.0'` dan
     `nomorBuildAplikasi = '3'`.
2. Build APK split (ringan, per arsitektur):
   ```powershell
   flutter build apk --release --split-per-abi
   ```
   Hasil di `build\app\outputs\flutter-apk\`:
   - `app-arm64-v8a-release.apk` (mayoritas HP modern — wajib diunggah)
   - `app-armeabi-v7a-release.apk`
   - `app-x86_64-release.apk`
3. Buka repo GitHub → **Releases** → **Draft a new release**.
   - Tag: `v1.2.0` (harus sama dengan versi di aplikasi).
   - Judul: misalnya `OrmaKta v1.2.0`.
   - Deskripsi: tulis daftar perubahan — teks ini yang tampil di dialog
     pembaruan.
   - Unggah berkas APK di bagian *Attach binaries*.
4. Klik **Publish release** (bukan draft/prerelease, agar terbaca oleh
   aplikasi).
5. Pengguna versi lama akan mendapat notifikasi otomatis saat membuka
   aplikasi berikutnya. Pastikan juga `git push` agar halaman web/PWA
   ter-deploy ulang.

## Catatan

- Pengecekan bersifat best-effort: saat offline atau API gagal, aplikasi
  tetap berjalan normal tanpa pesan error.
- GitHub membatasi 60 permintaan/jam per alamat IP tanpa token; karena tiap
  pengguna memakai IP masing-masing, batas ini tidak menjadi masalah.
- Konstanta repo ada di `lib/layanan_pembaruan.dart` (`repoPembaruan`).
