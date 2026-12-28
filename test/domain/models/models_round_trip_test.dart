import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/appointment.dart';
import 'package:nhap/domain/models/chat_message.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/consultation_thread.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/referral.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/models/user_profile.dart';

typedef ToMap = Map<String, dynamic> Function(Map<String, dynamic> map);

final _created = DateTime.utc(2026, 11, 3, 9, 30);
final _updated = DateTime.utc(2026, 11, 4, 14, 5);

/// Checks that a map with every schema field survives `fromMap` then `toMap`.
///
/// Each value in [full] is different, so swapped fields are caught. Then each
/// field is removed in turn: [optional] fields must be left out of the result,
/// and all others must be reported by name.
void _testModel(
  String name,
  Map<String, dynamic> full,
  ToMap roundTrip, {
  Set<String> optional = const {},
}) {
  group(name, () {
    test('round-trips every schema field', () {
      expect(roundTrip(full), equals(full));
    });

    for (final key in full.keys) {
      final without = {...full}..remove(key);
      if (optional.contains(key)) {
        test('allows $key to be absent', () {
          expect(roundTrip(without), equals(without));
        });
      } else {
        test('rejects a missing $key', () {
          expect(
            () => roundTrip(without),
            throwsA(
              isA<FormatException>().having(
                (e) => e.message,
                'message',
                contains('"$key"'),
              ),
            ),
          );
        });
      }
    }
  });
}

final _facility = <String, dynamic>{
  'name': 'KNUST Hospital',
  'photoUrl': 'assets/images/knust.jpg',
  'aboutFullText': 'A university hospital in Kumasi.',
  'level': 'UNIVERSITY_HOSPITAL',
  'region': 'Ashanti',
  'district': 'Oforikrom',
  'address': 'University Road',
  'latitude': 6.6745,
  'longitude': -1.5716,
  'deskPhone': '0300000001',
  'whatsappPhone': '233300000002',
  'emergencyPhone': '0300000003',
  'nhisAccredited': true,
  'has24hrEmergency': false,
  'hasAmbulance': true,
  'availableBeds': 12,
  'operationalStatus': 'EQUIPMENT_DOWN',
  'averageRating': 4.5,
  'reviewCount': 31,
  'departments': [
    {
      'code': 'OPD',
      'label': 'General Outpatient Clinic',
      'iconKey': 'stethoscope',
    },
  ],
  'capabilities': ['Trauma', 'Laboratory'],
  'openingHours': [
    {'dayOfWeek': 1, 'startTime': '08:00', 'endTime': '16:00'},
    {'dayOfWeek': 6, 'startTime': '00:00', 'endTime': '24:00'},
  ],
  'updatedAt': _updated,
};

final _appointment = <String, dynamic>{
  'bookingReference': 'NHAP-8492',
  'patientUid': 'patient1',
  'facilityId': 'knust',
  'facilityName': 'KNUST Hospital',
  'clinicianId': 'clinician1',
  'clinicianName': 'Dr. Faustina Eshun',
  'departmentName': 'General Outpatient Clinic',
  'serviceName': 'Outpatient clinic',
  'appointmentDate': '2026-11-20',
  'timeSlot': '09:00 AM - 09:30 AM',
  'reason': 'Check-up',
  'nhisCovered': false,
  'estimatedCostGhs': 80.5,
  'status': 'PENDING',
  'createdAt': _created,
};

final _message = <String, dynamic>{
  'senderUid': 'patient1',
  'senderType': 'PATIENT',
  'msgType': 'VOICE_NOTE',
  'bodyText': '',
  'voiceNoteData': 'AAAA',
  'mediaDurationSec': 7,
  'isRead': false,
  'createdAt': _created,
};

void main() {
  _testModel(
    'Facility',
    _facility,
    (map) => Facility.fromMap(map, id: 'knust').toMap(),
  );

  _testModel('ServiceSchedule', {
    'departmentName': 'Maternity & Childbirth',
    'serviceName': 'Antenatal clinic',
    'iconKey': 'baby',
    'dayOfWeek': 2,
    'startTime': '08:00',
    'endTime': '16:00',
    'nhisCovered': true,
    'estimatedCostGhs': 50.0,
    'operationalStatus': 'LIMITED',
    'updatedAt': _updated,
  }, (map) => ServiceSchedule.fromMap(map, id: 'schedule1').toMap());

  _testModel(
    'FacilityReview',
    {
      'patientUid': 'patient1',
      'patientName': 'Ama Mensah',
      'rating': 4,
      'comment': 'Short wait.',
      'createdAt': _created,
    },
    (map) => FacilityReview.fromMap(map).toMap(),
    optional: {'createdAt'},
  );

  _testModel('Clinician', {
    'facilityId': 'knust',
    'facilityName': 'KNUST Hospital',
    'departmentName': 'General Outpatient Clinic',
    'fullName': 'Dr. Faustina Eshun',
    'roleTitle': 'Medical officer',
    'specialty': 'Family doctor',
    'bio': 'Sees adults and children.',
    'avatarUrl': 'assets/images/eshun.jpg',
    'acceptingTeleconsults': true,
    'updatedAt': _updated,
  }, (map) => Clinician.fromMap(map, id: 'clinician1').toMap());

  _testModel(
    'MonthShiftRoster',
    {
      'monthKey': '2026-11',
      'dailyCodes': {
        '01': 'WD',
        '02': 'MS',
        '03': 'AS',
        '04': 'NS',
        '05': 'OF',
        '06': 'HO',
        '07': 'LV',
        '08': 'NA',
      },
      'updatedAt': _updated,
    },
    (map) => MonthShiftRoster.fromMap(map, clinicianId: 'clinician1').toMap(),
  );

  _testModel(
    'Appointment',
    _appointment,
    (map) => Appointment.fromMap(map, id: 'appointment1').toMap(),
    optional: {
      'serviceName',
      'clinicianId',
      'clinicianName',
      'reason',
      'createdAt',
    },
  );

  _testModel(
    'ConsultationThread',
    {
      'patientUid': 'patient1',
      'patientName': 'Ama Mensah',
      'clinicianId': 'clinician1',
      'clinicianName': 'Dr. Faustina Eshun',
      'clinicianAvatarUrl': 'assets/images/eshun.jpg',
      'facilityId': 'knust',
      'facilityName': 'KNUST Hospital',
      'jitsiRoomName': 'room-7f3a',
      'isBlockedByClinician': false,
      'lastMessagePreview': 'Hello',
      'lastMessageAt': _updated,
    },
    (map) => ConsultationThread.fromMap(map, id: 'patient1_clinician1').toMap(),
    optional: {'lastMessageAt'},
  );

  _testModel(
    'ChatMessage',
    _message,
    (map) => ChatMessage.fromMap(map, id: 'message1').toMap(),
    optional: {'voiceNoteData', 'mediaDurationSec', 'createdAt'},
  );

  _testModel('KnowledgePack', {
    'kind': 'EMERGENCY',
    'sortOrder': 7,
    'category': 'Maternal & Child',
    'title': 'Child fever',
    'summary': 'What to do first.',
    'steps': [
      {'title': 'One', 'text': 'Step one'},
      {'title': 'Two', 'text': 'Step two'},
    ],
    'warningText': 'When to get help.',
    'sources': [
      {'name': 'Source one', 'url': 'https://example.com/fever'},
    ],
    'keywords': ['fever', 'hot'],
    'audioAssets': {
      'en': 'assets/audio/fever_en.mp3',
      'tw': 'assets/audio/fever_tw.mp3',
    },
    'updatedAt': _updated,
  }, (map) => KnowledgePack.fromMap(map, id: 'fever').toMap());

  _testModel('Referral', {
    'patientUid': 'patient1',
    'referringFacilityId': 'prestea',
    'referringFacilityName': 'Prestea Government Hospital',
    'destinationFacilityId': 'effia',
    'destinationFacilityName': 'Effia Nkwanta Regional Hospital',
    'departmentName': 'Maternity & Childbirth',
    'urgency': 'URGENT',
    'reasonPlain': 'Needs a specialist check.',
    'status': 'ISSUED',
    'createdAt': _created,
    'updatedAt': _updated,
  }, (map) => Referral.fromMap(map, id: 'referral1').toMap());

  _testModel('EmergencyNumber', {
    'code': 'AMBULANCE',
    'label': 'Ambulance',
    'number': '193',
  }, (map) => EmergencyNumber.fromMap(map).toMap());

  _testModel('EmergencyNumberList', {
    'numbers': [
      {'code': 'AMBULANCE', 'label': 'Ambulance', 'number': '193'},
      {'code': 'POLICE', 'label': 'Police', 'number': '191'},
    ],
    'updatedAt': _updated,
  }, (map) => EmergencyNumberList.fromMap(map).toMap());

  _testModel(
    'UserProfile',
    {
      'fullName': 'Ama Mensah',
      'email': 'ama@example.com',
      'phoneNumber': '0240000000',
      'nhisNumber': '12345678',
      'preferredLanguage': 'tw',
      'fcmToken': 'token1',
      'createdAt': _created,
    },
    (map) => UserProfile.fromMap(map, uid: 'patient1').toMap(),
    optional: {'phoneNumber', 'nhisNumber', 'fcmToken', 'createdAt'},
  );

  group('Values outside the schema fields', () {
    test('IDs come from the document path', () {
      expect(Facility.fromMap(_facility, id: 'knust').id, 'knust');
      expect(
        MonthShiftRoster.fromMap({
          'monthKey': '2026-11',
          'dailyCodes': <String, String>{},
          'updatedAt': _updated,
        }, clinicianId: 'clinician1').clinicianId,
        'clinician1',
      );
    });

    test('isWaitingToSend is false unless the data layer sets it', () {
      expect(Appointment.fromMap(_appointment, id: 'a').isWaitingToSend, false);
      expect(
        Appointment.fromMap(
          _appointment,
          id: 'a',
          isWaitingToSend: true,
        ).isWaitingToSend,
        true,
      );
      expect(
        ChatMessage.fromMap(
          _message,
          id: 'm',
          isWaitingToSend: true,
        ).isWaitingToSend,
        true,
      );
    });
  });

  group('Facility level', () {
    test('an unknown level becomes other, so the facility still shows', () {
      final facility = Facility.fromMap({
        ..._facility,
        'level': 'A_NEW_LEVEL',
      }, id: 'knust');

      expect(facility.level, FacilityLevel.other);
    });

    test('every level survives a round trip', () {
      for (final level in FacilityLevel.values) {
        final map = {..._facility, 'level': level.wireValue};
        expect(Facility.fromMap(map, id: 'knust').level, level);
      }
    });
  });

  test('lists cannot be changed, even through the original list', () {
    final numbers = [
      const EmergencyNumber(code: 'FIRE', label: 'Fire', number: '192'),
    ];
    final list = EmergencyNumberList(numbers: numbers, updatedAt: _updated);
    numbers.clear();

    expect(list.numbers, hasLength(1));
    expect(list.numbers.clear, throwsUnsupportedError);
  });

  test('bundled JSON dates are read from ISO 8601 text', () {
    final facility = Facility.fromMap({
      ..._facility,
      'updatedAt': '2026-11-04T14:05:00Z',
    }, id: 'knust');

    expect(facility.updatedAt, _updated);
  });
}
