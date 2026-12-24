import 'package:nhap/domain/models/map_reader.dart';
import 'package:nhap/domain/models/operational_status.dart';

/// One service on one weekday:
/// `facilities/{facilityId}/service_schedules/{scheduleId}`.
class ServiceSchedule {
  const ServiceSchedule({
    required this.id,
    required this.departmentName,
    required this.serviceName,
    required this.iconKey,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.nhisCovered,
    required this.estimatedCostGhs,
    required this.operationalStatus,
    required this.updatedAt,
  });

  factory ServiceSchedule.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final reader = MapReader(map, 'ServiceSchedule');
    return ServiceSchedule(
      id: id,
      departmentName: reader.string('departmentName'),
      serviceName: reader.string('serviceName'),
      iconKey: reader.string('iconKey'),
      dayOfWeek: reader.integer('dayOfWeek'),
      startTime: reader.string('startTime'),
      endTime: reader.string('endTime'),
      nhisCovered: reader.boolean('nhisCovered'),
      estimatedCostGhs: reader.decimal('estimatedCostGhs'),
      operationalStatus: reader.enumValue(
        'operationalStatus',
        OperationalStatus.values,
      ),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final String departmentName;
  final String serviceName;
  final String iconKey;

  /// 1 = Monday to 7 = Sunday, the same as [DateTime.weekday].
  final int dayOfWeek;

  /// 24-hour "HH:mm".
  final String startTime;

  /// 24-hour "HH:mm".
  final String endTime;
  final bool nhisCovered;

  /// Cost without NHIS cover. Show it only when [nhisCovered] is false.
  final double estimatedCostGhs;
  final OperationalStatus operationalStatus;

  /// Shown as "last updated". Schedules are saved separately from their facility,
  /// so the facility's own date cannot stand in for this one.
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'departmentName': departmentName,
    'serviceName': serviceName,
    'iconKey': iconKey,
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
    'nhisCovered': nhisCovered,
    'estimatedCostGhs': estimatedCostGhs,
    'operationalStatus': operationalStatus.wireValue,
    'updatedAt': updatedAt,
  };
}
