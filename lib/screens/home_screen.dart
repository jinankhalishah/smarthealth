import 'package:flutter/material.dart';
import 'akun_screen.dart';
import 'dokter_screen.dart';
import 'konsultasi_screen.dart';
import 'qr_scanner_screen.dart';
import 'peta_screen.dart'; // Tambahkan import PetaScreen

class HomeScreen extends StatelessWidget {
  final String nama;

  const HomeScreen({super.key, required this.nama});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // ==========================================================
      // APP BAR
      // ==========================================================
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title: const Text(
          'SmartHealth',
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),

        actions: [
          // ====================================================
          // TOMBOL SCAN QR
          // ====================================================
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Scan QR',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QrScannerScreen(),
                  ),
                );
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.qr_code_scanner,
                  color: Colors.green.shade700,
                  size: 26,
                ),
              ),
            ),
          ),

          // ====================================================
          // TOMBOL PROFIL
          // ====================================================
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Profil',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AkunScreen()),
                );
              },
              icon: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.person, color: Colors.blue),
              ),
            ),
          ),
        ],
      ),

      // ==========================================================
      // BODY
      // ==========================================================
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====================================================
            // SAPAAN
            // ====================================================
            Text(
              'Halo, $nama 👋',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            const Text(
              'Selamat datang di SmartHealth',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),

            const SizedBox(height: 25),

            // ====================================================
            // JUDUL MENU
            // ====================================================
            const Text(
              'Layanan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            // ====================================================
            // GRID 2 x 2
            // ====================================================
            GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                mainAxisExtent: 160,
              ),
              children: [
                // ==================================================
                // DOKTER
                // ==================================================
                _MenuCard(
                  icon: Icons.medical_services,
                  title: 'Dokter',
                  subtitle: 'Daftar dokter',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DokterScreen(),
                      ),
                    );
                  },
                ),

                // ==================================================
                // JADWAL
                // ==================================================
                _MenuCard(
                  icon: Icons.calendar_month,
                  title: 'Jadwal',
                  subtitle: 'Jadwal dokter',
                  onTap: () {
                    _showComingSoon(context, 'Halaman Jadwal');
                  },
                ),

                // ==================================================
                // KONSULTASI
                // ==================================================
                _MenuCard(
                  icon: Icons.chat,
                  title: 'Konsultasi',
                  subtitle: 'Konsultasi dokter',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const KonsultasiScreen(),
                      ),
                    );
                  },
                ),

                // ==================================================
                // PETA
                // ==================================================
                _MenuCard(
                  icon: Icons.location_on,
                  title: 'Peta',
                  subtitle: 'Lokasi puskesmas',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PetaScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // ====================================================
            // INFORMASI
            // ====================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.blue, size: 30),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Gunakan layanan SmartHealth untuk '
                      'mendapatkan informasi dokter dan '
                      'melakukan konsultasi kesehatan.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HALAMAN SEMENTARA
  // ============================================================

  void _showComingSoon(BuildContext context, String halaman) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$halaman sedang kita buat.'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ==================================================================
// WIDGET CARD MENU
// ==================================================================

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ==================================================
              // ICON
              // ==================================================
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: Colors.blue),
              ),

              const SizedBox(height: 12),

              // ==================================================
              // TITLE
              // ==================================================
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              // ==================================================
              // SUBTITLE
              // ==================================================
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
