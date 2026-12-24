import 'package:nhap/domain/models/map_reader.dart';

/// A patient and clinician chat: `consultation_threads/{threadId}`.
class ConsultationThread {
  const ConsultationThread({
    required this.id,
    required this.patientUid,
    required this.patientName,
    required this.clinicianId,
    required this.clinicianName,
    required this.clinicianAvatarUrl,
    required this.facilityId,
    required this.facilityName,
    required this.jitsiRoomName,
    required this.isBlockedByClinician,
    required this.lastMessagePreview,
    this.lastMessageAt,
  });

  factory ConsultationThread.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final reader = MapReader(map, 'ConsultationThread');
    return ConsultationThread(
      id: id,
      patientUid: reader.string('patientUid'),
      patientName: reader.string('patientName'),
      clinicianId: reader.string('clinicianId'),
      clinicianName: reader.string('clinicianName'),
      clinicianAvatarUrl: reader.string('clinicianAvatarUrl'),
      facilityId: reader.string('facilityId'),
      facilityName: reader.string('facilityName'),
      jitsiRoomName: reader.string('jitsiRoomName'),
      isBlockedByClinician: reader.boolean('isBlockedByClinician'),
      lastMessagePreview: reader.string('lastMessagePreview'),
      lastMessageAt: reader.dateOrNull('lastMessageAt'),
    );
  }

  /// `{patientUid}_{clinicianId}`.
  final String id;
  final String patientUid;
  final String patientName;
  final String clinicianId;
  final String clinicianName;
  final String clinicianAvatarUrl;
  final String facilityId;
  final String facilityName;
  final String jitsiRoomName;
  final bool isBlockedByClinician;

  /// Health information: never log it.
  final String lastMessagePreview;

  /// Null until the server has set it, so sort null as newest.
  final DateTime? lastMessageAt;

  /// The schema fields only, without the document ID. Absent optional fields
  /// are left out.
  Map<String, dynamic> toMap() => {
    'patientUid': patientUid,
    'patientName': patientName,
    'clinicianId': clinicianId,
    'clinicianName': clinicianName,
    'clinicianAvatarUrl': clinicianAvatarUrl,
    'facilityId': facilityId,
    'facilityName': facilityName,
    'jitsiRoomName': jitsiRoomName,
    'isBlockedByClinician': isBlockedByClinician,
    'lastMessagePreview': lastMessagePreview,
    'lastMessageAt': ?lastMessageAt,
  };
}
