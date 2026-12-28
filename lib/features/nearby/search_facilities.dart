import 'package:nhap/domain/models/facility.dart';

/// Whether every word of [query] is in the facility's name, address (which
/// holds the town), district or region. An empty query matches everything.
bool matchesFacility(Facility facility, String query) {
  final text = [
    facility.name,
    facility.address,
    // People also type the whole name, such as "Ashanti Region".
    '${facility.district} District',
    '${facility.region} Region',
  ].join(' ').toLowerCase();
  return query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .every((word) => text.contains(word));
}
