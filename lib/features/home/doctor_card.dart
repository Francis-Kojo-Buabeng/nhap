import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/features/home/doctor_providers.dart';

/// One doctor, with today's shift. Opens their hospital until Task 7 adds the
/// doctor profile.
class DoctorCard extends ConsumerWidget {
  const DoctorCard(this.doctor, {super.key});

  final Clinician doctor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (duty, color) =
        ref.watch(dutyTodayProvider(doctor.id)).value ??
        ('Checking today\'s shift', AppColors.secondary);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            unawaited(context.push(AppRoutes.hospital(doctor.facilityId))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                doctor.fullName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SecondaryText('${doctor.roleTitle}, ${doctor.departmentName}'),
              SecondaryText(doctor.facilityName),
              StatusText(duty, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
