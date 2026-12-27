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
  Future<DevicePosition?> getCurrentPosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!_isAllowed(permission)) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      return _toDomain(
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(timeLimit: _gpsLimit),
        ),
      );
    } on Object {
      return null; // The contract: any problem means "no position".
    }
  }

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
