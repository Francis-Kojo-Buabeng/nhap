import 'package:nhap/domain/models/appointment.dart';

/// A new request, and the server's answer to it.
typedef SentBooking = ({
  Appointment appointment,

  /// True when the server accepts the request, false when it refuses. Does not
  /// finish while there is no internet.
  Future<bool> isAccepted,
});

/// The patient's own booking requests.
///
/// A booking is a request, not a reserved slot: the app cannot see other
/// patients' bookings.
abstract interface class BookingRepository {
  /// Watches the patient's latest [limit] appointments, by appointment date
  /// with the latest first.
  ///
  /// Emits saved data first, so it works offline. Raise [limit] to load more.
  Stream<List<Appointment>> watchAppointments(
    String patientUid, {
    int limit = 20,
  });

  /// Saves a new `PENDING` request.
  ///
  /// The repository creates the ID and booking reference. It returns as soon as
  /// the request is saved on the device, without waiting for the server. Until
  /// the server accepts it, `isWaitingToSend` is true. If the server rejects
  /// it, the appointment disappears from [watchAppointments].
  ///
  /// Throws a `DataUnavailableException` when it cannot be saved at all.
  ///
  /// Check the roster and ask for consent before calling this.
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
  });

  /// Changes a `PENDING` or `CONFIRMED` appointment to `CANCELLED`.
  ///
  /// This is the only change a patient can make. Like [requestBooking], it does
  /// not wait for the server. Throws a [StateError] for any other status.
  Future<void> cancelBooking(Appointment appointment);
}
