import 'dart:convert';

import 'package:http/http.dart' as http;

// Turns a map position (latitude/longitude) into a readable address,
// e.g. "Rue de Marseille, Tunis". This is called "reverse geocoding".
//
// It uses Nominatim, OpenStreetMap's free address service. Its rules ask
// apps to identify themselves (User-Agent) and to not send many requests,
// which is fine for us: one request each time a customer confirms a pin.
class GeocodingService {
  static Future<String> addressFor(double lat, double lng) async {
    try {
      final url = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '$lat',
        'lon': '$lng',
        'zoom': '18', // street level
      });
      final response = await http.get(url, headers: {
        'User-Agent': 'QuickDelivery/1.0 (com.internship.delivery_app)',
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final fullName = data['display_name'] as String?;
        if (fullName != null && fullName.isNotEmpty) {
          // The full name is long ("street, district, city, region,
          // postcode, country"), so keep only the first 3 parts.
          return fullName.split(', ').take(3).join(', ');
        }
      }
    } catch (_) {
      // No internet, timeout... -> use the coordinates below.
    }
    // Fallback: show the coordinates themselves.
    return 'Pinned location (${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)})';
  }
}
