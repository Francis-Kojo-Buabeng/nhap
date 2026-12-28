import 'package:flutter/material.dart';

/// "Dec 26, 2026", in the phone's time zone.
String shortDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatShortDate(date.toLocal());

/// "8:40 AM", in the phone's time zone.
String shortTime(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(date.toLocal()));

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

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// "21 to 27 December", or "28 December to 3 January".
String rangeText(DateTime first, DateTime last) => first.month == last.month
    ? '${first.day} to ${last.day} ${monthNames[last.month - 1]}'
    : '${first.day} ${monthNames[first.month - 1]} to '
          '${last.day} ${monthNames[last.month - 1]}';

/// "25, 26 and 27 December", or "30 and 31 December, 1 January".
String datesText(List<DateTime> dates) {
  final months = <int, List<int>>{};
  for (final date in dates) {
    months.putIfAbsent(date.month, () => []).add(date.day);
  }
  return [
    for (final MapEntry(key: month, value: days) in months.entries)
      '${[if (days.length > 1) days.sublist(0, days.length - 1).join(', '), days.last].join(' and ')} ${monthNames[month - 1]}',
  ].join(', ');
}

/// "Tuesday 22 December".
String dayText(DateTime date) =>
    '${dayNames[date.weekday - 1]} ${date.day} ${monthNames[date.month - 1]}';
