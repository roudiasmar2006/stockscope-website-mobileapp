import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static const List<String> supportedCountries = [
    'United States',
    'Germany',
    'United Kingdom',
    'France',
    'Japan',
    'Canada',
    'Switzerland',
    'Australia',
  ];

  List<String> get supportedCountriesList => supportedCountries;

  Future<String> getCountry() async {
    // Fully guarded so Google Play services errors never crash the app
    try {
      bool serviceEnabled = false;
      try {
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
      } catch (_) {
        return 'Germany';
      }
      if (!serviceEnabled) return 'Germany';

      LocationPermission permission;
      try {
        permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
      } catch (_) {
        return 'Germany';
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'Germany';
      }

      Position position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        ).timeout(const Duration(seconds: 8));
      } catch (_) {
        return 'Germany';
      }

      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        final detected = placemarks.first.country ?? 'Germany';
        if (supportedCountries.contains(detected)) return detected;
        return 'Germany';
      } catch (_) {
        return 'Germany';
      }
    } catch (_) {
      return 'Germany';
    }
  }
}

