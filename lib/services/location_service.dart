import 'package:geolocator/geolocator.dart';

class LocationService {
  // Mengecek layanan lokasi pada perangkat aktif
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Meminta permission lokasi kepada pengguna.
  static Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  // Mengambil lokasi pengguna saat ini
  static Future<Position?> getCurrentLocation() async {
    try {
      // Cek apakah GPS/lokasi perangkat aktif.
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        return null;
      }

      // Cek permission.
      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return null;
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Ambil lokasi
      Position position =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      return position;
    } catch (e) {
      print('Error mengambil lokasi: $e');
      return null;
    }
  }
}

