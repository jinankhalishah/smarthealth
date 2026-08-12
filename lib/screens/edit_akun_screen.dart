import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditAkunScreen extends StatefulWidget {
  final Map<String, dynamic> profile;

  const EditAkunScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditAkunScreen> createState() => _EditAkunScreenState();
}

class _EditAkunScreenState extends State<EditAkunScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  late final TextEditingController _namaController;
  late final TextEditingController _noTelpController;
  late final TextEditingController _alamatController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController(
      text: widget.profile['nama'] ?? '',
    );

    _noTelpController = TextEditingController(
      text: widget.profile['no_telp'] ?? '',
    );

    _alamatController = TextEditingController(
      text: widget.profile['alamat'] ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noTelpController.dispose();
    _alamatController.dispose();

    super.dispose();
  }

  // ============================================================
  // SIMPAN PERUBAHAN
  // ============================================================

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();
    final noTelp = _noTelpController.text.trim();
    final alamat = _alamatController.text.trim();

    if (nama.isEmpty) {
      _showMessage('Nama harus diisi');
      return;
    }

    if (noTelp.isEmpty) {
      _showMessage('Nomor telepon harus diisi');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw Exception('User belum login');
      }

      await _supabase
          .from('profiles')
          .update({
            'nama': nama,
            'no_telp': noTelp,
            'alamat': alamat,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);

      if (!mounted) return;

      _showMessage('Profil berhasil diperbarui');

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal memperbarui profil: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // PESAN
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // ==================================================
            // NAMA
            // ==================================================

            TextField(
              controller: _namaController,
              enabled: !_isLoading,
              decoration: InputDecoration(
                labelText: 'Nama Lengkap',
                hintText: 'Masukkan nama lengkap',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ==================================================
            // NOMOR TELEPON
            // ==================================================

            TextField(
              controller: _noTelpController,
              enabled: !_isLoading,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Nomor Telepon',
                hintText: 'Masukkan nomor telepon',
                prefixIcon: const Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ==================================================
            // ALAMAT
            // ==================================================

            TextField(
              controller: _alamatController,
              enabled: !_isLoading,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alamat',
                hintText: 'Masukkan alamat',
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 35),
                  child: Icon(Icons.location_on),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ==================================================
            // TOMBOL SIMPAN
            // ==================================================

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _simpan,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isLoading
                      ? 'Menyimpan...'
                      : 'Simpan Perubahan',
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}