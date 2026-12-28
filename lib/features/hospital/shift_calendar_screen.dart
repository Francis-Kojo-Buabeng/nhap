import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/sheet_header.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/choice_button.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/hospital/shift_widgets.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// This month's shifts, for one doctor or for the whole hospital.
class ShiftCalendarScreen extends ConsumerStatefulWidget {
  const ShiftCalendarScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  ConsumerState<ShiftCalendarScreen> createState() =>
      _ShiftCalendarScreenState();
}

class _ShiftCalendarScreenState extends ConsumerState<ShiftCalendarScreen> {
  String? _clinicianId;
  var _showsAll = false;

  @override
  Widget build(BuildContext context) {
    final facility = ref.watch(facilityProvider(widget.facilityId));
    final now = ref.watch(ghanaTimeProvider);
    final today = DateTime.utc(now.year, now.month, now.day);
    final month = daysFrom(
      DateTime.utc(now.year, now.month),
      DateTime.utc(now.year, now.month + 1, 0).day,
    );
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: '${monthNames[now.month - 1]} ${now.year}',
            subtitle: facility?.name,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                RosterLoader(
                  facilityId: widget.facilityId,
                  days: month,
                  builder: (context, roster) =>
                      _calendar(context, roster, facility, month, today),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _calendar(
    BuildContext context,
    HospitalRoster roster,
    Facility? facility,
    List<DateTime> month,
    DateTime today,
  ) {
    final (:clinicians, :guard) = roster;
    final departments = byDepartment(clinicians, facility);
    final people = [for (final staff in departments.values) ...staff];
    final doctor = people.firstWhere(
      (clinician) => clinician.id == _clinicianId,
      orElse: () => people.first,
    );
    final left = month.where((day) => !day.isBefore(today)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceButton(
                label: shortName(doctor),
                icon: Icons.expand_more,
                isPicked: !_showsAll,
                onPressed: () => unawaited(_pickDoctor(people)),
              ),
              ChoiceButton(
                label: 'Whole hospital',
                isPicked: _showsAll,
                onPressed: () => setState(() => _showsAll = true),
              ),
            ],
          ),
        ),
        DutyNotes(
          departments: _showsAll
              ? departments
              : {doctor.departmentName: departments[doctor.departmentName]!},
          guard: guard,
          days: left.take(7).toList(), // The coming week.
        ),
        if (_showsAll)
          _HospitalTable(departments: departments, guard: guard, days: left)
        else
          _MonthGrid(
            doctor: doctor,
            colleagues: departments[doctor.departmentName]!,
            guard: guard,
            month: month,
            today: today,
          ),
        const ShiftKey(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton(
            onPressed: () =>
                unawaited(context.push(AppRoutes.bookAt(widget.facilityId))),
            child: const Text('Book a visit'),
          ),
        ),
      ],
    );
  }

  /// Goes back to one doctor first. A second tap picks another one.
  Future<void> _pickDoctor(List<Clinician> people) async {
    if (_showsAll) {
      setState(() => _showsAll = false);
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.card,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHeader('Choose a doctor'),
              for (final person in people)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(person.fullName),
                  subtitle: Text(
                    '${person.roleTitle}, ${person.departmentName}',
                  ),
                  onTap: () => Navigator.pop(context, person.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _clinicianId = picked);
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.doctor,
    required this.colleagues,
    required this.guard,
    required this.month,
    required this.today,
  });

  final Clinician doctor;
  final List<Clinician> colleagues;
  final RosterGuard guard;
  final List<DateTime> month;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final blanks = month.first.weekday - 1;
    final weeks = ((blanks + month.length) / 7).ceil();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        spacing: 4,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (final name in dayNames)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name.substring(0, 2),
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var week = 0; week < weeks; week++)
            Row(
              spacing: 4,
              children: [
                for (
                  var i = week * 7 - blanks;
                  i < (week + 1) * 7 - blanks;
                  i++
                )
                  Expanded(
                    child: i < 0 || i >= month.length
                        ? const SizedBox()
                        : ShiftCell(
                            guard: guard,
                            clinician: doctor,
                            colleagues: colleagues,
                            date: month[i],
                            showsDate: true,
                            isToday: month[i] == today,
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Everyone's shifts from today. The names stay still while the days move.
class _HospitalTable extends StatelessWidget {
  const _HospitalTable({
    required this.departments,
    required this.guard,
    required this.days,
  });

  final Map<String, List<Clinician>> departments;
  final RosterGuard guard;
  final List<DateTime> days;

  static const _nameWidth = 96.0;
  static const _dayWidth = 43.0;
  static const _style = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final people = [for (final staff in departments.values) ...staff];
    Widget box(double height, Widget child, {Alignment? alignment}) =>
        Container(
          height: height,
          margin: const EdgeInsets.only(bottom: 3),
          alignment: alignment ?? Alignment.center,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        );
    final table = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _nameWidth,
          child: Column(
            children: [
              box(
                28,
                const Text('Name', style: _style),
                alignment: Alignment.centerLeft,
              ),
              for (final person in people)
                box(
                  40,
                  Text(
                    shortName(person),
                    style: _style,
                    semanticsLabel:
                        '${person.fullName}, ${person.departmentName}',
                  ),
                  alignment: Alignment.centerLeft,
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final day in days)
                  Container(
                    width: _dayWidth - 3,
                    margin: const EdgeInsets.only(right: 3),
                    child: Column(
                      children: [
                        box(28, Text('${day.day}', style: _style)),
                        for (final staff in departments.values)
                          for (final person in staff)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: ShiftCell(
                                guard: guard,
                                clinician: person,
                                colleagues: staff,
                                date: day,
                              ),
                            ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            table,
            if (_nameWidth + 6 + days.length * _dayWidth > constraints.maxWidth)
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 12, 8, 0),
                child: Text(
                  'Swipe sideways for more days.',
                  style: TextStyle(color: AppColors.secondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
