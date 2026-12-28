import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/nhis_cost_label.dart';
import 'package:nhap/features/hospital/reviews_screen.dart';
import 'package:nhap/features/hospital/services_tab.dart';

import '../../support/app.dart';
import '../../support/fakes.dart';

const _departments = [
  FacilityDepartment(code: 'OPD', label: 'General outpatient', iconKey: ''),
  FacilityDepartment(code: 'EYE', label: 'Eye care', iconKey: 'eye'),
];

final _knust = buildFacility('KNUST', departments: _departments);

final _services = [
  buildService('Eye test'),
  buildService(
    'Work medical',
    departmentName: 'General outpatient',
    nhisCovered: false,
    estimatedCostGhs: 150,
  ),
  buildService('Eye test', dayOfWeek: 2),
];

Future<List<String>> _open(
  WidgetTester tester,
  FakeFacilityRepository facilities, {
  FakeAuthRepository? auth,
}) async {
  final links = await pumpApp(
    tester,
    facilities: facilities,
    position: kumasi,
    auth: auth,
  );
  await tester.scrollUntilVisible(
    find.text('KNUST'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tapOn(tester, find.text('KNUST'));
  return links;
}

void main() {
  test('the cost label never says co-pay', () {
    expect(
      nhisCostLabel(nhisCovered: true, estimatedCostGhs: 20),
      'NHIS covered',
    );
    expect(
      nhisCostLabel(nhisCovered: false, estimatedCostGhs: 20),
      'Not covered by NHIS, estimated cost GH₵ 20',
    );
    expect(cedis(20.5), 'GH₵ 20.50');
  });

  test('the average comes from the reviews', () {
    expect(averageRating([]), isNull);
    final reviews = [buildReview('Ama', 5), buildReview('Yaw', 4)];
    expect(averageRating(reviews), 4.5);
    expect(summaryOf(reviews), '4.5 out of 5, from 2 reviews');
    expect(summaryOf([]), 'No reviews yet');
    expect(
      summaryOf(List.filled(maxReviews, buildReview('Ama', 3))),
      contains('the latest 20 reviews'),
    );
  });

  test('hours in plain words', () {
    expect(hoursText(buildService('a')), '8:00 am to 5:00 pm');
    expect(
      hoursText(buildService('a', startTime: '00:00', endTime: '24:00')),
      'Day and night',
    );
    expect(hoursText(buildService('a', endTime: 'x')), 'Hours not listed');
  });

  test('services follow the department order, and say what is closed', () {
    final monday = servicesOn(1, _services, _departments);
    expect(monday.open.map((s) => s.serviceName), ['Work medical', 'Eye test']);
    expect(monday.closed, isEmpty);
    final tuesday = servicesOn(2, _services, _departments);
    expect(tuesday.closed.map((d) => d.label), ['General outpatient']);
  });

  test('a service is open only inside its hours today', () {
    String status(
      int hour, {
      int day = 1,
      OperationalStatus service = OperationalStatus.open,
      OperationalStatus hospital = OperationalStatus.open,
    }) => serviceStatus(
      buildService('a', dayOfWeek: day, operationalStatus: service),
      buildFacility('a', operationalStatus: hospital),
      DateTime.utc(2026, 12, 28, hour),
    ).$1;
    expect(status(8), 'Open');
    expect(status(7), 'Closed now');
    expect(status(17), 'Closed now');
    expect(status(17, day: 2), 'Open');
    expect(status(9, service: OperationalStatus.limited), 'Limited');
    expect(
      status(9, service: OperationalStatus.equipmentDown),
      'Equipment down',
    );
    expect(status(9, hospital: OperationalStatus.closed), 'Closed');
  });

  testWidgets('services start on today, and another day can be picked', (
    tester,
  ) async {
    useTallPhone(tester);
    final links = await _open(
      tester,
      FakeFacilityRepository(facilities: [_knust], services: _services),
    );
    expect(find.text('Eye test'), findsOneWidget);
    expect(find.textContaining('estimated cost GH₵ 150'), findsOneWidget);
    expect(find.textContaining('Last updated'), findsOneWidget);
    await tapOn(tester, find.text('Tue'));
    expect(find.text('Closed on Tuesdays'), findsOneWidget);
    await tapOn(tester, find.text('WhatsApp'));
    expect(links, ['https://wa.me/233300000012']);
  });

  testWidgets('with nothing saved it says so, and Try again loads them', (
    tester,
  ) async {
    useTallPhone(tester);
    final facilities = FakeFacilityRepository(facilities: [_knust]);
    final auth = FakeAuthRepository(isOnline: false);
    final links = await _open(tester, facilities, auth: auth);
    expect(
      find.text('Services are not saved on this phone yet'),
      findsOneWidget,
    );
    await tapOn(tester, find.text('Call desk'));
    expect(links, ['tel:0300000011']);
    facilities.services = _services;
    auth.isOnline = true;
    await tapOn(tester, find.text('Try again'));
    expect(find.text('Eye test'), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('services load by themselves once the guest is signed in', (
    tester,
  ) async {
    useTallPhone(tester);
    final facilities = FakeFacilityRepository(facilities: [_knust]);
    final auth = FakeAuthRepository(isOnline: false);
    await _open(tester, facilities, auth: auth);
    facilities.services = _services;
    auth.isOnline = true;
    await auth.signInAsGuest();
    await tester.pumpAndSettle();
    expect(find.text('Eye test'), findsOneWidget);
  });

  testWidgets('About shows the reviews and their average', (tester) async {
    useTallPhone(tester);
    await _open(
      tester,
      FakeFacilityRepository(
        facilities: [_knust],
        reviews: [buildReview('Ama', 5), buildReview('Yaw', 4)],
      ),
    );
    await tapOn(tester, find.text('About'));
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('24-hour emergency'), findsOneWidget);
    await tapOn(tester, find.text('Patient reviews'));
    expect(find.text('Comment by Ama'), findsOneWidget);
    await tapOn(tester, find.text('Sign in to write a review'));
    expect(find.textContaining('Accounts are not ready yet'), findsOneWidget);
  });

  testWidgets('every tab fits a small phone with large text', (tester) async {
    useSmallPhoneWithLargeText(tester);
    final semantics = tester.ensureSemantics();
    await _open(
      tester,
      FakeFacilityRepository(
        facilities: [_knust],
        services: _services,
        reviews: [buildReview('Ama', 5)],
      ),
    );
    await expectAccessible(tester);
    Future<void> scrollTo(String text) => tester.scrollUntilVisible(
      find.text(text),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await scrollTo('Eye test');
    await expectAccessible(tester);
    await tapOn(tester, find.text('About', skipOffstage: false));
    await scrollTo('Patient reviews');
    await expectAccessible(tester);
    await tapOn(tester, find.text('Patient reviews'));
    await expectAccessible(tester);
    semantics.dispose();
  });
}
