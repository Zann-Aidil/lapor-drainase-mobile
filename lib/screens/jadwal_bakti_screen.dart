import 'package:flutter/material.dart';
import 'package:lapor_drainase_mobile/models/jadwal_gotong_royong.dart';
import 'package:lapor_drainase_mobile/services/drainase_repository.dart';
import 'package:lapor_drainase_mobile/theme/app_theme.dart';

enum _StatusLayarJadwal { memuat, galat, siap }

class JadwalBaktiScreen extends StatefulWidget {
  final DrainaseRepository repository;

  const JadwalBaktiScreen({
    super.key,
    required this.repository,
  });

  @override
  State<JadwalBaktiScreen> createState() => _JadwalBaktiScreenState();
}

class _JadwalBaktiScreenState extends State<JadwalBaktiScreen> {
  _StatusLayarJadwal _statusLayar = _StatusLayarJadwal.memuat;
  List<JadwalGotongRoyong> _daftarJadwal = const [];
  String _pesanGalat = '';

  @override
  void initState() {
    super.initState();
    _muatJadwal();
  }

  Future<void> _muatJadwal() async {
    setState(() {
      _statusLayar = _StatusLayarJadwal.memuat;
      _pesanGalat = '';
    });
    try {
      final daftar = await widget.repository.ambilJadwalGotongRoyong();
      if (!mounted) return;
      setState(() {
        _daftarJadwal = daftar;
        _statusLayar = _StatusLayarJadwal.siap;
      });
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        _pesanGalat = galat.toString();
        _statusLayar = _StatusLayarJadwal.galat;
      });
    }
  }

  String _formatTanggal(DateTime tgl) {
    final hari = tgl.day.toString().padLeft(2, '0');
    final bulan = tgl.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${tgl.year}';
  }

  Future<void> _ubahStatusSelesai(
    JadwalGotongRoyong jadwal,
    bool nilaiBaru,
  ) async {
    try {
      await widget.repository.ubahJadwalGotongRoyong(
        jadwal.copyWith(sudahTerlaksana: nilaiBaru),
      );
      await _muatJadwal();
    } catch (galat) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.aksenDarurat,
          content: Text('Gagal mengubah status jadwal: $galat'),
        ),
      );
    }
  }

  Future<void> _hapusJadwal(JadwalGotongRoyong jadwal) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal kerja bakti?'),
        content: Text(
          'Jadwal di ${jadwal.titikKumpul} (${jadwal.wilayahRtRw}) akan dihapus dari daftar warga.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.aksenDarurat,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus jadwal'),
          ),
        ],
      ),
    );
    if (setuju == true) {
      await widget.repository.hapusJadwalGotongRoyong(jadwal.id);
      await _muatJadwal();
    }
  }

  Future<void> _bukaDialogFormulir({JadwalGotongRoyong? jadwalAwal}) async {
    final kunciForm = GlobalKey<FormState>();
    final titikCtrl =
        TextEditingController(text: jadwalAwal?.titikKumpul ?? '');
    final wilayahCtrl =
        TextEditingController(text: jadwalAwal?.wilayahRtRw ?? '');
    final jamCtrl = TextEditingController(
      text: jadwalAwal?.rentangJam ?? '07.30 s.d. 10.30 WIB',
    );
    final koordinatorCtrl =
        TextEditingController(text: jadwalAwal?.koordinatorWarga ?? '');
    final alatCtrl =
        TextEditingController(text: jadwalAwal?.perlengkapanWajib ?? '');
    DateTime tanggalTerpilih = jadwalAwal?.tanggalPelaksanaan ??
        DateTime.now().add(const Duration(days: 3));

    final disimpan = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctxDialog, ubahStateDialog) {
            return AlertDialog(
              title: Text(
                jadwalAwal == null
                    ? 'Tambah jadwal gotong royong'
                    : 'Ubah jadwal gotong royong',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: kunciForm,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titikCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Titik kumpul warga',
                          hintText: 'Contoh: Pos Ronda RT 04',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Titik kumpul wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: wilayahCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Wilayah RT / RW',
                          hintText: 'Contoh: RT 04 / RW 02',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Wilayah RT/RW wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final hasilTgl = await showDatePicker(
                            context: ctxDialog,
                            initialDate: tanggalTerpilih,
                            firstDate: DateTime(2025),
                            lastDate: DateTime(2030),
                          );
                          if (hasilTgl != null) {
                            ubahStateDialog(() {
                              tanggalTerpilih = hasilTgl;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Tanggal: ${_formatTanggal(tanggalTerpilih)}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: jamCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Rentang jam kerja bakti',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Jam pelaksanaan wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: koordinatorCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Koordinator lapangan',
                          hintText: 'Contoh: Ketua RT 04',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama koordinator wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: alatCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Perlengkapan yang dibawa',
                          hintText: 'Contoh: Cangkul, sekop pasir, karung goni',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Daftar perlengkapan wajib diisi.'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctxDialog).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!kunciForm.currentState!.validate()) {
                      return;
                    }
                    if (jadwalAwal == null) {
                      await widget.repository.tambahJadwalGotongRoyong(
                        titikKumpul: titikCtrl.text,
                        wilayahRtRw: wilayahCtrl.text,
                        tanggalPelaksanaan: tanggalTerpilih,
                        rentangJam: jamCtrl.text,
                        koordinatorWarga: koordinatorCtrl.text,
                        perlengkapanWajib: alatCtrl.text,
                      );
                    } else {
                      await widget.repository.ubahJadwalGotongRoyong(
                        jadwalAwal.copyWith(
                          titikKumpul: titikCtrl.text.trim(),
                          wilayahRtRw: wilayahCtrl.text.trim(),
                          tanggalPelaksanaan: tanggalTerpilih,
                          rentangJam: jamCtrl.text.trim(),
                          koordinatorWarga: koordinatorCtrl.text.trim(),
                          perlengkapanWajib: alatCtrl.text.trim(),
                        ),
                      );
                    }
                    if (!ctxDialog.mounted) return;
                    Navigator.of(ctxDialog).pop(true);
                  },
                  child: const Text('Simpan jadwal'),
                ),
              ],
            );
          },
        );
      },
    );

    if (disimpan == true) {
      await _muatJadwal();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Gotong Royong'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.garisBatas),
        ),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: IconButton(
              onPressed: _muatJadwal,
              tooltip: 'Muat ulang jadwal kerja bakti',
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: _bangunIsiJadwal(),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            onPressed: () => _bukaDialogFormulir(),
            icon: const Icon(Icons.event_available_outlined),
            label: const Text('Tambah jadwal gotong royong'),
          ),
        ),
      ),
    );
  }

  Widget _bangunIsiJadwal() {
    switch (_statusLayar) {
      case _StatusLayarJadwal.memuat:
        return Semantics(
          liveRegion: true,
          label: 'Sedang memuat jadwal gotong royong',
          child: const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Memuat daftar jadwal kerja bakti RT dan RW...',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );

      case _StatusLayarJadwal.galat:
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
                    const Text(
                      'Gagal memuat jadwal gotong royong',
                      style: TextStyle(
                        color: AppTheme.tintaUtama,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Penyebab: $_pesanGalat',
                      style: const TextStyle(color: AppTheme.tintaSekunder),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _muatJadwal,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba muat ulang jadwal'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case _StatusLayarJadwal.siap:
        if (_daftarJadwal.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Belum ada jadwal kerja bakti akhir pekan',
                        style: TextStyle(
                          color: AppTheme.tintaUtama,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pengurus RT/RW dapat membuat jadwal pembersihan parit bersama warga beserta daftar alat yang perlu disiapkan.',
                        style: TextStyle(
                          color: AppTheme.tintaSekunder,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => _bukaDialogFormulir(),
                        child: const Text('Susun jadwal pertama'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _daftarJadwal.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, indeks) {
            final item = _daftarJadwal[indeks];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.titikKumpul,
                                style: const TextStyle(
                                  color: AppTheme.tintaUtama,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.wilayahRtRw} | ${_formatTanggal(item.tanggalPelaksanaan)} (${item.rentangJam})',
                                style: const TextStyle(
                                  color: AppTheme.tintaSekunder,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item.sudahTerlaksana
                                ? AppTheme.latarLencanaAman
                                : const Color(0xFFE8ECE9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: item.sudahTerlaksana
                                  ? AppTheme.hijauPinus
                                  : AppTheme.garisBatas,
                            ),
                          ),
                          child: Text(
                            item.sudahTerlaksana
                                ? 'Terlaksana'
                                : 'Terjadwal',
                            style: TextStyle(
                              color: item.sudahTerlaksana
                                  ? AppTheme.teksLencanaAman
                                  : AppTheme.tintaUtama,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Koordinator: ${item.koordinatorWarga}',
                      style: const TextStyle(
                        color: AppTheme.tintaUtama,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Perlengkapan: ${item.perlengkapanWajib}',
                      style: const TextStyle(
                        color: AppTheme.tintaSekunder,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const Divider(height: 18, color: Color(0xFFD5DDD8)),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _ubahStatusSelesai(
                            item,
                            !item.sudahTerlaksana,
                          ),
                          icon: Icon(
                            item.sudahTerlaksana
                                ? Icons.undo_rounded
                                : Icons.check_rounded,
                            size: 18,
                          ),
                          label: Text(
                            item.sudahTerlaksana
                                ? 'Tandai belum selesai'
                                : 'Tandai terlaksana',
                          ),
                        ),
                        ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          child: IconButton(
                            onPressed: () =>
                                _bukaDialogFormulir(jadwalAwal: item),
                            tooltip: 'Ubah rincian jadwal ${item.titikKumpul}',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppTheme.hijauPinus,
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          child: IconButton(
                            onPressed: () => _hapusJadwal(item),
                            tooltip: 'Hapus jadwal ${item.titikKumpul}',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppTheme.aksenDarurat,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
    }
  }
}
