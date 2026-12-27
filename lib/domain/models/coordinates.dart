/// A point on the map, in degrees.
class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is Coordinates &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Where the phone was, and when. Kept in memory only: never saved or sent.
class DevicePosition {
  const DevicePosition({required this.coordinates, required this.recordedAt});

  final Coordinates coordinates;
  final DateTime recordedAt;
}
