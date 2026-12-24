import 'package:nhap/domain/models/map_reader.dart';

/// Whether a facility, or one of its services, is running.
enum OperationalStatus implements WireEnum {
  open('OPEN'),
  limited('LIMITED'),
  equipmentDown('EQUIPMENT_DOWN'),
  closed('CLOSED');

  const OperationalStatus(this.wireValue);

  @override
  final String wireValue;
}
