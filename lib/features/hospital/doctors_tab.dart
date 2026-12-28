import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/choice_button.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/hospital/shift_widgets.dart';

/// Everyone who works here, with the people on duty today first.
class DoctorsTab extends ConsumerStatefulWidget {
  const DoctorsTab(this.facility, {super.key});

  final Facility facility;

  @override
  ConsumerState<DoctorsTab> createState() => _DoctorsTabState();
}

class _DoctorsTabState extends ConsumerState<DoctorsTab> {
  /// Null means every department.
  String? _department;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(ghanaTimeProvider);
    return RosterLoader(
      facilityId: widget.facility.id,
      days: [today],
      builder: (context, roster) {
        final departments = byDepartment(roster.clinicians, widget.facility);
        final shown = departments[_department] ?? roster.clinicians;
        final groups = <String, List<(Clinician, DayShift)>>{
          'On duty today': [],
          'Off duty today': [],
          'Today\'s shift not known': [],
        };
        for (final clinician in shown) {
          final shift = roster.guard.shiftOn(clinician.id, today);
          final heading = isOnDuty(shift)
              ? 'On duty today'
              : shift is KnownShift
              ? 'Off duty today'
              : 'Today\'s shift not known';
          groups[heading]!.add((clinician, shift));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final name in [null, ...departments.keys])
                    ChoiceButton(
                      label: name ?? 'All',
                      isPicked: name == _department,
                      onPressed: () => setState(() => _department = name),
                    ),
                ],
              ),
            ),
            for (final MapEntry(key: heading, value: people) in groups.entries)
              if (people.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Semantics(
                    header: true,
                    child: Text(
                      heading,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                for (final (clinician, shift) in people)
                  _DoctorRow(clinician, shift),
              ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LastUpdatedLabel(
                roster.clinicians
                    .map((clinician) => clinician.updatedAt)
                    .reduce((a, b) => a.isBefore(b) ? a : b),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DoctorRow extends StatelessWidget {
  const _DoctorRow(this.clinician, this.shift);

  final Clinician clinician;
  final DayShift shift;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (shift) {
      KnownShift(:final code) => (
        shiftName(code),
        isOnDuty(shift) ? AppColors.onDuty : AppColors.secondary,
      ),
      _ => dutyText(shift),
    };
    // Beside the name, large text would leave the name too little room.
    final isLargeText = MediaQuery.textScalerOf(context).scale(10) > 14;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      clipBehavior: Clip.antiAlias,
      child: Flex(
        direction: isLargeText ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: isLargeText
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Flexible(
            flex: isLargeText ? 0 : 1,
            fit: FlexFit.tight,
            child: InkWell(
              onTap: () =>
                  unawaited(context.push(AppRoutes.doctor(clinician.id))),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinician.fullName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    Text(
                      '${clinician.roleTitle}, ${clinician.departmentName}',
                      style: const TextStyle(color: AppColors.secondary),
                    ),
                    StatusText(label, color: color),
                  ],
                ),
              ),
            ),
          ),
          if (clinician.acceptingTeleconsults)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => unawaited(context.push(AppRoutes.doctorChat)),
                child: Text(
                  'Message',
                  semanticsLabel: 'Message ${clinician.fullName}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The two roster buttons, always in view under the Doctors tab. Hidden when
/// there are no doctors to show in them. Large text wraps, and grows only a
/// little, so they do not cover the list on a small phone.
class DoctorsTabButtons extends ConsumerWidget {
  const DoctorsTabButtons(this.facilityId, {super.key});

  final String facilityId;

  // Not a FittedBox: that shrinks large text back to about the normal size.
  static Widget _label(String text) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clinicians = ref.watch(cliniciansProvider(facilityId)).value;
    if (clinicians == null || clinicians.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.shifts(facilityId))),
              child: _label('Month calendar'),
            ),
          ),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.rosters(facilityId))),
              child: _label('Department rosters'),
            ),
          ),
        ],
      ),
    );
  }
}
