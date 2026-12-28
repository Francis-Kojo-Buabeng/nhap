import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/booking/booking_plan.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// Who the patient wants to see. No [clinicianId] means anyone in the
/// department.
typedef BookingTarget = ({
  String facilityId,
  String department,
  String? clinicianId,
});

typedef BookingData = ({
  List<Clinician> staff,
  RosterGuard guard,

  /// Only the ones that can be booked.
  List<ServiceSchedule> services,
});

/// Everything needed to offer days in one month. Reads only the rosters of the
/// people who can be booked. Fails when services or staff are not saved and the
/// server cannot answer.
final bookingDataProvider = FutureProvider.autoDispose
    .family<BookingData, ({BookingTarget target, String monthKey})>((
      ref,
      key,
    ) async {
      final (:facilityId, :department, :clinicianId) = key.target;
      final isClosed = ref.watch(
        facilityProvider(facilityId).select(
          (facility) => facility?.operationalStatus == OperationalStatus.closed,
        ),
      );
      final (services, clinicians) = await (
        ref.watch(servicesProvider(facilityId).future),
        ref.watch(cliniciansProvider(facilityId).future),
      ).wait;
      final staff = [
        for (final clinician in clinicians)
          if (clinician.departmentName == department &&
              (clinicianId == null || clinician.id == clinicianId))
            clinician,
      ];
      final months = await Future.wait([
        for (final clinician in staff)
          ref.watch(
            clinicianMonthProvider((
              clinicianId: clinician.id,
              monthKey: key.monthKey,
            )).future,
          ),
      ]);
      return (
        staff: staff,
        guard: RosterGuard(months),
        services: [
          for (final service in services)
            if (!isClosed &&
                service.departmentName == department &&
                isBookable(service))
              service,
        ],
      );
    });

/// The words for "no particular person". Some clinics have no doctor.
String anyoneText(List<Clinician> staff) =>
    staff.any(isDoctor) ? 'Any available doctor' : 'Anyone available';
