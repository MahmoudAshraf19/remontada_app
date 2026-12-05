import 'package:geolocator/geolocator.dart';

/// Unified permission status across platform capabilities.
enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
}

/// Abstraction for runtime permission checks and requests.
abstract interface class PermissionService {
  Future<AppPermissionStatus> checkLocationPermission();
  Future<AppPermissionStatus> requestLocationPermission();
  Future<bool> openSystemSettings();
}

/// [PermissionService] implementation delegating location permissions to [Geolocator].
class AppPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> checkLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<AppPermissionStatus> requestLocationPermission() async {
    final permission = await Geolocator.requestPermission();
    return _mapPermission(permission);
  }

  @override
  Future<bool> openSystemSettings() => Geolocator.openAppSettings();

  AppPermissionStatus _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse =>
        AppPermissionStatus.granted,
      LocationPermission.deniedForever => AppPermissionStatus.permanentlyDenied,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine =>
        AppPermissionStatus.denied,
    };
  }
}
