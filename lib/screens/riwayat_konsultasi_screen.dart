import 'package:flutter/material.dart';

import '../services/supabase_service.dart';

class RiwayatKonsultasiScreen extends StatelessWidget {
  const RiwayatKonsultasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      appBar: AppBar(
        title: const Text('Riwayat Konsultasi'),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: const RiwayatKonsultasiBody(),
    );
  }
}

class RiwayatKonsultasiBody extends StatefulWidget {
  const RiwayatKonsultasiBody({super.key});

  @override
  State<RiwayatKonsultasiBody> createState() => _RiwayatKonsultasiBodyState();
}

class _RiwayatKonsultasiBodyState extends State<RiwayatKonsultasiBody> {
  List<Map<String, dynamic>> _riwayat = [];

  bool _isLoading = true;

  int? _idProses;

  @override
  void initState() {
    super.initState();

    _loadRiwayat();
  }

  // ============================================================
  // LOAD RIWAYAT
  // ============================================================

  Future<void> _loadRiwayat() async {
    try {
      final data = await SupabaseService.getRiwayatKonsultasi();

      if (!mounted) return;

      setState(() {
        _riwayat = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengambil riwayat: $e')));
    }
  }

  // ============================================================
  // STATUS COLOR
  // ============================================================

  Color _statusColor(String status) {
    switch (status) {
      case 'Selesai':
        return Colors.green;

      case 'Diproses':
        return Colors.blue;

      case 'Dibatalkan':
        return Colors.red;

      case 'Menunggu':
      default:
        return Colors.orange;
    }
  }

  // ============================================================
  // FORMAT TANGGAL
  // ============================================================

  String _formatTanggal(dynamic tanggal) {
    if (tanggal == null) {
      return '-';
    }

    final date = DateTime.tryParse(tanggal.toString());

    if (date == null) {
      return tanggal.toString();
    }

    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  // ============================================================
  // BATALKAN (HAPUS) KONSULTASI
  // ============================================================

  Future<void> _hapus(Map<String, dynamic> konsultasi) async {
    final id = konsultasi['id'];
    if (id == null) return;

    final int idInt = id is int ? id : int.parse(id.toString());

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Konsultasi'),
        content: const Text(
          'Konsultasi akan dibatalkan dan dihapus. '
          'Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    setState(() => _idProses = idInt);

    try {
      await SupabaseService.hapusKonsultasi(idInt);

      if (!mounted) return;

      setState(() => _idProses = null);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Konsultasi dibatalkan')));

      _loadRiwayat();
    } catch (e) {
      if (!mounted) return;

      setState(() => _idProses = null);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus konsultasi: $e')));
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadRiwayat,
            child: _riwayat.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                      ),
                      const Icon(Icons.history, size: 80, color: Colors.grey),
                      const SizedBox(height: 15),
                      const Center(
                        child: Text(
                          'Belum ada riwayat konsultasi',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Center(
                        child: Text(
                          'Konsultasi yang Anda lakukan '
                          'akan muncul di sini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _riwayat.length,
                    itemBuilder: (context, index) {
                      final konsultasi = _riwayat[index];

                      final int idKonsultasi = konsultasi['id'] is int
                          ? konsultasi['id'] as int
                          : int.parse(konsultasi['id'].toString());

                      final dokter = konsultasi['dokter'];

                      final namaDokter = dokter is Map
                          ? dokter['nama']?.toString() ?? 'Dokter'
                          : 'Dokter';

                      final spesialisasi = dokter is Map
                          ? dokter['spesialisasi']?.toString() ?? ''
                          : '';

                      final status =
                          konsultasi['status']?.toString() ?? 'Menunggu';

                      final keluhan = konsultasi['keluhan']?.toString() ?? '';

                      final tanggal = _formatTanggal(konsultasi['tanggal']);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ==================================
                            // DOKTER
                            // ==================================
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: Colors.blue.shade50,
                                  child: const Icon(
                                    Icons.medical_services,
                                    color: Colors.blue,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        namaDokter,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 3),

                                      Text(
                                        spesialisasi,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // ==============================
                                // STATUS
                                // ==============================
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(
                                      status,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: _statusColor(status),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            const Divider(),

                            const SizedBox(height: 12),

                            // ==================================
                            // KELUHAN
                            // ==================================
                            const Text(
                              'Keluhan',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              keluhan,
                              style: const TextStyle(fontSize: 15, height: 1.4),
                            ),

                            const SizedBox(height: 15),

                            // ==================================
                            // TANGGAL
                            // ==================================
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Colors.grey,
                                ),

                                const SizedBox(width: 7),

                                Text(
                                  tanggal,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // ==================================
                            // AKSI (BATALKAN)
                            // ==================================
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: _idProses == idKonsultasi
                                      ? null
                                      : () => _hapus(konsultasi),
                                  icon: _idProses == idKonsultasi
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.cancel, size: 18),
                                  label: const Text('Batalkan'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          );
  }
}
