import 'package:nhap/domain/models/map_reader.dart';

/// One national emergency line.
class EmergencyNumber {
  const EmergencyNumber({
    required this.code,
    required this.label,
    required this.number,
  });

  factory EmergencyNumber.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'EmergencyNumber');
    return EmergencyNumber(
      code: reader.string('code'),
      label: reader.string('label'),
      number: reader.string('number'),
    );
  }

  /// For example "AMBULANCE".
  final String code;
  final String label;
  final String number;

  Map<String, dynamic> toMap() => {
    'code': code,
    'label': label,
    'number': number,
  };
}

/// The document `app_config/emergency_numbers`, or its bundled copy.
class EmergencyNumberList {
  EmergencyNumberList({
    required List<EmergencyNumber> numbers,
    required this.updatedAt,
  }) : numbers = List.unmodifiable(numbers);

  factory EmergencyNumberList.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'EmergencyNumberList');
    return EmergencyNumberList(
      numbers: reader.mapList('numbers').map(EmergencyNumber.fromMap).toList(),
      updatedAt: reader.date('updatedAt'),
    );
  }

  final List<EmergencyNumber> numbers;

  /// Used to pick the newer of the bundled and saved copies.
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
    'numbers': [for (final item in numbers) item.toMap()],
    'updatedAt': updatedAt,
  };
}
