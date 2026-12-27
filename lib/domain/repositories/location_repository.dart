import 'package:nhap/domain/models/coordinates.dart';

/// The phone's position. Neither method throws, and neither needs internet.
abstract interface class LocationRepository {
  /// The last position the phone saved, or null if there is none or location
  /// is not allowed. Answers quickly and never asks for permission.
  Future<DevicePosition?> getLastKnownPosition();

  /// A fresh position, asking for permission if needed.
  ///
  /// Null if the person refuses, location is off, or GPS is too slow.
  Future<DevicePosition?> getCurrentPosition();
}
