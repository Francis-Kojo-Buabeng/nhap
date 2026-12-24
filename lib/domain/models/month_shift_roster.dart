import 'package:nhap/domain/models/map_reader.dart';

/// The eight NHAP shift codes.
enum ShiftCode implements WireEnum {
  wholeDay('WD'),
  morning('MS'),
  afternoon('AS'),
  night('NS'),
  dayOff('OF'),
  holiday('HO'),
  leave('LV'),
  notAvailable('NA');

  const ShiftCode(this.wireValue);

  @override
  final String wireValue;
}

/// One clinician's shifts for a month: `clinicians/{clinicianId}/shifts/{yyyy-MM}`.
///
/// The document ID is [monthKey]. A month with no document means "roster not
/// published yet", not "no doctor".
class MonthShiftRoster {
  MonthShiftRoster({
    required this.clinicianId,
    required this.monthKey,
    required Map<String, ShiftCode> dailyCodes,
    required this.updatedAt,
  }) : dailyCodes = Map.unmodifiable(dailyCodes);

  factory MonthShiftRoster.fromMap(
    Map<String, dynamic> map, {
    required String clinicianId,
  }) {
    final reader = MapReader(map, 'MonthShiftRoster');
    return MonthShiftRoster(
      clinicianId: clinicianId,
      monthKey: reader.string('monthKey'),
      dailyCodes: reader.enumMap('dailyCodes', ShiftCode.values),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The parent clinician, taken from the document path. Not a schema field.
  final String clinicianId;

  /// "yyyy-MM".
  final String monthKey;

  /// Keyed by two-digit day of the month, for example "04".
  final Map<String, ShiftCode> dailyCodes;

  /// Shown as "last updated".
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'monthKey': monthKey,
    'dailyCodes': dailyCodes.map(
      (key, value) => MapEntry(key, value.wireValue),
    ),
    'updatedAt': updatedAt,
  };
}
