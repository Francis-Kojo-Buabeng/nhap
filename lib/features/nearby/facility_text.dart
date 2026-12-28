import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/opening_status.dart';
import 'package:nhap/features/nearby/rank_facilities.dart';

/// "1.2 km, NHIS accepted". Shows the district when there is no distance.
String placeAndNhis(ListedFacility item) {
  final place = switch (item.distanceKm) {
    final km? => formatDistance(km),
    null => item.facility.district,
  };
  final nhis = item.facility.nhisAccredited ? 'accepted' : 'not accepted';
  return '$place, NHIS $nhis';
}

String levelName(FacilityLevel level) => switch (level) {
  FacilityLevel.districtHospital => 'District hospital',
  FacilityLevel.universityHospital => 'University hospital',
  FacilityLevel.regionalHospital => 'Regional hospital',
  FacilityLevel.communityHospital => 'Community hospital',
  FacilityLevel.polyclinic => 'Polyclinic',
  FacilityLevel.healthCentre => 'Health centre',
  FacilityLevel.chps => 'Community clinic (CHPS)',
  FacilityLevel.other => 'Health facility',
};

/// The status word in lists. Outside opening hours it says "Closed now",
/// because "Open" at midnight would send someone to a locked door.
(String, Color) statusOf(Facility facility, DateTime now) {
  final status = facility.operationalStatus;
  if (status == OperationalStatus.closed) return ('Closed', AppColors.sos);
  if (openingStatus(facility.openingHours, now).kind == OpeningKind.closed) {
    return ('Closed now', AppColors.sos);
  }
  return switch (status) {
    OperationalStatus.limited => ('Limited', AppColors.pending),
    OperationalStatus.equipmentDown => ('Equipment down', AppColors.sos),
    _ => ('Open', AppColors.onDuty),
  };
}

/// When it opens or closes, or "Closed" when the hospital is shut altogether.
OpeningStatus hoursOf(Facility facility, DateTime now) =>
    facility.operationalStatus == OperationalStatus.closed
    ? (kind: OpeningKind.closed, label: 'Closed')
    : openingStatus(facility.openingHours, now);

/// "4.0 (31 reviews)".
String ratingOf(Facility facility) => switch (facility.reviewCount) {
  0 => 'No reviews yet',
  1 => '${facility.averageRating.toStringAsFixed(1)} (1 review)',
  final count =>
    '${facility.averageRating.toStringAsFixed(1)} ($count reviews)',
};

/// The oldest date, so one "last updated" line under a list is true for every
/// hospital in it. Null for an empty list.
DateTime? oldestUpdate(Iterable<ListedFacility> items) {
  DateTime? oldest;
  for (final (:facility, distanceKm: _) in items) {
    if (oldest == null || facility.updatedAt.isBefore(oldest)) {
      oldest = facility.updatedAt;
    }
  }
  return oldest;
}
