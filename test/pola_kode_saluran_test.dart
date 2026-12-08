import 'package:flutter_test/flutter_test.dart';
import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';
import 'package:lapor_drainase_mobile/services/drainase_repository.dart';
import 'package:lapor_drainase_mobile/utils/pola_kode_saluran.dart';

void main() {
  group('PolaKodeSaluran', () {
    test('menerjemahkan kode sumbatan S3 dan air meluap menjadi Darurat Banjir', () {
      final hasil = PolaKodeSaluran.terjemahkanKode(
        kodeMentah: 'dr-prm-s3',
        tinggiEndapanCm: 40,
        airMeluapKeJalan: true,
      );

      expect(hasil.kodeTernormalisasi, 'DR-PRM-S3');
      expect(hasil.jenisSaluran, 'Drainase Jalan Primer');
      expect(hasil.skalaSumbatan, 3);
      expect(hasil.statusPrioritas, StatusPrioritasPengerukan.daruratBanjir);
    });

    test('menerjemahkan pemisah garis bawah pada kode parit sekunder S2', () {
      final hasil = PolaKodeSaluran.terjemahkanKode(
        kodeMentah: 'PR_SEK_S2',
        tinggiEndapanCm: 22,
        airMeluapKeJalan: false,
      );

      expect(hasil.kodeTernormalisasi, 'PR-SEK-S2');
      expect(hasil.jenisSaluran, 'Parit Lingkungan Sekunder');
      expect(hasil.statusPrioritas, StatusPrioritasPengerukan.perluPengerukan);
    });

    test('menetapkan Selesai Dikeruk untuk kode S0 dengan endapan rendah', () {
      final hasil = PolaKodeSaluran.terjemahkanKode(
        kodeMentah: 'SL-TER-S0',
        tinggiEndapanCm: 4,
        airMeluapKeJalan: false,
      );

      expect(hasil.jenisSaluran, 'Gorong-Gorong Tersier');
      expect(hasil.statusPrioritas, StatusPrioritasPengerukan.selesaiDikeruk);
    });

    test('menaikkan prioritas ke Darurat Banjir bila endapan mencapai 35 cm meski kode S1', () {
      final hasil = PolaKodeSaluran.terjemahkanKode(
        kodeMentah: 'PR-TER-S1',
        tinggiEndapanCm: 36,
        airMeluapKeJalan: false,
      );

      expect(hasil.statusPrioritas, StatusPrioritasPengerukan.daruratBanjir);
    });

    test('menerjemahkan baris map database mentah menjadi objek LaporanDrainase', () {
      final laporan = PolaKodeSaluran.terjemahkanBarisDatabase({
        'id': 'LP-UJI-01',
        'alamat_titik': 'Jl. Willem Iskandar Simpang Unimed',
        'wilayah_rt_rw': 'RT 01 / RW 03',
        'kode_saluran': 'pr-sek-s1',
        'tinggi_endapan_cm': 12,
        'air_meluap': 0,
        'deskripsi_sumbatan': 'Endapan daun kering tipis di tepi saluran.',
        'nama_pelapor': 'Fauzan Aidil',
        'waktu_lapor': '2026-12-01T09:00:00',
      });

      expect(laporan.kodeSaluranMentah, 'PR-SEK-S1');
      expect(laporan.jenisSaluran, 'Parit Lingkungan Sekunder');
      expect(laporan.statusPrioritas, StatusPrioritasPengerukan.pantauanRutin);
    });
  });

  group('DrainaseRepository', () {
    test('mendukung penambahan laporan serta melempar galat saat penyimpanan gagal', () async {
      final repo = DrainaseRepository(
        jedaSimulasiIo: Duration.zero,
        muatDataSampelAwal: false,
      );

      expect(await repo.ambilDaftarLaporan(), isEmpty);

      final baru = await repo.tambahLaporanBaru(
        alamatTitik: 'Gg. Melati No. 8',
        wilayahRtRw: 'RT 05 / RW 02',
        kodeKategori: 'PR',
        kodeHierarki: 'TER',
        skalaSumbatan: 2,
        tinggiEndapanCm: 25,
        airMeluapKeJalan: false,
        deskripsiSumbatan: 'Pasir bangunan menumpuk menutup separuh parit.',
        namaPelapor: 'Ahmad Fauzi',
      );

      expect(baru.statusPrioritas, StatusPrioritasPengerukan.perluPengerukan);
      expect((await repo.ambilDaftarLaporan()).length, 1);

      repo.simulasikanGalatPenyimpanan = true;
      expect(() => repo.ambilDaftarLaporan(), throwsStateError);
    });
  });
}
