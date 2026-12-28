import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';

/// Everyone who works at one hospital. Fails when none are saved and the server
/// cannot answer.
final cliniciansProvider = FutureProvider.autoDispose
    .family<List<Clinician>, String>((ref, facilityId) {
      watchForAccess(ref);
      return ref.watch(rosterRepositoryProvider).getClinicians(facilityId);
    });

/// Null when nobody has this ID.
final clinicianProvider = FutureProvider.autoDispose.family<Clinician?, String>(
  (ref, clinicianId) {
    watchForAccess(ref);
    return ref.watch(rosterRepositoryProvider).getClinician(clinicianId);
  },
);

/// One clinician's month. Never fails: an unreadable roster is an answer too.
final clinicianMonthProvider = FutureProvider.autoDispose
    .family<ClinicianMonth, ({String clinicianId, String monthKey})>((
      ref,
      key,
    ) async {
      final (:clinicianId, :monthKey) = key;
      watchForAccess(ref);
      // Runs every minute, on purpose. The repository answers from the phone and
      // updates its copy in the background, so this picks up a changed shift
      // without another server read.
      ref.watch(ghanaTimeProvider);
      try {
        return ClinicianMonth(
          clinicianId: clinicianId,
          monthKey: monthKey,
          roster: await ref
              .watch(rosterRepositoryProvider)
              .getRoster(clinicianId, monthKey),
        );
      } on DataUnavailableException {
        return ClinicianMonth(
          clinicianId: clinicianId,
          monthKey: monthKey,
          isUnreadable: true,
        );
      }
    });

/// Everyone at one hospital, with their shifts from one month to another.
typedef HospitalRoster = ({List<Clinician> clinicians, RosterGuard guard});

final hospitalRosterProvider = FutureProvider.autoDispose
    .family<
      HospitalRoster,
      ({String facilityId, String fromMonth, String toMonth})
    >((ref, key) async {
      final clinicians = await ref.watch(
        cliniciansProvider(key.facilityId).future,
      );
      final months = await Future.wait([
        for (final clinician in clinicians)
          for (final monthKey in {key.fromMonth, key.toMonth})
            ref.watch(
              clinicianMonthProvider((
                clinicianId: clinician.id,
                monthKey: monthKey,
              )).future,
            ),
      ]);
      return (clinicians: clinicians, guard: RosterGuard(months));
    });

/// One doctor's shift today, as the words and colour to show. Read by each card
/// on its own, so a long list reads only the rosters that are on the screen.
final dutyTodayProvider = Provider.autoDispose.family<(String, Color), String>((
  ref,
  clinicianId,
) {
  final now = ref.watch(ghanaTimeProvider);
  final month = ref
      .watch(
        clinicianMonthProvider((
          clinicianId: clinicianId,
          monthKey: monthKeyOf(now),
        )),
      )
      .value;
  if (month == null) return ('Checking today\'s shift', AppColors.secondary);
  return dutyText(RosterGuard([month]).shiftOn(clinicianId, now));
});

/// A missing roster is "not published yet", never "off".
(String, Color) dutyText(DayShift shift) => switch (shift) {
  UnpublishedShift() => ('Roster not published yet', AppColors.secondary),
  UnknownShift() => ('Today\'s shift not known', AppColors.secondary),
  KnownShift(:final code) => switch (code) {
    ShiftCode.wholeDay => ('On duty today, whole day', AppColors.onDuty),
    ShiftCode.morning => ('On duty today, morning', AppColors.onDuty),
    ShiftCode.afternoon => ('On duty today, afternoon', AppColors.onDuty),
    ShiftCode.night => ('On duty today, night', AppColors.onDuty),
    ShiftCode.dayOff => ('Off today', AppColors.secondary),
    ShiftCode.holiday => ('Off today, holiday', AppColors.secondary),
    ShiftCode.leave => ('On leave today', AppColors.secondary),
    ShiftCode.notAvailable => ('Not available today', AppColors.secondary),
  },
};
