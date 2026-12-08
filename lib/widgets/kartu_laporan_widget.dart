import 'package:flutter/material.dart';
import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';
import 'package:lapor_drainase_mobile/theme/app_theme.dart';

class KartuLaporanWidget extends StatelessWidget {
  final LaporanDrainase laporan;
  final ValueChanged<StatusPrioritasPengerukan> saatStatusDiubah;

  const KartuLaporanWidget({
    super.key,
    required this.laporan,
    required this.saatStatusDiubah,
  });

  String _formatTanggalPendek(DateTime waktu) {
    final hari = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${waktu.year}';
  }

  _GayaLencana _ambilGayaPrioritas(StatusPrioritasPengerukan status) {
    switch (status) {
      case StatusPrioritasPengerukan.daruratBanjir:
        return const _GayaLencana(
          latar: AppTheme.latarLencanaDarurat,
          teks: AppTheme.teksLencanaDarurat,
          garis: AppTheme.aksenDarurat,
          ikon: Icons.warning_amber_rounded,
        );
      case StatusPrioritasPengerukan.perluPengerukan:
        return const _GayaLencana(
          latar: Color(0xFFF3EFE2),
          teks: Color(0xFF4F3D08),
          garis: Color(0xFF6B5514),
          ikon: Icons.construction_rounded,
        );
      case StatusPrioritasPengerukan.pantauanRutin:
        return const _GayaLencana(
          latar: Color(0xFFE8ECE9),
          teks: AppTheme.tintaUtama,
          garis: AppTheme.garisBatas,
          ikon: Icons.visibility_outlined,
        );
      case StatusPrioritasPengerukan.selesaiDikeruk:
        return const _GayaLencana(
          latar: AppTheme.latarLencanaAman,
          teks: AppTheme.teksLencanaAman,
          garis: AppTheme.hijauPinus,
          ikon: Icons.check_circle_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gaya = _ambilGayaPrioritas(laporan.statusPrioritas);

    return Semantics(
      container: true,
      label:
          'Laporan ${laporan.alamatTitik}, status ${laporan.statusPrioritas.label}, tinggi endapan ${laporan.tinggiEndapanCm} sentimeter.',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: gaya.latar,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: gaya.garis, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(gaya.ikon, size: 16, color: gaya.teks),
                        const SizedBox(width: 6),
                        Text(
                          laporan.statusPrioritas.label,
                          style: TextStyle(
                            color: gaya.teks,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${laporan.kodeSaluranMentah} (${laporan.jenisSaluran})',
                    style: const TextStyle(
                      color: AppTheme.tintaSekunder,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                laporan.alamatTitik,
                style: const TextStyle(
                  color: AppTheme.tintaUtama,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                laporan.wilayahRtRw,
                style: const TextStyle(
                  color: AppTheme.tintaSekunder,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                laporan.deskripsiSumbatan,
                style: const TextStyle(
                  color: AppTheme.tintaUtama,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    'Endapan: ${laporan.tinggiEndapanCm} cm',
                    style: const TextStyle(
                      color: AppTheme.tintaUtama,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    laporan.airMeluapKeJalan
                        ? 'Kondisi: Meluap ke badan jalan'
                        : 'Kondisi: Belum meluap ke jalan',
                    style: const TextStyle(
                      color: AppTheme.tintaSekunder,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Pelapor: ${laporan.namaPelapor} (${_formatTanggalPendek(laporan.waktuLapor)})',
                    style: const TextStyle(
                      color: AppTheme.tintaSekunder,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Divider(height: 20, color: Color(0xFFD5DDD8)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kode: ${laporan.id}',
                    style: const TextStyle(
                      color: AppTheme.tintaSekunder,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  PopupMenuButton<StatusPrioritasPengerukan>(
                    tooltip: 'Ubah status penanganan petugas untuk ${laporan.id}',
                    onSelected: saatStatusDiubah,
                    itemBuilder: (context) {
                      return StatusPrioritasPengerukan.values.map((opsi) {
                        return PopupMenuItem<StatusPrioritasPengerukan>(
                          value: opsi,
                          height: 48,
                          child: Text(opsi.label),
                        );
                      }).toList();
                    },
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.garisBatas,
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              size: 18,
                              color: AppTheme.hijauPinus,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Perbarui status',
                              style: TextStyle(
                                color: AppTheme.hijauPinus,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GayaLencana {
  final Color latar;
  final Color teks;
  final Color garis;
  final IconData ikon;

  const _GayaLencana({
    required this.latar,
    required this.teks,
    required this.garis,
    required this.ikon,
  });
}
