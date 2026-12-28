import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/data/firebase/firestore_booking_repository.dart';
import 'package:nhap/domain/models/appointment.dart';
import 'package:nhap/domain/repositories/booking_repository.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/features/booking/time_slot.dart';

import '../support/fakes.dart';

void main() {
  late FakeDocumentStore store;
  late FirestoreBookingRepository repository;

  setUp(() {
    store = FakeDocumentStore();
    repository = FirestoreBookingRepository(store: store);
  });

  Future<SentBooking> book({
    String uid = 'ama',
    String date = '2026-12-31',
    String? reason,
  }) => repository.requestBooking(
    patientUid: uid,
    facilityId: 'knust',
    facilityName: 'KNUST Hospital',
    departmentName: 'General outpatient',
    serviceName: 'Outpatient clinic',
    appointmentDate: date,
    timeSlot: timeSlotText(9 * 60),
    nhisCovered: true,
    estimatedCostGhs: 20,
    reason: reason,
  );

  test('saves a PENDING request with a new ID and reference', () async {
    final first = await book(reason: ' Headache ');
    final second = await book();
    final saved = store.cache['appointments/${first.appointment.id}']!;
    expect(saved['status'], 'PENDING');
    expect(saved['reason'], 'Headache');
    expect(saved['serviceName'], 'Outpatient clinic');
    expect(saved['bookingReference'], matches(r'^NHAP-\d{6}$'));
    expect(saved, isNot(contains('createdAt'))); // The server sets it.
    expect(first.appointment.id, hasLength(20));
    expect(first.appointment.id, isNot(second.appointment.id));
    expect(first.appointment.isWaitingToSend, isTrue);
  });

  test('leaves out a blank reason, which the rules would refuse', () async {
    final booking = await book(reason: '  ');
    expect(
      store.cache['appointments/${booking.appointment.id}'],
      isNot(contains('reason')),
    );
  });

  test('passes on the server\'s answer', () async {
    final accepted = await book();
    store.answerWrites(isAccepted: true);
    expect(await accepted.isAccepted, isTrue);
    final refused = await book();
    store.answerWrites(isAccepted: false);
    expect(await refused.isAccepted, isFalse);
  });

  test('says so when nothing can be saved', () {
    store.isAvailable = false;
    expect(book(), throwsA(isA<DataUnavailableException>()));
  });

  test('watches own visits, latest first, until they are sent', () async {
    await book(date: '2026-12-30');
    await book(date: '2027-01-05');
    await book(uid: 'kofi');
    final seen = <List<(String, bool)>>[];
    final watching = repository.watchAppointments('ama').listen((list) {
      seen.add([for (final a in list) (a.appointmentDate, a.isWaitingToSend)]);
    });
    await pumpEventQueue();
    store.answerWrites(isAccepted: true);
    await pumpEventQueue();
    await watching.cancel();
    expect(seen, [
      [('2027-01-05', true), ('2026-12-30', true)],
      [('2027-01-05', false), ('2026-12-30', false)],
    ]);
  });

  test('cancels only a pending or confirmed visit', () async {
    final booking = (await book()).appointment;
    await repository.cancelBooking(booking);
    final path = 'appointments/${booking.id}';
    expect(store.cache[path]!['status'], 'CANCELLED');
    final cancelled = Appointment.fromMap(store.cache[path]!, id: booking.id);
    expect(repository.cancelBooking(cancelled), throwsStateError);
  });

  test('time slots are saved one way and shown another', () {
    expect(timeSlotText(9 * 60), '09:00 AM - 09:30 AM');
    expect(timeSlotText(11 * 60 + 30), '11:30 AM - 12:00 PM');
    expect(timeSlotText(12 * 60), '12:00 PM - 12:30 PM');
    expect(startOfSlot('09:00 AM - 09:30 AM'), '9:00 am');
    expect(startOfSlot('12:30 PM - 01:00 PM'), '12:30 pm');
  });
}
