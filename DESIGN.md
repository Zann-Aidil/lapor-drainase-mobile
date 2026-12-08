# DESIGN.md: Lapor Drainase Mobile

## Design Read

Aplikasi pencatatan lapangan untuk warga RT/RW dan petugas kebersihan kelurahan saat mendata titik parit tersumbat serta mengatur jadwal kerja bakti akhir pekan. Antarmuka dirancang tetap terbaca jelas di bawah cahaya matahari luar ruangan dengan kontras tinggi, tombol sentuh berukuran minimal 48dp untuk pemakaian satu tangan di tepi jalan, dan tanpa animasi dekoratif yang menghambat pengisian formulir.

Dial: ENERGY 1 / RHYTHM 2 / MOTION 1

## Palet Warna dan Kontras WCAG AA

Palet dibatasi pada 3 warna inti (kanvas batu kapur, hijau pinus saluran, tinta gambut gelap) ditambah 1 warna aksen terakota khusus peringatan luapan darurat. Seluruh pasangan teks dan bidang telah diuji menggunakan rumus luminansi relatif WCAG 2.1.

| Peran | Hex | Pasangan Latar/Teks | Rasio Kontras | Status WCAG AA |
|---|---|---|---|---|
| Kanvas utama | `#F6F7F4` | Teks utama `#18221D` | 15.19:1 | Lulus (>= 4.5:1) |
| Permukaan kartu | `#FFFFFF` | Teks utama `#18221D` | 16.34:1 | Lulus (>= 4.5:1) |
| Teks sekunder | `#43534B` | Permukaan `#FFFFFF` | 8.15:1 | Lulus (>= 4.5:1) |
| Garis batas kontrol | `#5C6F66` | Kanvas `#F6F7F4` | 4.98:1 | Lulus (>= 3.0:1) |
| Hijau pinus utama | `#1B5E4A` | Teks tombol `#FFFFFF` | 7.65:1 | Lulus (>= 4.5:1) |
| Latar lencana aman | `#E6F2EE` | Teks status `#114233` | 9.89:1 | Lulus (>= 4.5:1) |
| Aksen darurat terakota | `#B84A14` | Teks aksi `#FFFFFF` | 5.21:1 | Lulus (>= 4.5:1) |
| Latar lencana darurat | `#FCEEE7` | Teks darurat `#7D2D07` | 8.23:1 | Lulus (>= 4.5:1) |

Aplikasi memakai tema terang tetap karena pencatatan saluran drainase dilakukan warga di ruang terbuka pada siang hari, sehingga latar terang bertekstur rendah pantulan menjaga keterbacaan dibanding latar gelap yang memantulkan bayangan langit pada layar ponsel.

## Tipografi

Font bawaan platform (`Roboto` pada Android) dipilih agar aplikasi tidak bergantung pada unduhan aset font saat koneksi seluler di lapangan lemah, sekaligus menjaga keterbacaan angka ukuran endapan dan kode RT/RW.

| Tingkat Teks | Ukuran | Ketebalan | Tinggi Baris | Kegunaan |
|---|---|---|---|---|
| Judul halaman | 20sp | 700 | 1.3 | Identitas layar pada bilah atas |
| Judul kartu lokasi | 16sp | 600 | 1.35 | Nama jalan atau gang titik sumbatan |
| Isi laporan | 14sp | 400 | 1.45 | Deskripsi material sumbatan dan catatan petugas |
| Label status dan metadata | 12sp | 600 | 1.3 | Kode saluran, tinggi endapan, dan waktu lapor |

## Hierarki Tata Letak dan Alasan Keputusan

Setiap keputusan visual ditetapkan dengan alasan fungsional satu kalimat:

1. Warna hijau pinus `#1B5E4A` dipakai untuk navigasi dan tindakan simpan utama supaya warna terakota `#B84A14` hanya muncul ketika ada titik berstatus `Darurat Banjir`.
2. Susunan halaman beranda menempatkan ringkasan jumlah titik darurat dan bilah penyaring status tepat di atas daftar laporan agar petugas langsung menemukan lokasi prioritas pengerukan tanpa menggulir panjang.
3. Tipografi mempertahankan huruf sentence case tanpa pelacakan huruf lebar agar alamat jalan dan nomor RT/RW cepat dipindai mata.
4. Jarak antar-elemen menggunakan skala kelipatan 4dp (8dp di dalam kelompok metadata, 12dp antar-bidang kartu, 16dp batas tepi layar) untuk memisahkan ringkasan wilayah dari daftar kartu laporan sesuai RHYTHM 2.
5. Kartu laporan dibatasi garis tepi tegas 1dp `#5C6F66` tanpa bayangan mengambang agar batas antar-laporan tetap terlihat pada layar ponsel berpanel kontras rendah.
6. Ikon Material hanya dipasang bersama teks label eksplisit pada lencana prioritas dan navigasi bawah supaya pengguna buta warna tidak bergantung pada warna semata.

## Standar Aksesibilitas dan Status Antarmuka

1. Seluruh tombol aksi, chip penyaring, dan tombol ikon memiliki ukuran bidik sentuh minimal 48x48dp.
2. Komponen ikon menyertakan `tooltip` dan pembungkus `Semantics` berbahasa Indonesia untuk pembaca layar TalkBack.
3. Halaman daftar laporan dan jadwal gotong royong wajib menampilkan tiga status data secara eksplisit: status memuat (`Loading`) dengan keterangan teks proses, status kosong (`Empty`) dengan penjelasan penyebab serta tombol tindakan lanjutan, dan status galat (`Error`) dengan pesan kegagalan serta tombol muat ulang.
