class JadwalGotongRoyong {
  final String id;
  final String titikKumpul;
  final String wilayahRtRw;
  final DateTime tanggalPelaksanaan;
  final String rentangJam;
  final String koordinatorWarga;
  final String perlengkapanWajib;
  final bool sudahTerlaksana;

  const JadwalGotongRoyong({
    required this.id,
    required this.titikKumpul,
    required this.wilayahRtRw,
    required this.tanggalPelaksanaan,
    required this.rentangJam,
    required this.koordinatorWarga,
    required this.perlengkapanWajib,
    this.sudahTerlaksana = false,
  });

  JadwalGotongRoyong copyWith({
    String? id,
    String? titikKumpul,
    String? wilayahRtRw,
    DateTime? tanggalPelaksanaan,
    String? rentangJam,
    String? koordinatorWarga,
    String? perlengkapanWajib,
    bool? sudahTerlaksana,
  }) {
    return JadwalGotongRoyong(
      id: id ?? this.id,
      titikKumpul: titikKumpul ?? this.titikKumpul,
      wilayahRtRw: wilayahRtRw ?? this.wilayahRtRw,
      tanggalPelaksanaan: tanggalPelaksanaan ?? this.tanggalPelaksanaan,
      rentangJam: rentangJam ?? this.rentangJam,
      koordinatorWarga: koordinatorWarga ?? this.koordinatorWarga,
      perlengkapanWajib: perlengkapanWajib ?? this.perlengkapanWajib,
      sudahTerlaksana: sudahTerlaksana ?? this.sudahTerlaksana,
    );
  }

  factory JadwalGotongRoyong.fromMap(Map<String, dynamic> map) {
    return JadwalGotongRoyong(
      id: map['id'] as String,
      titikKumpul: map['titik_kumpul'] as String,
      wilayahRtRw: map['wilayah_rt_rw'] as String,
      tanggalPelaksanaan: DateTime.parse(map['tanggal_pelaksanaan'] as String),
      rentangJam: map['rentang_jam'] as String,
      koordinatorWarga: map['koordinator_warga'] as String,
      perlengkapanWajib: map['perlengkapan_wajib'] as String,
      sudahTerlaksana: (map['sudah_terlaksana'] ?? 0) == 1 ||
          map['sudah_terlaksana'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titik_kumpul': titikKumpul,
      'wilayah_rt_rw': wilayahRtRw,
      'tanggal_pelaksanaan': tanggalPelaksanaan.toIso8601String(),
      'rentang_jam': rentangJam,
      'koordinator_warga': koordinatorWarga,
      'perlengkapan_wajib': perlengkapanWajib,
      'sudah_terlaksana': sudahTerlaksana ? 1 : 0,
    };
  }
}
