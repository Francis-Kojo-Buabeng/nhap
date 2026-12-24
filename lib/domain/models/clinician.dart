import 'package:nhap/domain/models/map_reader.dart';

/// A doctor or other clinician: `clinicians/{clinicianId}`.
class Clinician {
  const Clinician({
    required this.id,
    required this.facilityId,
    required this.facilityName,
    required this.departmentName,
    required this.fullName,
    required this.roleTitle,
    required this.specialty,
    required this.bio,
    required this.avatarUrl,
    required this.acceptingTeleconsults,
    required this.updatedAt,
  });

  factory Clinician.fromMap(Map<String, dynamic> map, {required String id}) {
    final reader = MapReader(map, 'Clinician');
    return Clinician(
      id: id,
      facilityId: reader.string('facilityId'),
      facilityName: reader.string('facilityName'),
      departmentName: reader.string('departmentName'),
      fullName: reader.string('fullName'),
      roleTitle: reader.string('roleTitle'),
      specialty: reader.string('specialty'),
      bio: reader.string('bio'),
      avatarUrl: reader.string('avatarUrl'),
      acceptingTeleconsults: reader.boolean('acceptingTeleconsults'),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final String facilityId;
  final String facilityName;
  final String departmentName;
  final String fullName;

  /// Plain-English job title, for example "Physician assistant". Never a code
  /// such as "PA".
  final String roleTitle;
  final String specialty;
  final String bio;
  final String avatarUrl;
  final bool acceptingTeleconsults;

  /// Shown as "last updated".
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'facilityId': facilityId,
    'facilityName': facilityName,
    'departmentName': departmentName,
    'fullName': fullName,
    'roleTitle': roleTitle,
    'specialty': specialty,
    'bio': bio,
    'avatarUrl': avatarUrl,
    'acceptingTeleconsults': acceptingTeleconsults,
    'updatedAt': updatedAt,
  };
}
