class Puskesmas {
  final int id;
  final String name;  // Ganti nama menjadi name
  final String alamat;
  final String noTelp;
  final double latitude;
  final double longitude;

  Puskesmas({
    required this.id,
    required this.name,  // Ganti nama menjadi name
    required this.alamat,
    required this.noTelp,
    required this.latitude,
    required this.longitude,
  });

  factory Puskesmas.fromJson(Map<String, dynamic> json) {
    return Puskesmas(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',  // Ganti nama menjadi name
      alamat: json['alamat']?.toString() ?? '',
      noTelp: json['no_telp']?.toString() ?? '-',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
    );
  }
}