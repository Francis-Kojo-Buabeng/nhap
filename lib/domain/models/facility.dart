import 'package:nhap/domain/models/map_reader.dart';
import 'package:nhap/domain/models/operational_status.dart';

/// The kind of facility.
enum FacilityLevel implements WireEnum {
  districtHospital('DISTRICT_HOSPITAL'),
  universityHospital('UNIVERSITY_HOSPITAL'),
  regionalHospital('REGIONAL_HOSPITAL'),
  chps('CHPS');

  const FacilityLevel(this.wireValue);

  @override
  final String wireValue;
}

/// One entry in [Facility.departments].
class FacilityDepartment {
  const FacilityDepartment({
    required this.code,
    required this.label,
    required this.iconKey,
  });

  factory FacilityDepartment.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'FacilityDepartment');
    return FacilityDepartment(
      code: reader.string('code'),
      label: reader.string('label'),
      iconKey: reader.string('iconKey'),
    );
  }

  final String code;

  /// Plain-English name. Never show [code] alone.
  final String label;
  final String iconKey;

  Map<String, dynamic> toMap() => {
    'code': code,
    'label': label,
    'iconKey': iconKey,
  };
}

/// A hospital or clinic: `facilities/{facilityId}`.
class Facility {
  Facility({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.aboutFullText,
    required this.level,
    required this.region,
    required this.district,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.deskPhone,
    required this.whatsappPhone,
    required this.emergencyPhone,
    required this.nhisAccredited,
    required this.has24hrEmergency,
    required this.hasAmbulance,
    required this.availableBeds,
    required this.operationalStatus,
    required this.averageRating,
    required this.reviewCount,
    required List<FacilityDepartment> departments,
    required this.updatedAt,
  }) : departments = List.unmodifiable(departments);

  factory Facility.fromMap(Map<String, dynamic> map, {required String id}) {
    final reader = MapReader(map, 'Facility');
    return Facility(
      id: id,
      name: reader.string('name'),
      photoUrl: reader.string('photoUrl'),
      aboutFullText: reader.string('aboutFullText'),
      level: reader.enumValue('level', FacilityLevel.values),
      region: reader.string('region'),
      district: reader.string('district'),
      address: reader.string('address'),
      latitude: reader.decimal('latitude'),
      longitude: reader.decimal('longitude'),
      deskPhone: reader.string('deskPhone'),
      whatsappPhone: reader.string('whatsappPhone'),
      emergencyPhone: reader.string('emergencyPhone'),
      nhisAccredited: reader.boolean('nhisAccredited'),
      has24hrEmergency: reader.boolean('has24hrEmergency'),
      hasAmbulance: reader.boolean('hasAmbulance'),
      availableBeds: reader.integer('availableBeds'),
      operationalStatus: reader.enumValue(
        'operationalStatus',
        OperationalStatus.values,
      ),
      averageRating: reader.decimal('averageRating'),
      reviewCount: reader.integer('reviewCount'),
      departments: reader
          .mapList('departments')
          .map(FacilityDepartment.fromMap)
          .toList(),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final String name;
  final String photoUrl;
  final String aboutFullText;
  final FacilityLevel level;
  final String region;
  final String district;
  final String address;
  final double latitude;
  final double longitude;
  final String deskPhone;
  final String whatsappPhone;
  final String emergencyPhone;
  final bool nhisAccredited;
  final bool has24hrEmergency;
  final bool hasAmbulance;
  final int availableBeds;
  final OperationalStatus operationalStatus;
  final double averageRating;
  final int reviewCount;
  final List<FacilityDepartment> departments;

  /// Shown as "last updated", and used to pick the newer of the bundled and
  /// saved copies.
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'name': name,
    'photoUrl': photoUrl,
    'aboutFullText': aboutFullText,
    'level': level.wireValue,
    'region': region,
    'district': district,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'deskPhone': deskPhone,
    'whatsappPhone': whatsappPhone,
    'emergencyPhone': emergencyPhone,
    'nhisAccredited': nhisAccredited,
    'has24hrEmergency': has24hrEmergency,
    'hasAmbulance': hasAmbulance,
    'availableBeds': availableBeds,
    'operationalStatus': operationalStatus.wireValue,
    'averageRating': averageRating,
    'reviewCount': reviewCount,
    'departments': [for (final item in departments) item.toMap()],
    'updatedAt': updatedAt,
  };
}
