# Lapor Drainase Mobile

Aplikasi Android berbasis Flutter untuk mencatat titik saluran drainase atau parit lingkungan yang tersumbat di tingkat RT dan RW. Pengurus lingkungan maupun petugas lapangan dapat menyaring prioritas pengerukan berdasarkan tinggi endapan lumpur serta mengelola jadwal kerja bakti akhir pekan warga. Data contoh pada repositori menggunakan penyimpanan memori lokal agar alur pelaporan, pemetaan kode saluran, serta penanganan status antarmuka dapat diuji secara luring tanpa server eksternal.

## Perangkat dan Pustaka

- Flutter SDK (Material 3, tema kontras lapangan sesuai `DESIGN.md`)
- Dart `>=3.2.0 <4.0.0`
- `flutter_test` untuk pengujian unit aturan penerjemahan kode saluran dan repositori data
- Konfigurasi target Android `compileSdk 34` (`minSdk 23`)

## Struktur Modul

| Jalur Berkas | Keterangan |
|---|---|
| `DESIGN.md` | Arah desain antarmuka, rasio kontras WCAG AA, skala tipografi, dan aturan aksesibilitas |
| `lib/models/` | Model data `LaporanDrainase`, status prioritas pengerukan, dan `JadwalGotongRoyong` |
| `lib/utils/pola_kode_saluran.dart` | Penerjemah kode saluran mentah (`DR-PRM-S3`, `PR-SEK-S2`, `SL-TER-S0`) ke label saluran dan status prioritas |
| `lib/services/drainase_repository.dart` | Repositori lokal untuk operasi baca, tambah, ubah status laporan, serta CRUD jadwal gotong royong |
| `lib/screens/` | Halaman beranda daftar titik sumbatan, formulir tambah laporan, dan pengelolaan jadwal kerja bakti |
| `lib/widgets/kartu_laporan_widget.dart` | Komponen kartu laporan dengan lencana status non-warna tunggal dan menu pembaruan penanganan |
| `test/pola_kode_saluran_test.dart` | Pengujian unit pemetaan kode database saluran serta simulasi galat penyimpanan |

## Cara Menjalankan

Pastikan Flutter SDK sudah terpasang pada sistem dan perangkat Android atau emulator aktif.

```bash
flutter pub get
flutter test
flutter run
```

## Lisensi

Proyek ini dirilis dengan lisensi MIT. Lihat berkas `LICENSE` untuk rincian hak cipta `Copyright (c) 2026 Fauzan Aidil Luthfi`.
