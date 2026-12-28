import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

const _maxDoctors = 5;
const _maxHospitals = 3;

/// Doctors at the nearest hospitals. Empty when there is no position or no
/// doctor is saved, and Home then hides the row.
final nearbyDoctorsProvider = FutureProvider.autoDispose<List<Clinician>>((
  ref,
) async {
  // Watch only the IDs: the list is read again several times at launch, and
  // that must not repeat these reads.
  final ids = ref.watch(
    nearestFacilitiesProvider.select(
      (nearest) => nearest.value
          ?.take(_maxHospitals)
          .map((ranked) => ranked.facility.id)
          .join('/'),
    ),
  );
  // Look again after sign-in, and when the internet comes back.
  ref.watch(currentUidProvider);
  ref.watch(isConnectedProvider.select((connected) => connected.value));
  if (ids == null || ids.isEmpty) return const [];
  final roster = ref.watch(rosterRepositoryProvider);
  final doctors = <Clinician>[];
  try {
    for (final id in ids.split('/')) {
      doctors.addAll(await roster.getClinicians(id));
      if (doctors.length >= _maxDoctors) break;
    }
  } on DataUnavailableException {
    return const [];
  }
  return doctors.take(_maxDoctors).toList();
});

/// Doctors that match a search. Fails when none are saved and there is no
/// internet, which is different from finding none.
final doctorSearchProvider = FutureProvider.autoDispose
    .family<List<Clinician>, String>(
      (ref, query) =>
          ref.watch(rosterRepositoryProvider).searchClinicians(query),
    );

/// One doctor's shift today, as the words and colour to show. Read by each card
/// on its own, so a long list reads only the rosters that are on the screen.
final dutyTodayProvider = FutureProvider.autoDispose
    .family<(String, Color), String>((ref, clinicianId) async {
      // Runs every minute, on purpose. The repository answers from the phone and
      // updates its copy in the background, so this picks up a changed shift
      // without another server read.
      final now = ref.watch(ghanaTimeProvider);
      try {
        final roster = await ref
            .watch(rosterRepositoryProvider)
            .getRoster(
              clinicianId,
              '${now.year}-${now.month.toString().padLeft(2, '0')}',
            );
        return dutyOn(now.day, roster);
      } on DataUnavailableException {
        return ('Shift not saved on this phone', AppColors.secondary);
      }
    });

/// A missing roster is "not published yet", never "off".
(String, Color) dutyOn(int day, MonthShiftRoster? roster) {
  if (roster == null) return ('Roster not published yet', AppColors.secondary);
  return switch (roster.dailyCodes[day.toString().padLeft(2, '0')]) {
    ShiftCode.wholeDay => ('On duty today, whole day', AppColors.onDuty),
    ShiftCode.morning => ('On duty today, morning', AppColors.onDuty),
    ShiftCode.afternoon => ('On duty today, afternoon', AppColors.onDuty),
    ShiftCode.night => ('On duty today, night', AppColors.onDuty),
    ShiftCode.dayOff => ('Off today', AppColors.secondary),
    ShiftCode.holiday => ('Off today, holiday', AppColors.secondary),
    ShiftCode.leave => ('On leave today', AppColors.secondary),
    ShiftCode.notAvailable => ('Not available today', AppColors.secondary),
    null => ('Shift not listed today', AppColors.secondary),
  };
}
