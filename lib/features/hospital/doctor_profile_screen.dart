import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/hospital/shift_text.dart';

/// One doctor, with this week's shifts.
class DoctorProfileScreen extends ConsumerWidget {
  const DoctorProfileScreen({required this.clinicianId, super.key});

  final String clinicianId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(clinicianProvider(clinicianId));
    final doctor = loaded.value;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: doctor?.fullName ?? 'Doctor',
            subtitle: doctor == null
                ? null
                : '${doctor.roleTitle}, ${doctor.departmentName}, '
                      '${doctor.facilityName}',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                if (doctor != null)
                  _Profile(doctor)
                else if (loaded.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (loaded.hasError)
                  NotSavedCard(
                    what: 'Doctors',
                    onRetry: () => ref.invalidate(clinicianProvider),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('This doctor is no longer listed.'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Profile extends ConsumerWidget {
  const _Profile(this.doctor);

  final Clinician doctor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (duty, color) = ref.watch(dutyTodayProvider(doctor.id));
    final week = weekOf(ref.watch(ghanaTimeProvider));
    final months = [
      for (final monthKey in {monthKeyOf(week.first), monthKeyOf(week.last)})
        ref.watch(
          clinicianMonthProvider((clinicianId: doctor.id, monthKey: monthKey)),
        ),
    ];
    final guard = RosterGuard([for (final month in months) ?month.value]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Row(
            spacing: 14,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primaryTint,
                  foregroundColor: AppColors.primaryText,
                  child: Text(
                    doctor.fullName.split(' ').last[0],
                    textScaler: TextScaler.noScaling, // Must fit the circle.
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusText(duty, color: color),
                    Text(
                      doctor.acceptingTeleconsults
                          ? 'Accepts messages and video calls'
                          : 'Does not take messages in the app',
                      style: const TextStyle(color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        InfoCard(
          title: 'About',
          details: doctor.bio.isEmpty ? doctor.specialty : doctor.bio,
        ),
        InfoCard(
          title: 'This week',
          details: months.any((month) => month.value == null)
              ? 'Checking shifts'
              : weekSummary([
                  for (final day in week) guard.shiftOn(doctor.id, day),
                ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: LastUpdatedLabel(doctor.updatedAt),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              FilledButton(
                onPressed: () => unawaited(
                  context.push(
                    AppRoutes.bookDate(
                      doctor.facilityId,
                      department: doctor.departmentName,
                      clinicianId: doctor.id,
                    ),
                  ),
                ),
                child: const Text('Book a visit'),
              ),
              if (doctor.acceptingTeleconsults)
                OutlinedButton(
                  onPressed: () =>
                      unawaited(context.push(AppRoutes.doctorChat)),
                  child: const Text('Message doctor'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
