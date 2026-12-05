import 'package:geolocator/geolocator.dart';

/// Coordinates result returned by [LocationService].
class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Abstraction for device geolocation operations.
abstract interface class LocationService {
  Future<bool> isLocationServiceEnabled();
  Future<GeoPoint?> getCurrentPosition();
}

/// [LocationService] implementation backed by `geolocator`.
class GeolocatorLocationService implements LocationService {
  @override
  Future<bool> isLocationServiceEnabled() =>
      Geolocator.isLocationServiceEnabled();

  @override
  Future<GeoPoint?> getCurrentPosition() async {
    final enabled = await isLocationServiceEnabled();
    if (!enabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return GeoPoint(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
