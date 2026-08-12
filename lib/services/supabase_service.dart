import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseClient client = Supabase.instance.client;

  // ============================================================
  // MENGAMBIL USER YANG SEDANG LOGIN
  // ============================================================

  static User? get currentUser {
    return client.auth.currentUser;
  }

  // ============================================================
  // MENGAMBIL DATA PROFILE USER
  // ============================================================

  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final user = client.auth.currentUser;

      if (user == null) {
        throw Exception('User belum login');
      }

      final response = await client
          .from('profiles')
          .select('id, nama, no_telp, alamat')
          .eq('id', user.id)
          .maybeSingle(); 

      if (response == null) {
        throw Exception('Data profile tidak ditemukan');
      }

      print('DATA PROFILE: $response');

      return Map<String, dynamic>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL PROFILE: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL DAFTAR DOKTER
  // ============================================================

  static Future<List<Map<String, dynamic>>> getDokter() async {
    try {
      final response = await client
          .from('dokter')
          .select(
            'id, puskesmas_id, nama, spesialisasi, jadwal, foto, sip, alamat',
          )
          .order('nama');

      print('DATA DOKTER: $response');
      print('JUMLAH DOKTER: ${response.length}');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL DOKTER: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL DETAIL DOKTER BERDASARKAN ID (TAMBAHAN)
  // ============================================================

  static Future<Map<String, dynamic>?> getDokterById(String id) async {
    try {
      final response = await client
          .from('dokter')
          .select(
            'id, puskesmas_id, nama, spesialisasi, jadwal, foto, sip, alamat',
          )
          .eq('id', id)
          .maybeSingle();

      print('DATA DOKTER BY ID: $response');

      if (response == null) {
        return null;
      }

      return Map<String, dynamic>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL DETAIL DOKTER: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL DOKTER BERDASARKAN PUSKESMAS (OPSIONAL)
  // ============================================================

  static Future<List<Map<String, dynamic>>> getDokterByPuskesmas(
    String puskesmasId,
  ) async {
    try {
      final response = await client
          .from('dokter')
          .select(
            'id, puskesmas_id, nama, spesialisasi, jadwal, foto, sip, alamat',
          )
          .eq('puskesmas_id', puskesmasId)
          .order('nama');

      print('DATA DOKTER BY PUSKESMAS: $response');
      print('JUMLAH DOKTER: ${response.length}');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL DOKTER BY PUSKESMAS: $e');
      rethrow;
    }
  }

  // ============================================================
  // URL FOTO DOKTER
  // ============================================================

  static String getFotoDokterUrl(String? foto) {
    if (foto == null || foto.isEmpty) {
      return '';
    }

    // Kalau database sudah menyimpan URL lengkap
    if (foto.startsWith('http')) {
      return foto;
    }

    // Kalau database hanya menyimpan nama file
    return client.storage.from('foto-dokter').getPublicUrl(foto);
  }

  // ============================================================
  // MENYIMPAN DATA KONSULTASI
  // ============================================================

  static Future<void> tambahKonsultasi({
    required int dokterId,
    required String keluhan,
  }) async {
    try {
      final user = client.auth.currentUser;

      if (user == null) {
        throw Exception('User belum login');
      }

      // Ambil profile user
      final profile = await getProfile();

      final tanggal = DateTime.now().toIso8601String().substring(0, 10);

      await client.from('konsultasi').insert({
        'user_id': user.id,
        'dokter_id': dokterId,
        'nama_pasien': profile['nama'],
        'no_telp': profile['no_telp'],
        'keluhan': keluhan,
        'tanggal': tanggal,
        'status': 'Menunggu',
      });

      print('Konsultasi berhasil disimpan');
    } catch (e) {
      print('ERROR MENYIMPAN KONSULTASI: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL RIWAYAT KONSULTASI USER
  // ============================================================

  static Future<List<Map<String, dynamic>>> getRiwayatKonsultasi() async {
    try {
      final user = client.auth.currentUser;

      if (user == null) {
        throw Exception('User belum login');
      }

      final response = await client
          .from('konsultasi')
          .select('''
            id,
            user_id,
            dokter_id,
            nama_pasien,
            no_telp,
            keluhan,
            tanggal,
            status,
            dokter (
              id,
              nama,
              spesialisasi,
              jadwal,
              foto
            )
          ''')
          .eq('user_id', user.id)
          .order('tanggal', ascending: false);

      print('RIWAYAT KONSULTASI: $response');
      print('JUMLAH RIWAYAT: ${response.length}');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL RIWAYAT: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGHAPUS KONSULTASI
  // ============================================================

  static Future<void> hapusKonsultasi(int id) async {
    try {
      await client.from('konsultasi').delete().eq('id', id);

      print('Konsultasi $id dihapus');
    } catch (e) {
      print('ERROR MENGHAPUS KONSULTASI: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL DAFTAR PUSKESMAS
  // ============================================================

  static Future<List<Map<String, dynamic>>> getPuskesmas() async {
    try {
      final response = await client
          .from('puskesmas')
          .select('id, nama, alamat, no_telp, latitude, longitude')
          .order('nama');

      print('DATA PUSKESMAS: $response');
      print('JUMLAH PUSKESMAS: ${response.length}');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('ERROR MENGAMBIL PUSKESMAS: $e');
      rethrow;
    }
  }

  // ============================================================
  // MENGAMBIL PUSKESMAS BERDASARKAN ID
  // ============================================================

  static Future<Map<String, dynamic>?> getPuskesmasById(int id) async {
    try {
      final response = await client
          .from('puskesmas')
          .select(
            'id, nama, alamat, no_telp, latitude, longitude, foto, jam_operasional',
          )
          .eq('id', id)
          .maybeSingle();

      print('DATA PUSKESMAS BY ID: $response');
      return response;
    } catch (e) {
      print('ERROR MENGAMBIL PUSKESMAS BY ID: $e');
      rethrow;
    }
  }
}
