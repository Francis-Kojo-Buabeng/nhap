import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/search_facilities.dart';

import '../../support/fakes.dart';

const _mondayMorning = [
  OpeningHours(dayOfWeek: 1, startTime: '08:00', endTime: '16:00'),
];
final _monday9am = DateTime.utc(2026, 12, 28, 9);
final _monday9pm = DateTime.utc(2026, 12, 28, 21);

void main() {
  final effia = buildFacility(
    'effia',
    name: 'Effia Nkwanta Regional Hospital',
    address: 'Sekondi-Takoradi',
    district: 'Effia-Kwesimintsim',
  );

  for (final query in [
    '',
    '  ',
    'effia',
    'TAKORADI',
    'kwesimintsim',
    'ashanti',
    'Ashanti Region',
    'effia-kwesimintsim district',
    'regional takoradi ',
  ]) {
    test('"$query" finds the hospital', () {
      expect(matchesFacility(effia, query), isTrue);
    });
  }

  test('every word must match', () {
    expect(matchesFacility(effia, 'effia kumasi'), isFalse);
  });

  test('status never says Open outside opening hours', () {
    String status(OperationalStatus status, DateTime now) => statusOf(
      buildFacility(
        'a',
        operationalStatus: status,
        openingHours: _mondayMorning,
      ),
      now,
    ).$1;
    expect(status(OperationalStatus.open, _monday9am), 'Open');
    expect(status(OperationalStatus.limited, _monday9am), 'Limited');
    expect(
      status(OperationalStatus.equipmentDown, _monday9am),
      'Equipment down',
    );
    expect(status(OperationalStatus.open, _monday9pm), 'Closed now');
    expect(status(OperationalStatus.closed, _monday9am), 'Closed');
  });

  test('a hospital that is shut never shows its hours', () {
    final shut = buildFacility(
      'a',
      operationalStatus: OperationalStatus.closed,
      openingHours: _mondayMorning,
    );
    expect(hoursOf(shut, _monday9am).label, 'Closed');
  });

  test('ratings', () {
    String rating(double average, int count) => ratingOf(
      buildFacility('a', averageRating: average, reviewCount: count),
    );
    expect(rating(4, 31), '4.0 (31 reviews)');
    expect(rating(3, 1), '3.0 (1 review)');
    expect(rating(0, 0), 'No reviews yet');
  });

  test('one last updated line uses the oldest date', () {
    final old = DateTime.utc(2026, 1, 1);
    expect(
      oldestUpdate([
        (facility: buildFacility('new'), distanceKm: null),
        (facility: buildFacility('old', updatedAt: old), distanceKm: null),
      ]),
      old,
    );
    expect(oldestUpdate(const []), isNull);
  });
}
