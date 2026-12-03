import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'app_settings.dart';

class LocationService {
  static const fallback =
      LatLng(12.9716, 77.5946); // Bengaluru, used only if GPS is unavailable.
  static Future<LatLng> current() async {
    if (!AppSettings.instance.gpsEnabled) return fallback;
    if (!await Geolocator.isLocationServiceEnabled()) return fallback;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return fallback;
    }
    try {
      final p = await Geolocator.getCurrentPosition();
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      return fallback;
    }
  }
}
