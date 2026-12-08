import 'package:flutter/material.dart';
import 'package:lapor_drainase_mobile/models/laporan_drainase.dart';
import 'package:lapor_drainase_mobile/services/drainase_repository.dart';
import 'package:lapor_drainase_mobile/theme/app_theme.dart';
import 'package:lapor_drainase_mobile/utils/pola_kode_saluran.dart';

class TambahLaporanScreen extends StatefulWidget {
  final DrainaseRepository repository;

  const TambahLaporanScreen({
    super.key,
    required this.repository,
  });

  @override
  State<TambahLaporanScreen> createState() => _TambahLaporanScreenState();
}

class _TambahLaporanScreenState extends State<TambahLaporanScreen> {
  final _kunciForm = GlobalKey<FormState>();
  final _alamatCtrl = TextEditingController();
  final _wilayahCtrl = TextEditingController();
  final _tinggiEndapanCtrl = TextEditingController(text: '20');
  final _namaPelaporCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();

  String _kodeKategori = 'PR';
  String _kodeHierarki = 'SEK';
  int _skalaSumbatan = 2;
  bool _airMeluap = false;
  bool _sedangMenyimpan = false;

  @override
  void dispose() {
    _alamatCtrl.dispose();
    _wilayahCtrl.dispose();
    _tinggiEndapanCtrl.dispose();
    _namaPelaporCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  HasilTerjemahanSaluran _hitungPratinjau() {
    final tinggi = int.tryParse(_tinggiEndapanCtrl.text.trim()) ?? 0;
    final kode = PolaKodeSaluran.bentukKodeSaluran(
      kodeKategori: _kodeKategori,
      kodeHierarki: _kodeHierarki,
      skalaSumbatan: _skalaSumbatan,
    );
    return PolaKodeSaluran.terjemahkanKode(
      kodeMentah: kode,
      tinggiEndapanCm: tinggi,
      airMeluapKeJalan: _airMeluap,
    );
  }

  Future<void> _simpanLaporan() async {
    if (!_kunciForm.currentState!.validate()) {
      return;
    }
    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final tinggi = int.parse(_tinggiEndapanCtrl.text.trim());
      await widget.repository.tambahLaporanBaru(
        alamatTitik: _alamatCtrl.text,
        wilayahRtRw: _wilayahCtrl.text,
        kodeKategori: _kodeKategori,
        kodeHierarki: _kodeHierarki,
        skalaSumbatan: _skalaSumbatan,
        tinggiEndapanCm: tinggi,
        airMeluapKeJalan: _airMeluap,
        deskripsiSumbatan: _deskripsiCtrl.text,
        namaPelapor: _namaPelaporCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        _sedangMenyimpan = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.aksenDarurat,
          content: Text('Gagal menyimpan laporan saluran: $galat'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pratinjau = _hitungPratinjau();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catat Titik Sumbatan'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.garisBatas),
        ),
      ),
      body: Form(
        key: _kunciForm,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            TextFormField(
              controller: _alamatCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Alamat atau patokan lokasi parit',
                hintText: 'Contoh: Jl. Kolam Ujung depan Gg. Melati',
              ),
              validator: (nilai) {
                if (nilai == null || nilai.trim().length < 5) {
                  return 'Masukkan alamat lokasi minimal 5 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _wilayahCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Wilayah RT / RW dan kelurahan',
                hintText: 'Contoh: RT 03 / RW 02 Kel. Kenangan Baru',
              ),
              validator: (nilai) {
                if (nilai == null || nilai.trim().isEmpty) {
                  return 'Wilayah RT/RW wajib diisi untuk pembagian petugas.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _kodeKategori,
              decoration: const InputDecoration(
                labelText: 'Jenis konstruksi saluran',
              ),
              items: const [
                DropdownMenuItem(value: 'DR', child: Text('Drainase jalan')),
                DropdownMenuItem(value: 'PR', child: Text('Parit lingkungan')),
                DropdownMenuItem(value: 'SL', child: Text('Gorong-gorong')),
              ],
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() {
                    _kodeKategori = nilai;
                  });
                }
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _kodeHierarki,
              decoration: const InputDecoration(
                labelText: 'Tingkat penampang aliran',
              ),
              items: const [
                DropdownMenuItem(value: 'PRM', child: Text('Primer (induk)')),
                DropdownMenuItem(
                  value: 'SEK',
                  child: Text('Sekunder (penghubung jalan)'),
                ),
                DropdownMenuItem(
                  value: 'TER',
                  child: Text('Tersier (depan rumah warga)'),
                ),
              ],
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() {
                    _kodeHierarki = nilai;
                  });
                }
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: _skalaSumbatan,
              decoration: const InputDecoration(
                labelText: 'Tingkat penutupan penampang',
              ),
              items: const [
                DropdownMenuItem(
                  value: 1,
                  child: Text('S1: Endapan ringan di dasar parit'),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text('S2: Separuh penampang tertutup sedimen'),
                ),
                DropdownMenuItem(
                  value: 3,
                  child: Text('S3: Aliran mampet penuh'),
                ),
              ],
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() {
                    _skalaSumbatan = nilai;
                  });
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _tinggiEndapanCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Perkiraan tinggi endapan lumpur (cm)',
                hintText: 'Contoh: 25',
              ),
              onChanged: (_) => setState(() {}),
              validator: (nilai) {
                final angka = int.tryParse((nilai ?? '').trim());
                if (angka == null || angka < 0 || angka > 250) {
                  return 'Masukkan angka tinggi endapan antara 0 sampai 250 cm.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: SwitchListTile(
                  title: const Text(
                    'Air meluap ke badan jalan saat hujan turun',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.tintaUtama,
                    ),
                  ),
                  value: _airMeluap,
                  activeColor: AppTheme.hijauPinus,
                  onChanged: (nilai) {
                    setState(() {
                      _airMeluap = nilai;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _namaPelaporCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama pelapor dan peran warga',
                hintText: 'Contoh: Dedi Kurniawan (Warga RT 03)',
              ),
              validator: (nilai) {
                if (nilai == null || nilai.trim().length < 3) {
                  return 'Masukkan nama pelapor minimal 3 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _deskripsiCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Rincian material penyumbat',
                hintText:
                    'Tuliskan jenis material seperti pasir, plastik, atau patahan beton penutup.',
              ),
              validator: (nilai) {
                if (nilai == null || nilai.trim().length < 10) {
                  return 'Jelaskan kondisi sumbatan minimal 10 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.latarLencanaAman,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.hijauPinus, width: 1),
              ),
              child: Text(
                'Hasil pemetaan otomatis: kode ${pratinjau.kodeTernormalisasi} (${pratinjau.jenisSaluran}), prioritas awal ${pratinjau.statusPrioritas.label}.',
                style: const TextStyle(
                  color: AppTheme.teksLencanaAman,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _sedangMenyimpan ? null : _simpanLaporan,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                _sedangMenyimpan
                    ? 'Menyimpan laporan...'
                    : 'Simpan laporan saluran',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
