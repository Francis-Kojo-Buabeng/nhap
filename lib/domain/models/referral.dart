import 'package:nhap/domain/models/map_reader.dart';

/// How soon the patient should be seen.
enum ReferralUrgency implements WireEnum {
  routine('ROUTINE'),
  urgent('URGENT'),
  emergency('EMERGENCY');

  const ReferralUrgency(this.wireValue);

  @override
  final String wireValue;
}

/// Where a referral has got to.
enum ReferralStatus implements WireEnum {
  issued('ISSUED'),
  accepted('ACCEPTED'),
  completed('COMPLETED'),
  expired('EXPIRED');

  const ReferralStatus(this.wireValue);

  @override
  final String wireValue;
}

/// A referral issued to the patient: `referrals/{referralId}`.
///
/// Read-only in the app. [toMap] exists for tests and local copies, never for
/// a Firestore write.
class Referral {
  const Referral({
    required this.id,
    required this.patientUid,
    required this.referringFacilityId,
    required this.referringFacilityName,
    required this.destinationFacilityId,
    required this.destinationFacilityName,
    required this.departmentName,
    required this.urgency,
    required this.reasonPlain,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Referral.fromMap(Map<String, dynamic> map, {required String id}) {
    final reader = MapReader(map, 'Referral');
    return Referral(
      id: id,
      patientUid: reader.string('patientUid'),
      referringFacilityId: reader.string('referringFacilityId'),
      referringFacilityName: reader.string('referringFacilityName'),
      destinationFacilityId: reader.string('destinationFacilityId'),
      destinationFacilityName: reader.string('destinationFacilityName'),
      departmentName: reader.string('departmentName'),
      urgency: reader.enumValue('urgency', ReferralUrgency.values),
      reasonPlain: reader.string('reasonPlain'),
      status: reader.enumValue('status', ReferralStatus.values),
      createdAt: reader.date('createdAt'),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final String patientUid;
  final String referringFacilityId;
  final String referringFacilityName;
  final String destinationFacilityId;
  final String destinationFacilityName;
  final String departmentName;
  final ReferralUrgency urgency;

  /// Health information: never log it.
  final String reasonPlain;
  final ReferralStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'patientUid': patientUid,
    'referringFacilityId': referringFacilityId,
    'referringFacilityName': referringFacilityName,
    'destinationFacilityId': destinationFacilityId,
    'destinationFacilityName': destinationFacilityName,
    'departmentName': departmentName,
    'urgency': urgency.wireValue,
    'reasonPlain': reasonPlain,
    'status': status.wireValue,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
