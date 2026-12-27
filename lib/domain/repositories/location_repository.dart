import 'package:nhap/domain/models/coordinates.dart';

/// Why there is no fresh position. Each needs a different way out.
enum LocationProblem {
  /// Location is switched off for the whole phone.
  turnedOff,

  /// The person refused just now. Asking again can still work.
  refused,

  /// The phone no longer lets the app ask. Only its settings can change that.
  blocked,

  /// Allowed and switched on, but GPS gave no answer in time.
  notFound,
}

/// A fresh position, or the reason there is none.
typedef LocationResult = ({DevicePosition? position, LocationProblem? problem});

/// The phone's position. No method throws, and none needs internet.
abstract interface class LocationRepository {
  /// The last position the phone saved, or null if there is none or location
  /// is not allowed. Answers quickly and never asks for permission.
  Future<DevicePosition?> getLastKnownPosition();

  /// A fresh position, asking for permission if needed.
  Future<LocationResult> getCurrentPosition();

  /// Opens the phone settings page that can fix [problem].
  Future<void> openSettings(LocationProblem problem);
}
