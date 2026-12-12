# Rilis ke Google Play (rencana Januari 2027)

Panduan ini untuk Windows + PowerShell + Android Studio.

## 1. Buat kunci rilis (sekali saja)

Kunci ini dipakai untuk menandatangani setiap update. **Kalau hilang, kamu tidak bisa
update aplikasi di Play Store**, jadi simpan cadangannya (misalnya di Google Drive
pribadi dan flashdisk). Jangan masukkan ke GitHub.

```
keytool -genkey -v -keystore $env:USERPROFILE\kasin-rilis.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias kasin
```

`keytool` ada di folder JDK Android Studio, contohnya
`C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe` kalau perintah di atas
tidak dikenali.

## 2. Buat file `android/key.properties`

```
storePassword=PASSWORD_YANG_KAMU_BUAT
keyPassword=PASSWORD_YANG_KAMU_BUAT
keyAlias=kasin
storeFile=C:\\Users\\NAMA_KAMU\\kasin-rilis.jks
```

File ini sudah ada di `.gitignore`, jadi aman (tidak ikut ter-push).

## 3. Naikkan versi

Di `pubspec.yaml`, ubah `version: 1.0.0+1`. Angka setelah `+` wajib naik di setiap
upload (1, 2, 3, ...).

## 4. Build

```
flutter clean
flutter pub get
flutter build appbundle
```

Hasilnya: `build\app\outputs\bundle\release\app-release.aab`. File `.aab` inilah yang
di-upload ke Google Play Console. Untuk dibagikan langsung (bukan lewat Play Store),
pakai `flutter build apk --release`.

## 5. Google Play Console

1. Daftar akun developer di play.google.com/console (biaya sekali bayar USD 25).
2. Akun pribadi baru wajib *closed testing* dulu: minimal 12 penguji selama 14 hari
   sebelum boleh rilis produksi. Mulai cari penguji dari Desember supaya Januari bisa rilis.
3. Siapkan: ikon 512x512 (`assets/ikon/ikon.png`), gambar fitur 1024x500,
   minimal 2 screenshot, deskripsi singkat & lengkap, dan link kebijakan privasi.
4. Isi formulir Data safety: aplikasi ini menyimpan data di HP saja.
   Kalau nanti fitur laporan online (Firebase) aktif, sebutkan data nama anggota dan
   transaksi dikirim ke server untuk dibagikan lewat link.
