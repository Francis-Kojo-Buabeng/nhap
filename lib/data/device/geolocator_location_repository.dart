import 'package:geolocator/geolocator.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/repositories/location_repository.dart';

class GeolocatorLocationRepository implements LocationRepository {
  const GeolocatorLocationRepository();

  /// A cold GPS start with no internet can take minutes. After this, the last
  /// known position or a district is more useful than waiting.
  static const _gpsLimit = Duration(seconds: 15);

  @override
  Future<DevicePosition?> getLastKnownPosition() async {
    try {
      if (!_isAllowed(await Geolocator.checkPermission())) return null;
      final position = await Geolocator.getLastKnownPosition();
      return position == null ? null : _toDomain(position);
    } on Object {
      return null; // The contract: any problem means "no position".
    }
  }

  @override
  Future<LocationResult> getCurrentPosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return _failed(LocationProblem.blocked);
      }
      if (!_isAllowed(permission)) return _failed(LocationProblem.refused);
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _failed(LocationProblem.turnedOff);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _gpsLimit),
      );
      return (position: _toDomain(position), problem: null);
    } on LocationServiceDisabledException {
      return _failed(LocationProblem.turnedOff);
    } on Object {
      return _failed(LocationProblem.notFound);
    }
  }

  @override
  Future<void> openSettings(LocationProblem problem) async {
    try {
      if (problem == LocationProblem.turnedOff) {
        await Geolocator.openLocationSettings();
      } else {
        await Geolocator.openAppSettings();
      }
    } on Object {
      // The person can still open the settings by hand, or choose a district.
    }
  }

  LocationResult _failed(LocationProblem problem) =>
      (position: null, problem: problem);

  bool _isAllowed(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  DevicePosition _toDomain(Position position) => DevicePosition(
    coordinates: Coordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    ),
    recordedAt: position.timestamp,
  );
}
