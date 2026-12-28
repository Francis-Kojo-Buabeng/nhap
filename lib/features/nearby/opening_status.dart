import 'package:nhap/domain/models/facility.dart';

enum OpeningKind { allDay, open, closed, unknown }

/// What to show about the hours, for example "Closes 4:00 pm".
typedef OpeningStatus = ({OpeningKind kind, String label});

const int _day = 24 * 60;
const int _week = 7 * _day;

/// Monday first, so a weekday number less one is its place.
const dayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// Whether a facility with these [hours] is open at [now], in Ghana time.
///
/// Works in minutes since Monday 00:00. The week is laid out three times, so
/// hours that run past midnight, even from Sunday to Monday, join up.
OpeningStatus openingStatus(List<OpeningHours> hours, DateTime now) {
  final periods = _openPeriods(hours);
  if (periods.isEmpty) {
    return (kind: OpeningKind.unknown, label: 'Hours not listed');
  }
  final minute = (now.weekday - 1) * _day + now.hour * 60 + now.minute;
  // The last week always holds a period that ends after `minute`.
  final next = periods.firstWhere((period) => period.end > minute);

  if (next.start <= minute) {
    if (next.end - minute >= _day) {
      return (kind: OpeningKind.allDay, label: 'Open 24 hours');
    }
    return (kind: OpeningKind.open, label: 'Closes ${clockText(next.end)}');
  }
  final day = switch (next.start ~/ _day - minute ~/ _day) {
    0 => '',
    1 => 'tomorrow ',
    _ => '${dayNames[next.start ~/ _day % 7]} ',
  };
  return (
    kind: OpeningKind.closed,
    label: 'Closed, opens $day${clockText(next.start)}',
  );
}

typedef _Period = ({int start, int end});

/// The open periods in order, with ones that touch or overlap joined.
List<_Period> _openPeriods(List<OpeningHours> hours) {
  final all = <_Period>[
    for (final entry in hours)
      if (_period(entry) case final period?)
        for (final shift in const [-_week, 0, _week])
          (start: period.start + shift, end: period.end + shift),
  ]..sort((a, b) => a.start.compareTo(b.start));

  final joined = <_Period>[];
  for (final period in all) {
    if (joined.isEmpty || period.start > joined.last.end) {
      joined.add(period);
    } else if (period.end > joined.last.end) {
      joined.last = (start: joined.last.start, end: period.end);
    }
  }
  return joined;
}

/// Null for a day or time that makes no sense, so one bad entry is skipped.
_Period? _period(OpeningHours entry) {
  final start = minutesOfDay(entry.startTime);
  final end = minutesOfDay(entry.endTime);
  if (start == null || end == null || start == end) return null;
  if (entry.dayOfWeek < 1 || entry.dayOfWeek > 7) return null;
  final midnight = (entry.dayOfWeek - 1) * _day;
  return (
    start: midnight + start,
    // "20:00" to "06:00" ends on the next day.
    end: midnight + end + (end < start ? _day : 0),
  );
}

/// "08:30" as 510. Null when it is not a time.
int? minutesOfDay(String time) {
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time);
  if (match == null) return null;
  final minutes = int.parse(match[1]!) * 60 + int.parse(match[2]!);
  return int.parse(match[2]!) < 60 && minutes <= _day ? minutes : null;
}

/// "4:00 pm", or "midnight". Also takes a minute of the week.
String clockText(int minuteOfWeek) {
  final minute = minuteOfWeek % _day;
  if (minute == 0) return 'midnight';
  final hour = minute ~/ 60;
  return '${hour % 12 == 0 ? 12 : hour % 12}:'
      '${(minute % 60).toString().padLeft(2, '0')} ${hour < 12 ? 'am' : 'pm'}';
}
