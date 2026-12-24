import 'package:nhap/domain/models/map_reader.dart';
import 'package:nhap/domain/models/operational_status.dart';

/// The kind of facility.
enum FacilityLevel implements WireEnum {
  districtHospital('DISTRICT_HOSPITAL'),
  universityHospital('UNIVERSITY_HOSPITAL'),
  regionalHospital('REGIONAL_HOSPITAL'),
  communityHospital('COMMUNITY_HOSPITAL'),
  polyclinic('POLYCLINIC'),
  healthCentre('HEALTH_CENTRE'),
  chps('CHPS'),

  /// Also used for a value this version of the app does not know, so a new kind
  /// of facility never disappears from the hospital list or SOS.
  other('OTHER');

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

/// One entry in [Facility.openingHours].
class OpeningHours {
  const OpeningHours({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory OpeningHours.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'OpeningHours');
    return OpeningHours(
      dayOfWeek: reader.integer('dayOfWeek'),
      startTime: reader.string('startTime'),
      endTime: reader.string('endTime'),
    );
  }

  /// 1 = Monday to 7 = Sunday, the same as [DateTime.weekday].
  final int dayOfWeek;

  /// 24-hour "HH:mm".
  final String startTime;

  /// 24-hour "HH:mm". "00:00" to "24:00" means open all day.
  final String endTime;

  Map<String, dynamic> toMap() => {
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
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
    required List<String> capabilities,
    required List<OpeningHours> openingHours,
    required this.updatedAt,
  }) : departments = List.unmodifiable(departments),
       capabilities = List.unmodifiable(capabilities),
       openingHours = List.unmodifiable(openingHours);

  factory Facility.fromMap(Map<String, dynamic> map, {required String id}) {
    final reader = MapReader(map, 'Facility');
    return Facility(
      id: id,
      name: reader.string('name'),
      photoUrl: reader.string('photoUrl'),
      aboutFullText: reader.string('aboutFullText'),
      level: reader.enumValue(
        'level',
        FacilityLevel.values,
        orElse: FacilityLevel.other,
      ),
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
      capabilities: reader.stringList('capabilities'),
      openingHours: reader
          .mapList('openingHours')
          .map(OpeningHours.fromMap)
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

  /// Plain-English extras such as "Trauma". Does not repeat [has24hrEmergency]
  /// or [hasAmbulance].
  final List<String> capabilities;

  /// A day with no entry is closed. Used for "Closes 4:00 pm" without loading
  /// the service schedules, so it works on a first launch with no internet.
  final List<OpeningHours> openingHours;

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
    'capabilities': capabilities,
    'openingHours': [for (final item in openingHours) item.toMap()],
    'updatedAt': updatedAt,
  };
}
