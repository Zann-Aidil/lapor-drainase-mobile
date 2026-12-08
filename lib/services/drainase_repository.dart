import 'package:lapor_drainase_mobile/models/jadwal_gotong_royong.dart';
import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';
import 'package:lapor_drainase_mobile/utils/pola_kode_saluran.dart';

class DrainaseRepository {
  final Duration jedaSimulasiIo;
  bool simulasikanGalatPenyimpanan;

  final List<LaporanDrainase> _daftarLaporan = [];
  final List<JadwalGotongRoyong> _daftarJadwal = [];

  DrainaseRepository({
    this.jedaSimulasiIo = const Duration(milliseconds: 250),
    this.simulasikanGalatPenyimpanan = false,
    bool muatDataSampelAwal = true,
  }) {
    if (muatDataSampelAwal) {
      _isiSampelLokal();
    }
  }

  void _isiSampelLokal() {
    // Contoh rekaman awal untuk uji coba luring sebelum terhubung ke API kelurahan.
    final rekamanDatabaseMentah = <Map<String, dynamic>>[
      {
        'id': 'LP-2026-001',
        'alamat_titik': 'Jl. Kolam Ujung dekat Simpang Kampus',
        'wilayah_rt_rw': 'RT 04 / RW 02 Kel. Kenangan Baru',
        'kode_saluran': 'dr-prm-s3',
        'tinggi_endapan_cm': 42,
        'air_meluap': 1,
        'deskripsi_sumbatan':
            'Endapan lumpur bercampur sampah plastik menyumbat mulut gorong-gorong saat hujan sore.',
        'nama_pelapor': 'Hendra Wijaya (Ketua RT 04)',
        'waktu_lapor': '2026-11-28T08:15:00',
      },
      {
        'id': 'LP-2026-002',
        'alamat_titik': 'Gg. Bersama No. 14',
        'wilayah_rt_rw': 'RT 02 / RW 05 Kel. Sidorejo Hilir',
        'kode_saluran': 'PR_SEK_S2',
        'tinggi_endapan_cm': 24,
        'air_meluap': 0,
        'deskripsi_sumbatan':
            'Tumpukan ranting pohon dan pasir menutup separuh penampang parit beton.',
        'nama_pelapor': 'Siti Rahmawati (Warga RT 02)',
        'waktu_lapor': '2026-11-29T16:40:00',
      },
      {
        'id': 'LP-2026-003',
        'alamat_titik': 'Jl. Selamat Ketaren Blok C',
        'wilayah_rt_rw': 'RT 01 / RW 01 Kel. Medan Estate',
        'kode_saluran': 'SL-TER-S0',
        'tinggi_endapan_cm': 5,
        'air_meluap': 0,
        'deskripsi_sumbatan':
            'Pengerukan sedimen pasir sudah diselesaikan petugas bersama warga akhir pekan lalu.',
        'nama_pelapor': 'Rahmat Hidayat (Koordinator RW 01)',
        'waktu_lapor': '2026-11-24T10:05:00',
      },
    ];

    for (final baris in rekamanDatabaseMentah) {
      _daftarLaporan.add(PolaKodeSaluran.terjemahkanBarisDatabase(baris));
    }

    _daftarJadwal.addAll([
      JadwalGotongRoyong(
        id: 'JG-2026-01',
        titikKumpul: 'Pos Ronda Jl. Kolam Ujung',
        wilayahRtRw: 'RT 04 / RW 02',
        tanggalPelaksanaan: DateTime(2026, 12, 13),
        rentangJam: '07.30 s.d. 10.30 WIB',
        koordinatorWarga: 'Hendra Wijaya',
        perlengkapanWajib: 'Cangkul keruk, karung goni, sepatu bot karet',
        sudahTerlaksana: false,
      ),
      JadwalGotongRoyong(
        id: 'JG-2026-02',
        titikKumpul: 'Musholla Al-Ikhlas Gg. Bersama',
        wilayahRtRw: 'RT 02 / RW 05',
        tanggalPelaksanaan: DateTime(2026, 12, 6),
        rentangJam: '08.00 s.d. 11.00 WIB',
        koordinatorWarga: 'Bambang Suryono',
        perlengkapanWajib: 'Sekop pasir, gerobak sorong, sarung tangan tebal',
        sudahTerlaksana: true,
      ),
    ]);
  }

  Future<void> _periksaKondisiIo() async {
    if (jedaSimulasiIo > Duration.zero) {
      await Future<void>.delayed(jedaSimulasiIo);
    }
    if (simulasikanGalatPenyimpanan) {
      throw StateError(
        'Berkas penyimpanan lokal tidak dapat diakses. Periksa izin ruang simpan perangkat.',
      );
    }
  }

  Future<List<LaporanDrainase>> ambilDaftarLaporan() async {
    await _periksaKondisiIo();
    final salinan = List<LaporanDrainase>.from(_daftarLaporan);
    salinan.sort((a, b) {
      final bedaPrioritas =
          a.statusPrioritas.bobotUrutan.compareTo(b.statusPrioritas.bobotUrutan);
      if (bedaPrioritas != 0) {
        return bedaPrioritas;
      }
      return b.waktuLapor.compareTo(a.waktuLapor);
    });
    return salinan;
  }

  Future<LaporanDrainase> tambahLaporanBaru({
    required String alamatTitik,
    required String wilayahRtRw,
    required String kodeKategori,
    required String kodeHierarki,
    required int skalaSumbatan,
    required int tinggiEndapanCm,
    required bool airMeluapKeJalan,
    required String deskripsiSumbatan,
    required String namaPelapor,
  }) async {
    await _periksaKondisiIo();
    final kodeMentah = PolaKodeSaluran.bentukKodeSaluran(
      kodeKategori: kodeKategori,
      kodeHierarki: kodeHierarki,
      skalaSumbatan: skalaSumbatan,
    );
    final nomorUrut = (_daftarLaporan.length + 1).toString().padLeft(3, '0');
    final laporanBaru = PolaKodeSaluran.terjemahkanBarisDatabase({
      'id': 'LP-2026-$nomorUrut',
      'alamat_titik': alamatTitik.trim(),
      'wilayah_rt_rw': wilayahRtRw.trim(),
      'kode_saluran': kodeMentah,
      'tinggi_endapan_cm': tinggiEndapanCm,
      'air_meluap': airMeluapKeJalan ? 1 : 0,
      'deskripsi_sumbatan': deskripsiSumbatan.trim(),
      'nama_pelapor': namaPelapor.trim(),
      'waktu_lapor': DateTime.now().toIso8601String(),
    });
    _daftarLaporan.insert(0, laporanBaru);
    return laporanBaru;
  }

  Future<void> perbaruiStatusLaporan(
    String idLaporan,
    StatusPrioritasPengerukan statusBaru,
  ) async {
    await _periksaKondisiIo();
    final indeks = _daftarLaporan.indexWhere((item) => item.id == idLaporan);
    if (indeks == -1) {
      throw ArgumentError('Laporan dengan kode $idLaporan tidak ditemukan.');
    }
    _daftarLaporan[indeks] =
        _daftarLaporan[indeks].copyWith(statusPrioritas: statusBaru);
  }

  Future<List<JadwalGotongRoyong>> ambilJadwalGotongRoyong() async {
    await _periksaKondisiIo();
    final salinan = List<JadwalGotongRoyong>.from(_daftarJadwal);
    salinan.sort((a, b) {
      if (a.sudahTerlaksana != b.sudahTerlaksana) {
        return a.sudahTerlaksana ? 1 : -1;
      }
      return a.tanggalPelaksanaan.compareTo(b.tanggalPelaksanaan);
    });
    return salinan;
  }

  Future<JadwalGotongRoyong> tambahJadwalGotongRoyong({
    required String titikKumpul,
    required String wilayahRtRw,
    required DateTime tanggalPelaksanaan,
    required String rentangJam,
    required String koordinatorWarga,
    required String perlengkapanWajib,
  }) async {
    await _periksaKondisiIo();
    final nomor = (_daftarJadwal.length + 1).toString().padLeft(2, '0');
    final jadwal = JadwalGotongRoyong(
      id: 'JG-2026-$nomor',
      titikKumpul: titikKumpul.trim(),
      wilayahRtRw: wilayahRtRw.trim(),
      tanggalPelaksanaan: tanggalPelaksanaan,
      rentangJam: rentangJam.trim(),
      koordinatorWarga: koordinatorWarga.trim(),
      perlengkapanWajib: perlengkapanWajib.trim(),
    );
    _daftarJadwal.add(jadwal);
    return jadwal;
  }

  Future<void> ubahJadwalGotongRoyong(JadwalGotongRoyong jadwalBaru) async {
    await _periksaKondisiIo();
    final indeks = _daftarJadwal.indexWhere((j) => j.id == jadwalBaru.id);
    if (indeks == -1) {
      throw ArgumentError('Jadwal ${jadwalBaru.id} tidak ditemukan.');
    }
    _daftarJadwal[indeks] = jadwalBaru;
  }

  Future<void> hapusJadwalGotongRoyong(String idJadwal) async {
    await _periksaKondisiIo();
    _daftarJadwal.removeWhere((j) => j.id == idJadwal);
  }
}
