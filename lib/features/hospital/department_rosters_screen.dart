import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/choice_button.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/hospital/shift_widgets.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// Who works in one department, Monday to Sunday of this week.
class DepartmentRostersScreen extends ConsumerStatefulWidget {
  const DepartmentRostersScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  ConsumerState<DepartmentRostersScreen> createState() =>
      _DepartmentRostersScreenState();
}

class _DepartmentRostersScreenState
    extends ConsumerState<DepartmentRostersScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final facility = ref.watch(facilityProvider(widget.facilityId));
    final now = ref.watch(ghanaTimeProvider);
    final today = DateTime.utc(now.year, now.month, now.day);
    final week = weekOf(today);
    final dates = rangeText(week.first, week.last);
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: 'Department rosters',
            subtitle: facility == null ? dates : '${facility.name}, $dates',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                RosterLoader(
                  facilityId: widget.facilityId,
                  days: week,
                  builder: (context, roster) {
                    final departments = byDepartment(
                      roster.clinicians,
                      facility,
                    );
                    final name = departments.containsKey(_picked)
                        ? _picked!
                        : departments.keys.first;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DepartmentPicker(
                          names: departments.keys.toList(),
                          picked: name,
                          onPick: (name) => setState(() => _picked = name),
                        ),
                        DutyNotes(
                          departments: {name: departments[name]!},
                          guard: roster.guard,
                          days: [
                            for (final day in week)
                              if (!day.isBefore(today)) day,
                          ],
                        ),
                        _WeekGrid(
                          staff: departments[name]!,
                          guard: roster.guard,
                          week: week,
                        ),
                        const ShiftKey(),
                      ],
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilledButton(
                    onPressed: () => unawaited(
                      context.push(AppRoutes.bookAt(widget.facilityId)),
                    ),
                    child: const Text('Book a visit'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two buttons in each row.
class _DepartmentPicker extends StatelessWidget {
  const _DepartmentPicker({
    required this.names,
    required this.picked,
    required this.onPick,
  });

  final List<String> names;
  final String picked;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
    child: LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final name in names)
            SizedBox(
              width: (constraints.maxWidth - 8) / 2,
              child: ChoiceButton(
                label: name,
                isPicked: name == picked,
                onPressed: () => onPick(name),
              ),
            ),
        ],
      ),
    ),
  );
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({
    required this.staff,
    required this.guard,
    required this.week,
  });

  final List<Clinician> staff;
  final RosterGuard guard;
  final List<DateTime> week;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      spacing: 3,
      children: [
        _row(const SizedBox(), [
          for (final day in week)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${dayNames[day.weekday - 1].substring(0, 2)} ${day.day}',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ]),
        for (final person in staff)
          _row(
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                shortName(person),
                semanticsLabel: person.fullName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            [
              for (final day in week)
                ShiftCell(
                  guard: guard,
                  clinician: person,
                  colleagues: staff,
                  date: day,
                ),
            ],
          ),
      ],
    ),
  );

  static Widget _row(Widget name, List<Widget> cells) => Row(
    spacing: 3,
    children: [
      SizedBox(width: 86, child: name),
      for (final cell in cells) Expanded(child: cell),
    ],
  );
}
