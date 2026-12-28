import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/booking/booking_heading.dart';
import 'package:nhap/features/booking/booking_plan.dart';
import 'package:nhap/features/booking/booking_providers.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// Booking step 1: one doctor, or anyone in a department.
class ChooseDoctorScreen extends ConsumerWidget {
  const ChooseDoctorScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = ref.watch(facilityProvider(facilityId));
    final services = ref.watch(servicesProvider(facilityId));
    final clinicians = ref.watch(cliniciansProvider(facilityId));
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 10),
              children: [
                // Scrolls, so large text leaves room for the list.
                ScreenHeader(
                  title: 'Who do you want to see?',
                  subtitle: 'Step 1 of 3: ${facility?.name ?? 'Hospital'}',
                ),
                const SizedBox(height: 10),
                if ((services.value, clinicians.value) case (
                  final services?,
                  final clinicians?,
                ))
                  ..._departments(services, clinicians, facility)
                else if (services.isLoading || clinicians.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  NotSavedCard(
                    what: 'Doctors',
                    onRetry: () {
                      ref
                        ..invalidate(servicesProvider(facilityId))
                        ..invalidate(cliniciansProvider(facilityId));
                    },
                  ),
                if (facility != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: OutlinedButton(
                      onPressed: () =>
                          callNumber(context, ref, facility.deskPhone),
                      child: const Text('Call desk'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _departments(
    List<ServiceSchedule> services,
    List<Clinician> clinicians,
    Facility? facility,
  ) {
    final isClosed = facility?.operationalStatus == OperationalStatus.closed;
    final bookable = <Widget>[];
    final others = <Widget>[];
    for (final MapEntry(key: department, value: staff) in byDepartment(
      clinicians,
      facility,
    ).entries) {
      final offered = services.where(
        (service) => service.departmentName == department,
      );
      if (!isClosed && offered.any(isBookable)) {
        bookable.addAll([
          BookingHeading(department),
          for (final clinician in staff) _DoctorCard(clinician),
          if (staff.length > 1) _AnyoneCard(facilityId, department, staff),
        ]);
      } else {
        final isAlwaysOpen =
            !isClosed &&
            offered.any(
              (service) =>
                  isRoundTheClock(service) &&
                  service.operationalStatus == OperationalStatus.open,
            );
        others.add(
          InfoCard(
            title: department,
            details: isAlwaysOpen
                ? 'Open day and night. No booking needed.'
                : 'Not taking bookings now. Call the desk to ask.',
          ),
        );
      }
    }
    return [
      ...bookable,
      if (others.isNotEmpty) ...[
        const BookingHeading('Not booked in the app'),
        ...others,
      ],
      if (bookable.isEmpty && others.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text('No doctors are listed. Call the desk to ask.'),
        ),
    ];
  }
}

class _DoctorCard extends ConsumerWidget {
  const _DoctorCard(this.clinician);

  final Clinician clinician;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(ghanaTimeProvider);
    final month = ref
        .watch(
          clinicianMonthProvider((
            clinicianId: clinician.id,
            monthKey: monthKeyOf(now),
          )),
        )
        .value;
    final shift = month == null
        ? null
        : RosterGuard([month]).shiftOn(clinician.id, now);
    final isOn = shift != null && isOnDuty(shift);
    return InfoCard(
      title: clinician.fullName,
      details: switch (shift) {
        null => 'Checking today\'s shift',
        KnownShift() => isOn ? 'On duty today' : 'Off today',
        _ => dutyText(shift).$1,
      },
      trailing: shift is KnownShift
          ? ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 112),
              child: IntrinsicWidth(
                child: StatusText(
                  shiftName(shift.code),
                  color: isOn ? AppColors.onDuty : AppColors.secondary,
                ),
              ),
            )
          : null,
      onTap: () => unawaited(
        context.push(
          AppRoutes.bookDate(
            clinician.facilityId,
            department: clinician.departmentName,
            clinicianId: clinician.id,
          ),
        ),
      ),
    );
  }
}

class _AnyoneCard extends StatelessWidget {
  const _AnyoneCard(this.facilityId, this.department, this.staff);

  final String facilityId;
  final String department;
  final List<Clinician> staff;

  @override
  Widget build(BuildContext context) => InfoCard(
    title: anyoneText(staff),
    details: 'Earliest date',
    onTap: () => unawaited(
      context.push(AppRoutes.bookDate(facilityId, department: department)),
    ),
  );
}
