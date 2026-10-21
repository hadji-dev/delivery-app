import 'package:geolocator/geolocator.dart';

// Small wrapper around the geolocator package (phone GPS).
class LocationService {
  // Make sure GPS is on and we have permission.
  // Returns an error message, or null if everything is OK.
  static Future<String?> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return 'Please turn on Location (GPS) on your phone.';
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return 'Location permission was denied.';
    }
    if (permission == LocationPermission.deniedForever) {
      return 'Location permission is blocked. Enable it in the app settings.';
    }
    return null;
  }

  // Current position once, or null if not available.
  static Future<Position?> currentPosition() async {
    if (await ensurePermission() != null) return null;
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  // A stream of positions. A new one is emitted every time the phone
  // moves at least 10 meters.
  static Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }
}
