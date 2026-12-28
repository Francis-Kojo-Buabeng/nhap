import 'package:nhap/domain/models/map_reader.dart';

/// Where a booking request has got to.
enum AppointmentStatus implements WireEnum {
  pending('PENDING'),
  confirmed('CONFIRMED'),
  completed('COMPLETED'),
  cancelled('CANCELLED');

  const AppointmentStatus(this.wireValue);

  @override
  final String wireValue;
}

/// A booking request: `appointments/{appointmentId}`.
class Appointment {
  const Appointment({
    required this.id,
    required this.bookingReference,
    required this.patientUid,
    required this.facilityId,
    required this.facilityName,
    this.clinicianId,
    this.clinicianName,
    required this.departmentName,
    this.serviceName,
    required this.appointmentDate,
    required this.timeSlot,
    this.reason,
    required this.nhisCovered,
    required this.estimatedCostGhs,
    required this.status,
    this.createdAt,
    this.isWaitingToSend = false,
  });

  factory Appointment.fromMap(
    Map<String, dynamic> map, {
    required String id,
    bool isWaitingToSend = false,
  }) {
    final reader = MapReader(map, 'Appointment');
    return Appointment(
      id: id,
      bookingReference: reader.string('bookingReference'),
      patientUid: reader.string('patientUid'),
      facilityId: reader.string('facilityId'),
      facilityName: reader.string('facilityName'),
      clinicianId: reader.stringOrNull('clinicianId'),
      clinicianName: reader.stringOrNull('clinicianName'),
      departmentName: reader.string('departmentName'),
      serviceName: reader.stringOrNull('serviceName'),
      appointmentDate: reader.string('appointmentDate'),
      timeSlot: reader.string('timeSlot'),
      reason: reader.stringOrNull('reason'),
      nhisCovered: reader.boolean('nhisCovered'),
      estimatedCostGhs: reader.decimal('estimatedCostGhs'),
      status: reader.enumValue('status', AppointmentStatus.values),
      createdAt: reader.dateOrNull('createdAt'),
      isWaitingToSend: isWaitingToSend,
    );
  }

  /// The Firestore document ID.
  final String id;
  final String bookingReference;
  final String patientUid;
  final String facilityId;
  final String facilityName;
  final String? clinicianId;
  final String? clinicianName;
  final String departmentName;

  /// What the visit is for. One department can have services with different days
  /// and costs.
  final String? serviceName;

  /// "YYYY-MM-DD". Kept as text so a time zone can never shift the day.
  final String appointmentDate;

  /// For example "09:00 AM - 09:30 AM".
  final String timeSlot;

  /// Health information: never log it.
  final String? reason;
  final bool nhisCovered;
  final double estimatedCostGhs;
  final AppointmentStatus status;

  /// Null until the server has set it, so sort null as newest.
  final DateTime? createdAt;

  /// True while a change is saved only on this device. Not a schema field: the
  /// data layer sets it from Firestore's pending-writes flag.
  final bool isWaitingToSend;

  /// The schema fields only, without the document ID. Absent optional fields
  /// are left out.
  Map<String, dynamic> toMap() => {
    'bookingReference': bookingReference,
    'patientUid': patientUid,
    'facilityId': facilityId,
    'facilityName': facilityName,
    'clinicianId': ?clinicianId,
    'clinicianName': ?clinicianName,
    'departmentName': departmentName,
    'serviceName': ?serviceName,
    'appointmentDate': appointmentDate,
    'timeSlot': timeSlot,
    'reason': ?reason,
    'nhisCovered': nhisCovered,
    'estimatedCostGhs': estimatedCostGhs,
    'status': status.wireValue,
    'createdAt': ?createdAt,
  };
}
