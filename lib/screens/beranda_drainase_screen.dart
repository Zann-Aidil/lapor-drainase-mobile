import 'package:flutter/material.dart';
import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';
import 'package:lapor_drainase_mobile/screens/tambah_laporan_screen.dart';
import 'package:lapor_drainase_mobile/services/drainase_repository.dart';
import 'package:lapor_drainase_mobile/theme/app_theme.dart';
import 'package:lapor_drainase_mobile/widgets/kartu_laporan_widget.dart';

enum _StatusLayarLaporan { memuat, galat, siap }

class BerandaDrainaseScreen extends StatefulWidget {
  final DrainaseRepository repository;

  const BerandaDrainaseScreen({
    super.key,
    required this.repository,
  });

  @override
  State<BerandaDrainaseScreen> createState() => _BerandaDrainaseScreenState();
}

class _BerandaDrainaseScreenState extends State<BerandaDrainaseScreen> {
  _StatusLayarLaporan _statusLayar = _StatusLayarLaporan.memuat;
  List<LaporanDrainase> _semuaLaporan = const [];
  StatusPrioritasPengerukan? _filterPrioritas;
  String _pesanGalat = '';

  @override
  void initState() {
    super.initState();
    _muatDaftarLaporan();
  }

  Future<void> _muatDaftarLaporan() async {
    setState(() {
      _statusLayar = _StatusLayarLaporan.memuat;
      _pesanGalat = '';
    });
    try {
      final hasil = await widget.repository.ambilDaftarLaporan();
      if (!mounted) return;
      setState(() {
        _semuaLaporan = hasil;
        _statusLayar = _StatusLayarLaporan.siap;
      });
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        _pesanGalat = galat.toString();
        _statusLayar = _StatusLayarLaporan.galat;
      });
    }
  }

  Future<void> _bukaFormulirTambah() async {
    final tersimpan = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahLaporanScreen(repository: widget.repository),
      ),
    );
    if (tersimpan == true) {
      await _muatDaftarLaporan();
    }
  }

  Future<void> _ubahStatusTitik(
    LaporanDrainase laporan,
    StatusPrioritasPengerukan statusBaru,
  ) async {
    try {
      await widget.repository.perbaruiStatusLaporan(laporan.id, statusBaru);
      await _muatDaftarLaporan();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status ${laporan.id} diperbarui menjadi ${statusBaru.label}.',
          ),
        ),
      );
    } catch (galat) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.aksenDarurat,
          content: Text('Gagal memperbarui status laporan: $galat'),
        ),
      );
    }
  }

  List<LaporanDrainase> get _laporanTersaring {
    if (_filterPrioritas == null) {
      return _semuaLaporan;
    }
    return _semuaLaporan
        .where((item) => item.statusPrioritas == _filterPrioritas)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemantauan Saluran Warga'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.garisBatas),
        ),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: IconButton(
              onPressed: _muatDaftarLaporan,
              tooltip: 'Muat ulang daftar laporan saluran',
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: _bangunIsiUtama(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            onPressed: _bukaFormulirTambah,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Catat titik sumbatan baru'),
          ),
        ),
      ),
    );
  }

  Widget _bangunIsiUtama() {
    switch (_statusLayar) {
      case _StatusLayarLaporan.memuat:
        return Semantics(
          liveRegion: true,
          label: 'Sedang memuat daftar laporan saluran drainase',
          child: const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Memuat data laporan saluran dari penyimpanan lokal...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.tintaUtama,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

      case _StatusLayarLaporan.galat:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: AppTheme.aksenDarurat,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Data laporan gagal dibaca',
                            style: TextStyle(
                              color: AppTheme.tintaUtama,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Penyebab: $_pesanGalat',
                      style: const TextStyle(
                        color: AppTheme.tintaSekunder,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _muatDaftarLaporan,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba muat ulang data'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case _StatusLayarLaporan.siap:
        return _bangunDaftarSiap();
    }
  }

  Widget _bangunDaftarSiap() {
    final jumlahDarurat = _semuaLaporan
        .where(
          (l) => l.statusPrioritas == StatusPrioritasPengerukan.daruratBanjir,
        )
        .length;
    final jumlahPerluKeruk = _semuaLaporan
        .where(
          (l) => l.statusPrioritas == StatusPrioritasPengerukan.perluPengerukan,
        )
        .length;
    final daftarTampil = _laporanTersaring;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _bangunRingkasanLapangan(
          totalTitik: _semuaLaporan.length,
          jumlahDarurat: jumlahDarurat,
          jumlahPerluKeruk: jumlahPerluKeruk,
        ),
        const SizedBox(height: 14),
        _bangunBilahPenyaring(),
        const SizedBox(height: 14),
        if (daftarTampil.isEmpty)
          _bangunStatusKosong()
        else
          ...daftarTampil.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: KartuLaporanWidget(
                laporan: item,
                saatStatusDiubah: (statusBaru) =>
                    _ubahStatusTitik(item, statusBaru),
              ),
            ),
          ),
      ],
    );
  }

  Widget _bangunRingkasanLapangan({
    required int totalTitik,
    required int jumlahDarurat,
    required int jumlahPerluKeruk,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: jumlahDarurat > 0
            ? AppTheme.latarLencanaDarurat
            : AppTheme.latarLencanaAman,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: jumlahDarurat > 0 ? AppTheme.aksenDarurat : AppTheme.hijauPinus,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            jumlahDarurat > 0
                ? '$jumlahDarurat titik berstatus Darurat Banjir memerlukan pengerukan segera'
                : 'Tidak ada titik berstatus Darurat Banjir saat ini',
            style: TextStyle(
              color: jumlahDarurat > 0
                  ? AppTheme.teksLencanaDarurat
                  : AppTheme.teksLencanaAman,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Total tercatat: $totalTitik lokasi ($jumlahPerluKeruk titik antrean pengerukan terjadwal).',
            style: const TextStyle(
              color: AppTheme.tintaUtama,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bangunBilahPenyaring() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chipFilter(
            judul: 'Semua status',
            terpilih: _filterPrioritas == null,
            saatDitekan: () {
              setState(() {
                _filterPrioritas = null;
              });
            },
          ),
          ...StatusPrioritasPengerukan.values.map(
            (status) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _chipFilter(
                judul: status.label,
                terpilih: _filterPrioritas == status,
                saatDitekan: () {
                  setState(() {
                    _filterPrioritas = status;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipFilter({
    required String judul,
    required bool terpilih,
    required VoidCallback saatDitekan,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: ChoiceChip(
        label: Text(judul),
        selected: terpilih,
        onSelected: (_) => saatDitekan(),
        selectedColor: AppTheme.latarLencanaAman,
        backgroundColor: AppTheme.permukaanKartu,
        side: BorderSide(
          color: terpilih ? AppTheme.hijauPinus : AppTheme.garisBatas,
          width: terpilih ? 1.5 : 1,
        ),
        labelStyle: TextStyle(
          color: terpilih ? AppTheme.teksLencanaAman : AppTheme.tintaUtama,
          fontWeight: terpilih ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _bangunStatusKosong() {
    final karenaFilter = _semuaLaporan.isNotEmpty && _filterPrioritas != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              karenaFilter
                  ? 'Belum ada laporan dengan status ${_filterPrioritas!.label}'
                  : 'Belum ada titik sumbatan drainase yang dicatat',
              style: const TextStyle(
                color: AppTheme.tintaUtama,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              karenaFilter
                  ? 'Ubah penyaring untuk memeriksa titik saluran pada kategori prioritas lainnya.'
                  : 'Warga atau pengurus RT dapat menambahkan titik parit tersumbat melalui formulir pelaporan.',
              style: const TextStyle(
                color: AppTheme.tintaSekunder,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            if (karenaFilter)
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _filterPrioritas = null;
                  });
                },
                child: const Text('Tampilkan semua status laporan'),
              )
            else
              ElevatedButton(
                onPressed: _bukaFormulirTambah,
                child: const Text('Buat laporan pertama'),
              ),
          ],
        ),
      ),
    );
  }
}
