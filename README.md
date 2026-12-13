# Kaskuy

Aplikasi Android untuk bendahara kas grup (kelas, arisan, komunitas, kantor).
Tandai siapa yang sudah bayar iuran, catat pengeluaran, tagih lewat WhatsApp,
dan bagikan rekap bulanan ala "Wrapped". Semua data tersimpan di HP
(tanpa login). Server hanya dipakai kalau bendahara menyalakan grup online, supaya
anggota bisa gabung dari HP mereka sendiri. Tersedia mode terang dan gelap.

**Download APK (versi tes):** https://github.com/Maliknazif123/kaskuy/releases/download/tes/kaskuy-tes.apk
**Video cara pakai:** [docs/video/kaskuy-cara-pakai.mp4](docs/video/kaskuy-cara-pakai.mp4) ·
**Halaman web:** https://maliknazif123.github.io/kaskuy/ ·
**Kebijakan privasi:** https://maliknazif123.github.io/kaskuy/privasi/

![Tampilan Kaskuy](docs/gambar/layar.jpg)

## Fitur

- **Beranda**: total kas, progres target (misalnya study tour), jumlah yang belum
  bayar periode ini, streak periode lunas berturut-turut, dan transaksi terbaru.
- **Anggota**: ketuk nama untuk tandai lunas/batal, geser ke periode lain, simpan nomor WA supaya tagihan langsung ke chat orangnya, dan kirim tagihan grup (pilih grup WA-nya, pesan sudah terisi),
  tagih per orang atau kirim pesan tagihan grup lewat WhatsApp.
- **Catat (+)**: pengeluaran atau pemasukan lain. Hapus bisa dibatalkan.
- **Rekap**: kartu "Kas Wrapped" per bulan, dibagikan sebagai gambar plus teks.
- **Arisan**: roda undian (spin) dengan konfeti, kartu pemenang dibagikan ke grup WA sebagai gambar, giliran otomatis (yang sudah dapat
  tidak ikut dikocok lagi), umumkan pemenang lewat WhatsApp.
- **Multi-grup**: satu HP bisa pegang grup kas dan grup arisan sekaligus (ketuk nama grup
  di beranda untuk pindah). Grup tambahan disiapkan untuk premium.
- **Arisan keluarga**: setoran per nomor, nomor dobel dan setengah (patungan), cek setoran
  sebelum kocok, jadwal kocok opsional dengan pengingat, kocok live bareng anggota.
- **Laporan PDF** bulanan untuk dibagikan ke anggota atau wali kelas.
- **Ekspor Excel** (sheet Transaksi, Iuran, Ringkasan).
- **Rekap bulanan CSV**: satu bulan (transaksi + saldo berjalan + status iuran), bisa dibuka di Excel, Google Sheets, atau WPS.
- **Grup online**: bendahara kirim link/kode undangan ke WhatsApp. Anggota install
  Kaskuy, gabung sendiri (pilih namanya atau daftar baru), lalu bisa lihat status iuran,
  saldo, dan uang kas dipakai buat apa. Data tersinkron otomatis.
- **"Aku sudah bayar"**: anggota kirim pengajuan + foto bukti transfer, bendahara
  tinggal tekan Terima atau Tolak. Yang diterima langsung tercatat lunas.
- **Avatar Gen Z**: rakit karakter sendiri (kulit, rambut/hijab, baju, kacamata,
  headphone, topi, kamera, gitar mini, dll).
- **Laporan web**: link yang sama bisa dibuka di browser tanpa install aplikasi
  (Firebase Firestore paket gratis + GitHub Pages).
- **Backup & pulihkan** semua data ke satu file `.json`, cocok saat ganti HP.
- **Cara pakai**: tutorial singkat muncul saat pertama buka (bisa dibuka lagi dari Lainnya).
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

## Grup online (Firebase)

- Project Firebase `kasin-391db`, paket **Spark (gratis)**. Jangan upgrade ke Blaze
  (karena itu foto bukti dikompres dan disimpan di Firestore, bukan Storage).
- Aplikasi memakai REST API Firebase (tanpa plugin native) dan masuk anonim.
  Kode ada di `lib/core/online/`, `lib/features/grup_online/` (sisi bendahara) dan
  `lib/features/gabung/` (sisi anggota).
- Data di Firestore:
  - `laporan/{kode}`: ringkasan grup (JSON), hanya HP bendahara yang bisa menulis.
  - `laporan/{kode}/anggota/{uid}`: akun anggota yang gabung (nama, avatar).
  - `laporan/{kode}/bayar/{id}`: pengajuan "sudah bayar" + bukti, status diubah bendahara.
- Aturan keamanan ada di [firebase/firestore.rules](firebase/firestore.rules).
  Setelah mengubahnya, salin ke Firebase console → Firestore → Rules → Publish.
- Link undangan `https://maliknazif123.github.io/kaskuy/laporan/?k=KODE` membuka
  aplikasi lewat `kaskuy://gabung?k=KODE` (Android), atau tampil sebagai halaman web.
- Halaman untuk anggota: [docs/laporan/index.html](docs/laporan/index.html), di-host di
  GitHub Pages (Settings → Pages → Deploy from a branch → `main` / `docs`).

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
    avatar/              Avatar rakitan & editornya
    grup_online/         Undangan, sinkron, konfirmasi bayar (bendahara)
    gabung/              Gabung grup & tampilan anggota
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
