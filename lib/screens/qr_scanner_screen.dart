import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/supabase_service.dart';
import 'detail_dokter_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================================
  // PROSES HASIL SCAN QR
  // ============================================================

  Future<void> _handleQrCode(String qrData) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      // Parse ID dari QR data
      // Format QR: myapp://dokter/detail?id=xxx
      // Atau langsung berupa URL Supabase
      
      String? dokterId;
      
      // Cek apakah QR berisi URL Supabase
      if (qrData.contains('supabase.co/rest/v1/dokter')) {
        // Extract ID dari URL
        final uri = Uri.parse(qrData);
        final idParam = uri.queryParameters['id'];
        if (idParam != null && idParam.startsWith('eq.')) {
          dokterId = idParam.replaceFirst('eq.', '');
        }
      } else if (qrData.contains('myapp://dokter/detail')) {
        // Format custom app scheme
        final uri = Uri.parse(qrData);
        dokterId = uri.queryParameters['id'];
      } else if (qrData.contains('dokter_id=')) {
        // Format sederhana
        final start = qrData.indexOf('dokter_id=');
        if (start != -1) {
          final end = qrData.indexOf('&', start);
          if (end != -1) {
            dokterId = qrData.substring(start + 10, end);
          } else {
            dokterId = qrData.substring(start + 10);
          }
        }
      } else {
        // Jika QR hanya berisi ID
        dokterId = qrData.trim();
      }

      if (dokterId == null || dokterId.isEmpty) {
        _showError('Format QR tidak valid');
        return;
      }

      // Ambil data dokter dari Supabase
      final dokter = await SupabaseService.getDokterById(dokterId);

      if (!mounted) return;

      if (dokter == null) {
        _showError('Data dokter tidak ditemukan');
        return;
      }

      // Berhenti scan
      await _controller.stop();

      // Navigasi ke detail dokter
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DetailDokterScreen(
              dokter: dokter,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showError('Gagal memuat data dokter: $e');
      }
    } finally {
      _isProcessing = false;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      
      appBar: AppBar(
        title: const Text(
          'Scan QR Code',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: () {
              _controller.toggleTorch();
            },
            icon: const Icon(Icons.flash_on),
          ),
          IconButton(
            onPressed: () {
              _controller.switchCamera();
            },
            icon: const Icon(Icons.cameraswitch),
          ),
        ],
      ),
      
      body: Stack(
        children: [
          // Camera
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                final String? data = barcode.rawValue;
                if (data != null && !_isProcessing) {
                  _handleQrCode(data);
                  break;
                }
              }
            },
          ),
          
          // QR Scan Overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white.withOpacity(0.8),
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Corner markers
                  Positioned(
                    top: -2,
                    left: -2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                          left: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                          right: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    left: -2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                          left: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                          right: BorderSide(
                            color: Colors.blue.shade400,
                            width: 5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Info text di bawah
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const Icon(
                  Icons.qr_code_scanner,
                  size: 40,
                  color: Colors.white70,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Arahkan kamera ke QR Code',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'atau ketuk untuk memilih gambar',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: () {
                    _showImagePickerDialog();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.image, size: 20),
                  label: const Text('Pilih dari Galeri'),
                ),
              ],
            ),
          ),
          
          // Loading indicator
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.white,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Memproses...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // PILIH GAMBAR DARI GALERI (OPSIONAL)
  // ============================================================

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Gambar'),
          content: const Text(
            'Fitur ini membutuhkan package image_picker. '
            'Untuk saat ini, silakan scan QR langsung dengan kamera.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}