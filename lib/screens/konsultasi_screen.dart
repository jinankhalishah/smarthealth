import 'package:flutter/material.dart';

import '../services/supabase_service.dart';
import 'riwayat_konsultasi_screen.dart';

class KonsultasiScreen extends StatefulWidget {
  const KonsultasiScreen({super.key});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  // ============================================================
  // CONTROLLER
  // ============================================================

  final TextEditingController _keluhanController =
      TextEditingController();

  // ============================================================
  // DATA USER
  // ============================================================

  String _nama = '';
  String _noTelp = '';

  // ============================================================
  // DATA DOKTER
  // ============================================================

  List<Map<String, dynamic>> _daftarDokter = [];

  int? _dokterTerpilih;

  // ============================================================
  // LOADING
  // ============================================================

  bool _isLoadingProfile = true;
  bool _isLoadingDokter = true;
  bool _isLoadingKirim = false;

  @override
  void initState() {
    super.initState();

    _loadData();
  }

  @override
  void dispose() {
    _keluhanController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOAD DATA PROFILE + DOKTER
  // ============================================================

  Future<void> _loadData() async {
    await Future.wait([
      _loadProfile(),
      _loadDokter(),
    ]);
  }

  // ============================================================
  // MENGAMBIL PROFILE USER
  // ============================================================

  Future<void> _loadProfile() async {
    try {
      final profile = await SupabaseService.getProfile();

      if (!mounted) return;

      setState(() {
        _nama = profile['nama']?.toString() ?? '';
        _noTelp = profile['no_telp']?.toString() ?? '';
        _isLoadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingProfile = false;
      });

      _showMessage(
        'Gagal mengambil data akun: $e',
      );
    }
  }

  // ============================================================
  // MENGAMBIL DATA DOKTER
  // ============================================================

  Future<void> _loadDokter() async {
    try {
      final dokter = await SupabaseService.getDokter();

      if (!mounted) return;

      setState(() {
        _daftarDokter = dokter;
        _isLoadingDokter = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingDokter = false;
      });

      _showMessage(
        'Gagal mengambil data dokter: $e',
      );
    }
  }

  // ============================================================
  // KIRIM KONSULTASI
  // ============================================================

  Future<void> _kirimKonsultasi() async {
    final keluhan = _keluhanController.text.trim();

    // ----------------------------------------------------------
    // VALIDASI PROFILE
    // ----------------------------------------------------------

    if (_nama.isEmpty) {
      _showMessage(
        'Nama akun tidak ditemukan',
      );
      return;
    }

    if (_noTelp.isEmpty) {
      _showMessage(
        'Nomor telepon akun tidak ditemukan',
      );
      return;
    }

    // ----------------------------------------------------------
    // VALIDASI DOKTER
    // ----------------------------------------------------------

    if (_dokterTerpilih == null) {
      _showMessage(
        'Silakan pilih dokter',
      );
      return;
    }

    // ----------------------------------------------------------
    // VALIDASI KELUHAN
    // ----------------------------------------------------------

    if (keluhan.isEmpty) {
      _showMessage(
        'Keluhan harus diisi',
      );
      return;
    }

    // ----------------------------------------------------------
    // LOADING
    // ----------------------------------------------------------

    setState(() {
      _isLoadingKirim = true;
    });

    try {
      // --------------------------------------------------------
      // SIMPAN KONSULTASI
      // --------------------------------------------------------

      await SupabaseService.tambahKonsultasi(
        dokterId: _dokterTerpilih!,
        keluhan: keluhan,
      );

      if (!mounted) return;

      setState(() {
        _isLoadingKirim = false;
      });

      // --------------------------------------------------------
      // PINDAH KE RIWAYAT
      // --------------------------------------------------------

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const RiwayatKonsultasiScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingKirim = false;
      });

      _showMessage(
        'Gagal mengirim konsultasi: $e',
      );
    }
  }

  // ============================================================
  // SNACKBAR
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        title: const Text(
          'Konsultasi',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: _isLoadingProfile || _isLoadingDokter
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  // ==================================================
                  // JUDUL
                  // ==================================================

                  const Text(
                    'Konsultasi Kesehatan',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Sampaikan keluhan kesehatan Anda '
                    'kepada dokter.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ==================================================
                  // INFORMASI PASIEN
                  // ==================================================

                  const Text(
                    'Informasi Pasien',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        // ------------------------------------------
                        // NAMA
                        // ------------------------------------------

                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  Colors.blue.shade50,
                              child: const Icon(
                                Icons.person,
                                color: Colors.blue,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Nama Lengkap',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    _nama,
                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        // ------------------------------------------
                        // NOMOR TELEPON
                        // ------------------------------------------

                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  Colors.green.shade50,
                              child: const Icon(
                                Icons.phone,
                                color: Colors.green,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Nomor Telepon',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    _noTelp,
                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ==================================================
                  // PILIH DOKTER
                  // ==================================================

                  const Text(
                    'Pilih Dokter',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<int>(
                    initialValue: _dokterTerpilih,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: 'Pilih dokter',
                      prefixIcon: const Icon(
                        Icons.medical_services,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    items: _daftarDokter.map((dokter) {
                      final id = dokter['id'] is int
                          ? dokter['id'] as int
                          : int.parse(
                              dokter['id'].toString(),
                            );

                      return DropdownMenuItem<int>(
                        value: id,
                        child: Text(
                          '${dokter['nama']} - '
                          '${dokter['spesialisasi']}',
                          overflow:
                              TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _dokterTerpilih = value;
                      });
                    },
                  ),

                  const SizedBox(height: 25),

                  // ==================================================
                  // KELUHAN
                  // ==================================================

                  const Text(
                    'Keluhan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: _keluhanController,
                    maxLines: 6,
                    textInputAction:
                        TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText:
                          'Tuliskan keluhan kesehatan Anda...',
                      alignLabelWithHint: true,
                      prefixIcon: const Padding(
                        padding:
                            EdgeInsets.only(bottom: 80),
                        child: Icon(
                          Icons.edit_note,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ==================================================
                  // TOMBOL KIRIM
                  // ==================================================

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingKirim
                          ? null
                          : _kirimKonsultasi,
                      icon: _isLoadingKirim
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send,
                            ),
                      label: Text(
                        _isLoadingKirim
                            ? 'Mengirim...'
                            : 'Kirim Konsultasi',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ==================================================
                  // TOMBOL RIWAYAT
                  // ==================================================

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RiwayatKonsultasiScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.history,
                      ),
                      label: const Text(
                        'Lihat Riwayat Konsultasi',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}