import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/nearby/opening_status.dart';

const _slotMinutes = 30;
const _noon = 12 * 60;
const _wholeDay = 24 * 60;

/// Open day and night, such as emergency care. Nobody books a time for it.
bool isRoundTheClock(ServiceSchedule service) =>
    minutesOfDay(service.startTime) == 0 &&
    minutesOfDay(service.endTime) == _wholeDay;

/// A daytime clinic that is running.
bool isBookable(ServiceSchedule service) {
  final start = minutesOfDay(service.startTime);
  final end = minutesOfDay(service.endTime);
  return start != null &&
      end != null &&
      start < end &&
      !isRoundTheClock(service) &&
      (service.operationalStatus == OperationalStatus.open ||
          service.operationalStatus == OperationalStatus.limited);
}

/// Why a whole month has nothing to book.
enum EmptyMonth { notPublished, unknown, noClinic }

/// The days and times one person, or one department, can be booked for one
/// service. A day needs both a clinic and someone on duty in the daytime.
class BookingPlan {
  const BookingPlan({
    required this.guard,
    required this.clinicianIds,
    required this.schedules,
    required this.now,
  });

  final RosterGuard guard;

  /// One doctor, or everyone in the department.
  final List<String> clinicianIds;

  /// The weekly hours of one service.
  final List<ServiceSchedule> schedules;

  /// The time in Ghana.
  final DateTime now;

  /// Start times on [day], as minutes after midnight. Empty when the day cannot
  /// be booked.
  List<int> timesOn(DateTime day) {
    if (!guard.check(clinicianIds, day).canBook) return const [];
    final codes = {
      for (final id in clinicianIds)
        if (guard.shiftOn(id, day) case KnownShift(:final code)) code,
    };
    final times = <int>{
      for (final schedule in _clinicsOn(day))
        for (
          var start = minutesOfDay(schedule.startTime)!;
          start + _slotMinutes <= minutesOfDay(schedule.endTime)!;
          start += _slotMinutes
        )
          if (_someoneWorks(codes, start) && _isLater(day, start)) start,
    };
    return times.toList()..sort();
  }

  /// The clinic that a time belongs to, which gives its cost. Null when that
  /// time cannot be booked, so check this again before sending a request.
  ServiceSchedule? clinicAt(DateTime day, int minute) =>
      timesOn(day).contains(minute)
      ? _clinicsOn(day).firstWhere(
          (schedule) =>
              minutesOfDay(schedule.startTime)! <= minute &&
              minute + _slotMinutes <= minutesOfDay(schedule.endTime)!,
        )
      : null;

  /// Null when at least one of [days] can be booked.
  EmptyMonth? emptyReason(List<DateTime> days) {
    if (days.any((day) => timesOn(day).isNotEmpty)) return null;
    if (_has(days, DutyAnswer.unknown)) return EmptyMonth.unknown;
    if (_has(days, DutyAnswer.notPublished)) return EmptyMonth.notPublished;
    return EmptyMonth.noClinic;
  }

  /// True when some of [days] are blocked only because a roster is missing.
  bool hasUnsureDays(List<DateTime> days) =>
      _has(days, DutyAnswer.unknown) || _has(days, DutyAnswer.notPublished);

  bool _has(List<DateTime> days, DutyAnswer answer) => days.any(
    (day) =>
        _clinicsOn(day).isNotEmpty && guard.check(clinicianIds, day) == answer,
  );

  Iterable<ServiceSchedule> _clinicsOn(DateTime day) => schedules.where(
    (schedule) => schedule.dayOfWeek == day.weekday && isBookable(schedule),
  );

  bool _isLater(DateTime day, int minute) =>
      DateTime.utc(day.year, day.month, day.day, 0, minute).isAfter(now);

  /// Morning staff finish at noon, when afternoon staff start.
  static bool _someoneWorks(Set<ShiftCode> codes, int start) =>
      codes.contains(ShiftCode.wholeDay) ||
      (codes.contains(ShiftCode.morning) && start + _slotMinutes <= _noon) ||
      (codes.contains(ShiftCode.afternoon) && start >= _noon);
}
