import 'package:flutter/material.dart';

/// "Dec 26, 2026", in the phone's time zone.
String shortDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatShortDate(date.toLocal());

/// "8:40 AM", in the phone's time zone.
String shortTime(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(date.toLocal()));
