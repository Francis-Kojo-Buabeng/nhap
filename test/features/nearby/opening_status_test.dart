import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/nearby/opening_status.dart';

OpeningHours _hours(int day, String start, String end) =>
    OpeningHours(dayOfWeek: day, startTime: start, endTime: end);

/// 2026-12-28 is a Monday.
DateTime _at(int weekday, int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, 27 + weekday, hour, minute);

void main() {
  final weekdays = [
    for (var day = 1; day <= 5; day++) _hours(day, '08:00', '16:00'),
  ];
  final always = [
    for (var day = 1; day <= 7; day++) _hours(day, '00:00', '24:00'),
  ];
  final split = [_hours(1, '08:00', '12:00'), _hours(1, '13:30', '17:00')];
  final nights = [_hours(7, '20:00', '24:00'), _hours(1, '00:00', '06:00')];
  final toMidnight = [_hours(1, '08:00', '24:00')];

  for (final (name, hours, now, kind, label) in [
    ('all week', always, _at(3, 2), OpeningKind.allDay, 'Open 24 hours'),
    (
      'all week, last minute of Sunday',
      always,
      _at(7, 23, 59),
      OpeningKind.allDay,
      'Open 24 hours',
    ),
    (
      '24 hours, but shut tomorrow',
      always.sublist(0, 6),
      _at(6, 22),
      OpeningKind.open,
      'Closes midnight',
    ),
    ('open', weekdays, _at(1, 9), OpeningKind.open, 'Closes 4:00 pm'),
    ('opening minute', weekdays, _at(1, 8), OpeningKind.open, 'Closes 4:00 pm'),
    (
      'closing minute',
      weekdays,
      _at(1, 16),
      OpeningKind.closed,
      'Closed, opens tomorrow 8:00 am',
    ),
    (
      'before opening',
      weekdays,
      _at(1, 7, 59),
      OpeningKind.closed,
      'Closed, opens 8:00 am',
    ),
    (
      'Friday evening',
      weekdays,
      _at(5, 18),
      OpeningKind.closed,
      'Closed, opens Monday 8:00 am',
    ),
    (
      'Sunday',
      weekdays,
      _at(7, 12),
      OpeningKind.closed,
      'Closed, opens tomorrow 8:00 am',
    ),
    (
      'lunch break',
      split,
      _at(1, 12, 30),
      OpeningKind.closed,
      'Closed, opens 1:30 pm',
    ),
    ('after lunch', split, _at(1, 14), OpeningKind.open, 'Closes 5:00 pm'),
    (
      'open one day, a week away',
      split,
      _at(1, 18),
      OpeningKind.closed,
      'Closed, opens Monday 8:00 am',
    ),
    (
      'Sunday night into Monday',
      nights,
      _at(7, 23),
      OpeningKind.open,
      'Closes 6:00 am',
    ),
    (
      'Monday before dawn',
      nights,
      _at(1, 5),
      OpeningKind.open,
      'Closes 6:00 am',
    ),
    (
      'one entry past midnight',
      [_hours(2, '20:00', '06:00')],
      _at(3, 1),
      OpeningKind.open,
      'Closes 6:00 am',
    ),
    (
      'until midnight',
      toMidnight,
      _at(1, 9),
      OpeningKind.open,
      'Closes midnight',
    ),
    (
      'noon',
      [_hours(1, '08:00', '12:00')],
      _at(1, 9),
      OpeningKind.open,
      'Closes 12:00 pm',
    ),
    (
      'no hours',
      <OpeningHours>[],
      _at(1, 9),
      OpeningKind.unknown,
      'Hours not listed',
    ),
    (
      'only broken hours',
      [
        _hours(1, '8am', '16:00'),
        _hours(9, '08:00', '16:00'),
        _hours(1, '08:75', '25:00'),
        _hours(1, '08:00', '08:00'),
      ],
      _at(1, 9),
      OpeningKind.unknown,
      'Hours not listed',
    ),
    (
      'a broken entry is skipped',
      [_hours(1, '', ''), ...weekdays],
      _at(1, 9),
      OpeningKind.open,
      'Closes 4:00 pm',
    ),
  ]) {
    test('$name: $label', () {
      expect(openingStatus(hours, now), (kind: kind, label: label));
    });
  }
}
