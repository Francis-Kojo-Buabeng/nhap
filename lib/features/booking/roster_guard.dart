import 'package:nhap/domain/models/month_shift_roster.dart';

/// "2026-12", as rosters are named.
String monthKeyOf(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

/// What the phone knows about one clinician's shifts in one month.
class ClinicianMonth {
  const ClinicianMonth({
    required this.clinicianId,
    required this.monthKey,
    this.roster,
    this.isUnreadable = false,
  });

  final String clinicianId;
  final String monthKey;

  /// Null when it is not published yet, or when [isUnreadable].
  final MonthShiftRoster? roster;

  /// Not saved on this phone, and the server did not answer.
  final bool isUnreadable;
}

/// One clinician's shift on one day.
sealed class DayShift {
  const DayShift();
}

class KnownShift extends DayShift {
  const KnownShift(this.code);

  final ShiftCode code;
}

class UnpublishedShift extends DayShift {
  const UnpublishedShift();
}

/// The app cannot tell. Never treat it as "off duty".
class UnknownShift extends DayShift {
  const UnknownShift();
}

enum DutyAnswer {
  /// Someone works in the daytime. The only answer that allows a booking.
  available,

  /// Someone works, but only at night, when there is no clinic to book.
  nightOnly,

  /// Every roster is known, and nobody works.
  noOneOnDuty,

  /// Nobody is known to work in the daytime, and a roster is not published yet.
  notPublished,

  /// Nobody is known to work in the daytime, and a roster could not be read.
  unknown;

  bool get canBook => this == available;
}

/// Decides whether a day can be booked. A mistake here sends a patient to a
/// clinic with nobody in it, so anything uncertain is not bookable.
///
/// Nurses, midwives and physician assistants count as on duty, because some
/// clinics have no doctor.
class RosterGuard {
  RosterGuard(Iterable<ClinicianMonth> months)
    : _months = {
        for (final month in months) (month.clinicianId, month.monthKey): month,
      };

  final Map<(String, String), ClinicianMonth> _months;

  DayShift shiftOn(String clinicianId, DateTime date) {
    final monthKey = monthKeyOf(date);
    final month = _months[(clinicianId, monthKey)];
    if (month == null || month.isUnreadable) return const UnknownShift();
    final roster = month.roster;
    if (roster == null) return const UnpublishedShift();
    // The month is checked again inside the document, in case it was saved
    // under the wrong name.
    if (roster.monthKey != monthKey) return const UnknownShift();
    final code = roster.dailyCodes[date.day.toString().padLeft(2, '0')];
    return code == null ? const UnknownShift() : KnownShift(code);
  }

  /// The answer for all of [clinicianIds] together: one doctor, or everyone in
  /// a department.
  DutyAnswer check(Iterable<String> clinicianIds, DateTime date) {
    final shifts = [for (final id in clinicianIds) shiftOn(id, date)];
    bool works(Set<ShiftCode> codes) => shifts.any(
      (shift) => shift is KnownShift && codes.contains(shift.code),
    );
    if (works(const {
      ShiftCode.wholeDay,
      ShiftCode.morning,
      ShiftCode.afternoon,
    })) {
      return DutyAnswer.available;
    }
    if (shifts.any((shift) => shift is UnknownShift)) return DutyAnswer.unknown;
    if (shifts.any((shift) => shift is UnpublishedShift)) {
      return DutyAnswer.notPublished;
    }
    return works(const {ShiftCode.night})
        ? DutyAnswer.nightOnly
        : DutyAnswer.noOneOnDuty;
  }
}
