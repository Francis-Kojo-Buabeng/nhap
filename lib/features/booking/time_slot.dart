/// The clock time as bookings save it: "09:00 AM - 09:30 AM".
String timeSlotText(int minute) => '${_clock(minute)} - ${_clock(minute + 30)}';

String _clock(int minute) {
  final hour = minute ~/ 60 % 24;
  String pad(int number) => '$number'.padLeft(2, '0');
  return '${pad(hour % 12 == 0 ? 12 : hour % 12)}:${pad(minute % 60)} '
      '${hour < 12 ? 'AM' : 'PM'}';
}

/// "9:00 am" from "09:00 AM - 09:30 AM", as the rest of the app shows times.
String startOfSlot(String timeSlot) =>
    timeSlot.split(' - ').first.toLowerCase().replaceFirst(RegExp('^0'), '');
