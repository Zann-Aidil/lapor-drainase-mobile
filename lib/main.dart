import 'package:flutter/material.dart';
import 'package:lapor_drainase_mobile/screens/beranda_drainase_screen.dart';
import 'package:lapor_drainase_mobile/screens/jadwal_bakti_screen.dart';
import 'package:lapor_drainase_mobile/services/drainase_repository.dart';
import 'package:lapor_drainase_mobile/theme/app_theme.dart';

void main() {
  final repository = DrainaseRepository();
  runApp(LaporDrainaseApp(repository: repository));
}

class LaporDrainaseApp extends StatelessWidget {
  final DrainaseRepository repository;

  const LaporDrainaseApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lapor Drainase Warga',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.bangunTemaTerang(),
      home: KerangkaNavigasiUtama(repository: repository),
    );
  }
}

class KerangkaNavigasiUtama extends StatefulWidget {
  final DrainaseRepository repository;

  const KerangkaNavigasiUtama({
    super.key,
    required this.repository,
  });

  @override
  State<KerangkaNavigasiUtama> createState() => _KerangkaNavigasiUtamaState();
}

class _KerangkaNavigasiUtamaState extends State<KerangkaNavigasiUtama> {
  int _indeksTabAktif = 0;

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      BerandaDrainaseScreen(repository: widget.repository),
      JadwalBaktiScreen(repository: widget.repository),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indeksTabAktif,
        children: halaman,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.garisBatas, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _indeksTabAktif,
          onDestinationSelected: (indeksBaru) {
            setState(() {
              _indeksTabAktif = indeksBaru;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.water_damage_outlined),
              selectedIcon: Icon(Icons.water_damage_rounded),
              label: 'Laporan Saluran',
              tooltip: 'Daftar titik sumbatan saluran drainase',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              selectedIcon: Icon(Icons.event_note_rounded),
              label: 'Jadwal Bakti',
              tooltip: 'Jadwal gotong royong akhir pekan RT dan RW',
            ),
          ],
        ),
      ),
    );
  }
}
