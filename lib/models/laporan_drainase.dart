enum StatusPrioritasPengerukan {
  daruratBanjir,
  perluPengerukan,
  pantauanRutin,
  selesaiDikeruk,
}

extension StatusPrioritasPengerukanLabel on StatusPrioritasPengerukan {
  String get label {
    switch (this) {
      case StatusPrioritasPengerukan.daruratBanjir:
        return 'Darurat Banjir';
      case StatusPrioritasPengerukan.perluPengerukan:
        return 'Perlu Pengerukan';
      case StatusPrioritasPengerukan.pantauanRutin:
        return 'Pantauan Rutin';
      case StatusPrioritasPengerukan.selesaiDikeruk:
        return 'Selesai Dikeruk';
    }
  }

  int get bobotUrutan {
    switch (this) {
      case StatusPrioritasPengerukan.daruratBanjir:
        return 0;
      case StatusPrioritasPengerukan.perluPengerukan:
        return 1;
      case StatusPrioritasPengerukan.pantauanRutin:
        return 2;
      case StatusPrioritasPengerukan.selesaiDikeruk:
        return 3;
    }
  }
}

class LaporanDrainase {
  final String id;
  final String alamatTitik;
  final String wilayahRtRw;
  final String kodeSaluranMentah;
  final String jenisSaluran;
  final int tinggiEndapanCm;
  final bool airMeluapKeJalan;
  final String deskripsiSumbatan;
  final String namaPelapor;
  final DateTime waktuLapor;
  final StatusPrioritasPengerukan statusPrioritas;

  const LaporanDrainase({
    required this.id,
    required this.alamatTitik,
    required this.wilayahRtRw,
    required this.kodeSaluranMentah,
    required this.jenisSaluran,
    required this.tinggiEndapanCm,
    required this.airMeluapKeJalan,
    required this.deskripsiSumbatan,
    required this.namaPelapor,
    required this.waktuLapor,
    required this.statusPrioritas,
  });

  LaporanDrainase copyWith({
    String? id,
    String? alamatTitik,
    String? wilayahRtRw,
    String? kodeSaluranMentah,
    String? jenisSaluran,
    int? tinggiEndapanCm,
    bool? airMeluapKeJalan,
    String? deskripsiSumbatan,
    String? namaPelapor,
    DateTime? waktuLapor,
    StatusPrioritasPengerukan? statusPrioritas,
  }) {
    return LaporanDrainase(
      id: id ?? this.id,
      alamatTitik: alamatTitik ?? this.alamatTitik,
      wilayahRtRw: wilayahRtRw ?? this.wilayahRtRw,
      kodeSaluranMentah: kodeSaluranMentah ?? this.kodeSaluranMentah,
      jenisSaluran: jenisSaluran ?? this.jenisSaluran,
      tinggiEndapanCm: tinggiEndapanCm ?? this.tinggiEndapanCm,
      airMeluapKeJalan: airMeluapKeJalan ?? this.airMeluapKeJalan,
      deskripsiSumbatan: deskripsiSumbatan ?? this.deskripsiSumbatan,
      namaPelapor: namaPelapor ?? this.namaPelapor,
      waktuLapor: waktuLapor ?? this.waktuLapor,
      statusPrioritas: statusPrioritas ?? this.statusPrioritas,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alamat_titik': alamatTitik,
      'wilayah_rt_rw': wilayahRtRw,
      'kode_saluran': kodeSaluranMentah,
      'jenis_saluran': jenisSaluran,
      'tinggi_endapan_cm': tinggiEndapanCm,
      'air_meluap': airMeluapKeJalan ? 1 : 0,
      'deskripsi_sumbatan': deskripsiSumbatan,
      'nama_pelapor': namaPelapor,
      'waktu_lapor': waktuLapor.toIso8601String(),
      'status_prioritas': statusPrioritas.name,
    };
  }
}
