import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';

class HasilTerjemahanSaluran {
  final String kodeTernormalisasi;
  final String jenisSaluran;
  final int skalaSumbatan;
  final StatusPrioritasPengerukan statusPrioritas;

  const HasilTerjemahanSaluran({
    required this.kodeTernormalisasi,
    required this.jenisSaluran,
    required this.skalaSumbatan,
    required this.statusPrioritas,
  });
}

class PolaKodeSaluran {
  // Format kode database: <KATEGORI 2 HURUF>-<HIERARKI 3 HURUF>-S<0..3>, contoh PR-SEK-S2.
  static final RegExp _polaKode =
      RegExp(r'^([A-Z]{2})[-_]([A-Z]{3})[-_]S([0-3])$');

  static const Map<String, String> _petaKategori = {
    'DR': 'Drainase Jalan',
    'PR': 'Parit Lingkungan',
    'SL': 'Gorong-Gorong',
  };

  static const Map<String, String> _petaHierarki = {
    'PRM': 'Primer',
    'SEK': 'Sekunder',
    'TER': 'Tersier',
  };

  static HasilTerjemahanSaluran terjemahkanKode({
    required String kodeMentah,
    required int tinggiEndapanCm,
    required bool airMeluapKeJalan,
  }) {
    final bersih = kodeMentah.trim().toUpperCase();
    final cocok = _polaKode.firstMatch(bersih);

    String jenisSaluran = 'Saluran Lingkungan Umum';
    int skala = 1;
    String kodeNormal = bersih.isEmpty ? 'PR-TER-S1' : bersih;

    if (cocok != null) {
      final kodeKat = cocok.group(1)!;
      final kodeHier = cocok.group(2)!;
      skala = int.parse(cocok.group(3)!);
      final namaKat = _petaKategori[kodeKat] ?? 'Saluran Lingkungan';
      final namaHier = _petaHierarki[kodeHier] ?? 'Umum';
      jenisSaluran = '$namaKat $namaHier';
      kodeNormal = '$kodeKat-$kodeHier-S$skala';
    }

    final status = _hitungPrioritas(
      skalaSumbatan: skala,
      tinggiEndapanCm: tinggiEndapanCm,
      airMeluapKeJalan: airMeluapKeJalan,
    );

    return HasilTerjemahanSaluran(
      kodeTernormalisasi: kodeNormal,
      jenisSaluran: jenisSaluran,
      skalaSumbatan: skala,
      statusPrioritas: status,
    );
  }

  static StatusPrioritasPengerukan _hitungPrioritas({
    required int skalaSumbatan,
    required int tinggiEndapanCm,
    required bool airMeluapKeJalan,
  }) {
    // Skala S0 menandakan pengerukan lapangan sudah diverifikasi selesai tanpa luapan baru.
    if (skalaSumbatan == 0 && !airMeluapKeJalan && tinggiEndapanCm < 10) {
      return StatusPrioritasPengerukan.selesaiDikeruk;
    }
    if (airMeluapKeJalan || skalaSumbatan >= 3 || tinggiEndapanCm >= 35) {
      return StatusPrioritasPengerukan.daruratBanjir;
    }
    if (skalaSumbatan == 2 || tinggiEndapanCm >= 20) {
      return StatusPrioritasPengerukan.perluPengerukan;
    }
    return StatusPrioritasPengerukan.pantauanRutin;
  }

  static String bentukKodeSaluran({
    required String kodeKategori,
    required String kodeHierarki,
    required int skalaSumbatan,
  }) {
    final kat = _petaKategori.containsKey(kodeKategori) ? kodeKategori : 'PR';
    final hier = _petaHierarki.containsKey(kodeHierarki) ? kodeHierarki : 'SEK';
    final skala = skalaSumbatan.clamp(0, 3);
    return '$kat-$hier-S$skala';
  }

  static LaporanDrainase terjemahkanBarisDatabase(Map<String, dynamic> baris) {
    final tinggi = (baris['tinggi_endapan_cm'] as num?)?.toInt() ?? 0;
    final nilaiLuap = baris['air_meluap'];
    final meluap = nilaiLuap == 1 || nilaiLuap == true || nilaiLuap == '1';
    final kodeMentah = (baris['kode_saluran'] as String?) ?? 'PR-SEK-S1';

    final hasil = terjemahkanKode(
      kodeMentah: kodeMentah,
      tinggiEndapanCm: tinggi,
      airMeluapKeJalan: meluap,
    );

    return LaporanDrainase(
      id: baris['id'] as String,
      alamatTitik: baris['alamat_titik'] as String,
      wilayahRtRw: baris['wilayah_rt_rw'] as String,
      kodeSaluranMentah: hasil.kodeTernormalisasi,
      jenisSaluran: hasil.jenisSaluran,
      tinggiEndapanCm: tinggi,
      airMeluapKeJalan: meluap,
      deskripsiSumbatan: baris['deskripsi_sumbatan'] as String,
      namaPelapor: baris['nama_pelapor'] as String,
      waktuLapor: DateTime.parse(baris['waktu_lapor'] as String),
      statusPrioritas: hasil.statusPrioritas,
    );
  }
}
