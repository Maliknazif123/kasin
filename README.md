# KASIN

Aplikasi Android untuk bendahara kas grup (kelas, arisan, komunitas, kantor).
Tandai siapa yang sudah bayar iuran, catat pengeluaran, tagih lewat WhatsApp,
dan bagikan rekap bulanan ala "Wrapped". Semua data tersimpan di HP
(tanpa login, tanpa server). Tersedia mode terang dan gelap.

## Fitur

- **Beranda**: total kas, progres target (misalnya study tour), jumlah yang belum
  bayar periode ini, streak periode lunas berturut-turut, dan transaksi terbaru.
- **Anggota**: ketuk nama untuk tandai lunas/batal, geser ke periode lain,
  tagih per orang atau kirim pesan tagihan grup lewat WhatsApp.
- **Catat (+)**: pengeluaran atau pemasukan lain. Hapus bisa dibatalkan.
- **Rekap**: kartu "Kas Wrapped" per bulan, siap di-screenshot atau dibagikan.
- **Arisan**: kocok pemenang dengan animasi, giliran otomatis (yang sudah dapat
  tidak ikut dikocok lagi), umumkan pemenang lewat WhatsApp.
- **Laporan PDF** bulanan untuk dibagikan ke anggota atau wali kelas.
- **Ekspor Excel** (sheet Transaksi, Iuran, Ringkasan).
- **Backup & pulihkan** semua data ke satu file `.json`, cocok saat ganti HP.
- **Lainnya**: mode tampilan Otomatis/Terang/Gelap, ubah info grup, hapus data.
- Ikon aplikasi sendiri (dibuat dengan `flutter_launcher_icons`).
- Tombol cepat terang/gelap di pojok kanan atas beranda.

## Cara menjalankan

1. Pastikan `flutter doctor` sudah hijau untuk Flutter dan Android.
2. Buka emulator dari Android Studio (Device Manager → tombol ▶), atau colok HP
   Android dengan *USB debugging* aktif.
3. Buka PowerShell di folder proyek ini, lalu jalankan:

   ```
   flutter pub get
   flutter run
   ```

Selama `flutter run` berjalan, tekan `r` untuk *hot reload* dan `q` untuk berhenti.

Mau coba cepat? Di layar pertama tekan **Coba dulu pakai data contoh**.

## Rilis

Panduan kunci rilis dan upload ke Google Play ada di [docs/RILIS.md](docs/RILIS.md).

## Menjalankan tes

```
flutter test
```

## Susunan folder

```
lib/
  main.dart              Titik awal aplikasi
  app.dart               Tema, bahasa, dan menu bawah
  core/                  Bagian yang dipakai bersama
    database/            Tabel & database (Drift/SQLite)
    format/              Format Rupiah dan tanggal
    theme/               Warna terang/gelap (gaya neo-brutalist)
    widgets/             Komponen kecil (kartu tebal, avatar, tombol tema, dll.)
  features/              Satu folder per fitur
    beranda/             Saldo, target, streak
    anggota/             Daftar anggota & tandai lunas
    iuran/               Aturan periode mingguan/bulanan
    transaksi/           Catatan pemasukan & pengeluaran
    tagih/               Pesan tagihan WhatsApp
    rekap/               Kas Wrapped bulanan
    pengaturan/          Tema dan info grup
    perkenalan/          Layar mulai & data contoh
test/                    Tes otomatis
```

Setiap fitur dibagi menjadi:
- `data/`   cara menyimpan & membaca data (repository)
- `domain/` aturan/perhitungan murni (misal periode iuran dan streak)
- `ui/`     halaman dan tampilan

## Setelah mengubah tabel database

Kalau `lib/core/database/tables.dart` diubah, buat ulang kode database dengan:

```
dart run build_runner build
```

Lalu naikkan `schemaVersion` di `app_database.dart` dan tambahkan langkah migrasi.

## Font

Space Grotesk (judul) dan Inter (teks), lisensi SIL Open Font License.
Lihat `assets/fonts/OFL-*.txt`.
