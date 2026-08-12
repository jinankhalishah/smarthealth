import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  // Menggunakan OpenStreetMap Routing Machine (OSRM)
  static const String _baseUrl = 'https://router.project-osrm.org/route/v1/driving';
  
  static const String _altUrl = 'https://routing.openstreetmap.de/routed-car/route/v1/driving';

  static Future<List<LatLng>?> getRoute({
    required LatLng start,
    required LatLng end,
  }) async {
    try {
      // Format: longitude,latitude
      final url =
          '$_baseUrl/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=full&geometries=geojson';
      
      print('🛣️ REQUEST ROUTE: $url');
      
      final response = await http.get(Uri.parse(url));
      
      print('📡 RESPONSE STATUS: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📋 ROUTE DATA: ${data.keys}');
        
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final geometry = route['geometry'];
          
          if (geometry != null && geometry['coordinates'] != null) {
            final coordinates = geometry['coordinates'] as List;
            
            // Konversi ke LatLng (OSRM returns [longitude, latitude])
            final routePoints = coordinates.map((coord) {
              return LatLng(
                coord[1].toDouble(), // latitude
                coord[0].toDouble(), // longitude
              );
            }).toList();
            
            print('✅ RUTE DITEMUKAN: ${routePoints.length} titik');
            return routePoints;
          }
        }
      }
      
      print('❌ RUTE TIDAK DITEMUKAN');
      return null;
    } catch (e) {
      print('❌ ERROR GET ROUTE: $e');
      return null;
    }
  }
}