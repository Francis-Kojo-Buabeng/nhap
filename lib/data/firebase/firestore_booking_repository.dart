import 'dart:async';
import 'dart:math';

import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/parse_documents.dart';
import 'package:nhap/domain/models/appointment.dart';
import 'package:nhap/domain/repositories/booking_repository.dart';

/// Booking requests in Firestore, which keeps them on the phone until they can
/// be sent. The reason for a visit is health information: never log it.
class FirestoreBookingRepository implements BookingRepository {
  FirestoreBookingRepository({required this._store});

  final DocumentStore _store;
  final _random = Random.secure();

  @override
  Stream<List<Appointment>> watchAppointments(
    String patientUid, {
    int limit = 20,
  }) => _store
      .watch(
        'appointments',
        field: 'patientUid', // The rules refuse a query without it.
        isEqualTo: patientUid,
        highestFirstBy: 'appointmentDate',
        limit: limit,
      )
      .map(
        (watched) => [
          for (final (:document, :isPending) in watched)
            ...parseDocuments(
              [document],
              (document) => Appointment.fromMap(
                document.data,
                id: document.id,
                isWaitingToSend: isPending,
              ),
            ),
        ],
      );

  @override
  Future<SentBooking> requestBooking({
    required String patientUid,
    required String facilityId,
    required String facilityName,
    required String departmentName,
    required String appointmentDate,
    required String timeSlot,
    required bool nhisCovered,
    required double estimatedCostGhs,
    String? serviceName,
    String? clinicianId,
    String? clinicianName,
    String? reason,
  }) async {
    final appointment = Appointment(
      id: _newId(),
      // Six digits, because four would soon repeat. Nothing depends on it being
      // unique: the document has its own ID.
      bookingReference: 'NHAP-${100000 + _random.nextInt(900000)}',
      patientUid: patientUid,
      facilityId: facilityId,
      facilityName: facilityName,
      clinicianId: clinicianId,
      clinicianName: clinicianName,
      departmentName: departmentName,
      serviceName: serviceName,
      appointmentDate: appointmentDate,
      timeSlot: timeSlot,
      // The rules refuse empty text, so leave it out.
      reason: reason == null || reason.trim().isEmpty ? null : reason.trim(),
      nhisCovered: nhisCovered,
      estimatedCostGhs: estimatedCostGhs,
      status: AppointmentStatus.pending,
      isWaitingToSend: true,
    );
    final answer = Completer<bool>();
    await _store.set(
      'appointments/${appointment.id}',
      appointment.toMap(),
      serverTimeField: 'createdAt',
      onAnswer: ({required isAccepted}) => answer.complete(isAccepted),
    );
    return (appointment: appointment, isAccepted: answer.future);
  }

  @override
  Future<void> cancelBooking(Appointment appointment) async {
    if (appointment.status != AppointmentStatus.pending &&
        appointment.status != AppointmentStatus.confirmed) {
      throw StateError('Only a pending or confirmed visit can be cancelled');
    }
    await _store.update('appointments/${appointment.id}', {
      'status': AppointmentStatus.cancelled.wireValue,
    });
  }

  /// Made on the phone, so it works offline. As long as Firestore's own IDs.
  String _newId() {
    const letters =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    return [
      for (var i = 0; i < 20; i++) letters[_random.nextInt(letters.length)],
    ].join();
  }
}
