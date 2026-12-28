import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/features/booking/roster_guard.dart';

/// Never show a shift code without these words somewhere on the same screen.
String shiftName(ShiftCode code) => switch (code) {
  ShiftCode.wholeDay => 'Whole day',
  ShiftCode.morning => 'Morning',
  ShiftCode.afternoon => 'Afternoon',
  ShiftCode.night => 'Night',
  ShiftCode.dayOff => 'Day off',
  ShiftCode.holiday => 'Holiday',
  ShiftCode.leave => 'Leave',
  ShiftCode.notAvailable => 'Not available',
};

bool isOnDuty(DayShift shift) =>
    shift is KnownShift &&
    switch (shift.code) {
      ShiftCode.wholeDay ||
      ShiftCode.morning ||
      ShiftCode.afternoon ||
      ShiftCode.night => true,
      _ => false,
    };

/// [count] days in a row, starting with [first].
List<DateTime> daysFrom(DateTime first, int count) => [
  for (var i = 0; i < count; i++)
    DateTime.utc(first.year, first.month, first.day + i),
];

/// Monday to Sunday of the week that has [date] in it.
List<DateTime> weekOf(DateTime date) => daysFrom(
  DateTime.utc(date.year, date.month, date.day - date.weekday + 1),
  7,
);

/// "Mon to Wed on duty, Thu night". Days off are left out.
String weekSummary(List<DayShift> week) {
  String? words(DayShift shift) => switch (shift) {
    UnpublishedShift() => 'not published yet',
    UnknownShift() => 'not known',
    KnownShift(code: ShiftCode.night) => 'night',
    _ => isOnDuty(shift) ? 'on duty' : null,
  };
  String day(int index) => dayNames[index].substring(0, 3);

  final parts = <String>[];
  var start = 0;
  for (var i = 1; i <= week.length; i++) {
    final text = words(week[start]);
    if (i < week.length && words(week[i]) == text) continue;
    if (text != null) {
      parts.add(
        i - start == 1
            ? '${day(start)} $text'
            : '${day(start)} to ${day(i - 1)} $text',
      );
    }
    start = i;
  }
  return parts.isEmpty ? 'Off all week' : parts.join(', ');
}

/// "Dr. Eshun", or "C. Boateng" for someone who is not a doctor.
String shortName(Clinician clinician) {
  final words = clinician.fullName.split(' ');
  if (words.length < 2) return clinician.fullName;
  return '${isDoctor(clinician) ? 'Dr.' : '${words.first[0]}.'} ${words.last}';
}

bool isDoctor(Clinician clinician) => clinician.fullName.startsWith('Dr. ');

/// The departments that have staff, in the hospital's own order.
Map<String, List<Clinician>> byDepartment(
  List<Clinician> clinicians,
  Facility? facility,
) {
  final groups = <String, List<Clinician>>{
    for (final department
        in facility?.departments ?? const <FacilityDepartment>[])
      department.label: [],
  };
  for (final clinician in clinicians) {
    groups.putIfAbsent(clinician.departmentName, () => []).add(clinician);
  }
  return groups..removeWhere((_, staff) => staff.isEmpty);
}

/// "No eye care doctor on 25, 26 and 27 December". Null when there is someone
/// every day, or when the app cannot be sure.
String? noDutyWarning(
  String department,
  List<Clinician> staff,
  List<DateTime> days,
  RosterGuard guard,
) {
  final ids = [for (final clinician in staff) clinician.id];
  final empty = [
    for (final day in days)
      if (guard.check(ids, day) == DutyAnswer.noOneOnDuty) day,
  ];
  if (empty.isEmpty) return null;
  final name = '${department[0].toLowerCase()}${department.substring(1)}';
  final who = staff.any(isDoctor)
      ? 'No $name doctor'
      : 'No one on duty in $name';
  return '$who on ${datesText(empty)}';
}
