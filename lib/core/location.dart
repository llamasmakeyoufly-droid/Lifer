import 'package:geolocator/geolocator.dart';

/// A position from the phone: degrees, and how far off it may be in metres.
typedef Fix = ({double latitude, double longitude, double? accuracy});

/// Why there is no position: location is off, or Lifer may not use it.
class LocationUnavailable implements Exception {
  const new(this.message);

  /// A sentence to show, such as "Location services are turned off."
  final String message;

  @override
  String toString() => message;
}

/// Where the phone is. Tests swap in a fake.
abstract interface class Locator {
  /// The current position, asking for permission first if need be. Throws
  /// [LocationUnavailable] when location is off or refused, and other
  /// errors when no fix arrives.
  Future<Fix> current();
}

/// The phone's own location service.
class DeviceLocator implements Locator {
  const new();

  @override
  Future<Fix> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationUnavailable('Location services are turned off.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable('Lifer has no permission to use your location.');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return (
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
    );
  }
}
