import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/round_icon_button.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/booking/booking_heading.dart';
import 'package:nhap/features/booking/booking_plan.dart';
import 'package:nhap/features/booking/booking_providers.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/hospital/choice_button.dart';
import 'package:nhap/features/hospital/duty_providers.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/nhis_cost_label.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/hospital/shift_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/opening_status.dart';

/// How many months after this one can be opened.
const _monthsAhead = 3;

/// Booking step 2: the service if there are several, then a day and a time.
class ChooseTimeScreen extends ConsumerStatefulWidget {
  const ChooseTimeScreen(this.target, {super.key});

  final BookingTarget target;

  @override
  ConsumerState<ChooseTimeScreen> createState() => _ChooseTimeScreenState();
}

class _ChooseTimeScreenState extends ConsumerState<ChooseTimeScreen> {
  int _monthOffset = 0;
  String? _pickedService;

  /// Null until the person picks one, which means the earliest day.
  DateTime? _pickedDay;
  int? _pickedMinute;

  void _openMonth(int offset) => setState(() {
    _monthOffset = offset;
    _pickedDay = null;
    _pickedMinute = null;
  });

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final now = ref.watch(ghanaTimeProvider);
    final month = DateTime.utc(now.year, now.month + _monthOffset);
    final firstDay = _monthOffset == 0 ? now.day : 1;
    final days = daysFrom(
      DateTime.utc(month.year, month.month, firstDay),
      DateTime.utc(month.year, month.month + 1, 0).day - firstDay + 1,
    );
    final key = (target: target, monthKey: monthKeyOf(month));
    final loaded = ref.watch(bookingDataProvider(key));
    final data = loaded.value;

    final names = <String>{
      for (final service in data?.services ?? const <ServiceSchedule>[])
        service.serviceName,
    };
    final service = names.length == 1
        ? names.single
        : names.contains(_pickedService)
        ? _pickedService
        : null;
    final plan = data == null || service == null
        ? null
        : BookingPlan(
            guard: data.guard,
            clinicianIds: [for (final person in data.staff) person.id],
            schedules: [
              for (final schedule in data.services)
                if (schedule.serviceName == service) schedule,
            ],
            now: now,
          );
    final open = [
      for (final day in days)
        if (plan != null && plan.timesOn(day).isNotEmpty) day,
    ];
    final day = open.contains(_pickedDay) ? _pickedDay : open.firstOrNull;
    final times = day == null ? const <int>[] : plan!.timesOn(day);
    final minute = times.contains(_pickedMinute) ? _pickedMinute : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 10),
                children: [
                  // Scrolls, so large text leaves room for the list.
                  ScreenHeader(
                    title: 'Pick a date and time',
                    subtitle: [
                      'Step 2 of 3: ${target.department}',
                      if (data != null && data.staff.isNotEmpty)
                        target.clinicianId == null
                            ? anyoneText(data.staff)
                            : shortName(data.staff.single),
                    ].join(', '),
                  ),
                  const SizedBox(height: 10),
                  if (names.length > 1)
                    _Services(
                      data!,
                      facility: ref.watch(facilityProvider(target.facilityId)),
                      picked: service,
                      onPick: (name) => setState(() {
                        _pickedService = name;
                        _pickedDay = null;
                        _pickedMinute = null;
                      }),
                    ),
                  if (data == null)
                    loaded.isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : NotSavedCard(
                            what: 'Clinic times',
                            onRetry: () => _reload(),
                          )
                  else if (names.isEmpty || data.staff.isEmpty)
                    _Notice(
                      title: 'Not booked in the app',
                      details:
                          '${target.department} does not take bookings in the '
                          'app now. Call the hospital to ask.',
                      actions: [_callDesk()],
                    )
                  else if (plan != null) ...[
                    _MonthBar(
                      month: month,
                      onEarlier: _monthOffset == 0
                          ? null
                          : () => _openMonth(_monthOffset - 1),
                      onLater: _monthOffset == _monthsAhead
                          ? null
                          : () => _openMonth(_monthOffset + 1),
                    ),
                    if (plan.emptyReason(days) case final reason?)
                      _emptyMonth(reason)
                    else ...[
                      _DayGrid(
                        days: days,
                        open: open,
                        picked: day,
                        onPick: (day) => setState(() {
                          _pickedDay = day;
                          _pickedMinute = null;
                        }),
                      ),
                      if (open.length < days.length)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          child: Text(
                            [
                              target.clinicianId == null
                                  ? 'Crossed-out days have no daytime clinic.'
                                  : 'Crossed-out days have no daytime clinic '
                                        'with this doctor.',
                              if (plan.hasUnsureDays(days))
                                'Some have a roster that is not ready.',
                            ].join(' '),
                            style: const TextStyle(color: AppColors.secondary),
                          ),
                        ),
                      const BookingHeading('Time'),
                      _TimeGrid(
                        times: times,
                        picked: minute,
                        onPick: (minute) =>
                            setState(() => _pickedMinute = minute),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (open.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: day == null || minute == null
                        ? null
                        : () => unawaited(
                            context.push(
                              AppRoutes.bookConfirm(
                                target.facilityId,
                                department: target.department,
                                clinicianId: target.clinicianId,
                                service: service!,
                                day: day.toIso8601String().substring(0, 10),
                                minute: minute,
                              ),
                            ),
                          ),
                    child: Text(
                      minute == null ? 'Pick a time' : 'Review booking',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _reload() {
    ref
      ..invalidate(servicesProvider(widget.target.facilityId))
      ..invalidate(cliniciansProvider(widget.target.facilityId))
      ..invalidate(clinicianMonthProvider);
  }

  Widget _callDesk() => FilledButton(
    onPressed: () {
      final facility = ref.read(facilityProvider(widget.target.facilityId));
      if (facility != null) {
        callNumber(context, ref, facility.deskPhone);
      }
    },
    child: const Text('Call desk'),
  );

  Widget _emptyMonth(EmptyMonth reason) {
    // Back to a month that is ready, or on to the next one.
    final other = switch (reason) {
      EmptyMonth.noClinic when _monthOffset < _monthsAhead => _monthOffset + 1,
      _ => _monthOffset == 0 ? 1 : 0,
    };
    final otherMonth = OutlinedButton(
      onPressed: () => _openMonth(other),
      child: const Text('Choose another month'),
    );
    return switch (reason) {
      EmptyMonth.notPublished => _Notice(
        title: 'Roster not published yet',
        details:
            'The doctor roster for this month is not ready. Call the hospital '
            'to check.',
        actions: [_callDesk(), otherMonth],
      ),
      EmptyMonth.unknown => _Notice(
        title: 'We could not check the roster',
        details:
            'Connect to the internet and try again, or call the hospital to '
            'check.',
        actions: [
          _callDesk(),
          OutlinedButton(
            onPressed: () => _reload(),
            child: const Text('Try again'),
          ),
        ],
      ),
      EmptyMonth.noClinic => _Notice(
        title: 'No days to book this month',
        details: 'There is no daytime clinic left in this month.',
        actions: [_callDesk(), otherMonth],
      ),
    };
  }
}

class _Services extends StatelessWidget {
  const _Services(
    this.data, {
    required this.facility,
    required this.picked,
    required this.onPick,
  });

  final BookingData data;
  final Facility? facility;
  final String? picked;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final byName = {
      for (final service in data.services) service.serviceName: service,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BookingHeading('What is the visit for?'),
        for (final MapEntry(key: name, value: service) in byName.entries)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ChoiceButton(
              label:
                  '$name\n'
                  '${nhisCostLabel(nhisCovered: isNhisCovered(service, facility), estimatedCostGhs: service.estimatedCostGhs)}',
              isPicked: name == picked,
              onPressed: () => onPick(name),
            ),
          ),
      ],
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.month,
    required this.onEarlier,
    required this.onLater,
  });

  final DateTime month;

  /// Null at the ends, where the arrow is left out.
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 16),
    child: Row(
      spacing: 4,
      children: [
        Expanded(
          child: BookingHeading('${monthNames[month.month - 1]} ${month.year}'),
        ),
        if (onEarlier case final onEarlier?)
          _arrow(Icons.chevron_left, 'Earlier month', onEarlier),
        if (onLater case final onLater?)
          _arrow(Icons.chevron_right, 'Later month', onLater),
      ],
    ),
  );

  static Widget _arrow(IconData icon, String label, VoidCallback onPressed) =>
      RoundIconButton(
        icon: icon,
        label: label,
        background: AppColors.card,
        foreground: AppColors.ink,
        onPressed: onPressed,
      );
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.days,
    required this.open,
    required this.picked,
    required this.onPick,
  });

  final List<DateTime> days;
  final List<DateTime> open;
  final DateTime? picked;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) => _Grid(
    columns: 4,
    height: 56,
    children: [
      for (final day in days)
        if (open.contains(day))
          Semantics(
            selected: day == picked,
            child: FilledButton(
              style:
                  _style(
                    isPicked: day == picked,
                    pickedColor: AppColors.primary,
                  ).copyWith(
                    side: const WidgetStatePropertyAll(
                      BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
              onPressed: () => onPick(day),
              child: _label(day),
            ),
          )
        else
          Semantics(
            label: '${dayText(day)}, cannot be booked',
            excludeSemantics: true,
            child: CustomPaint(
              painter: const _DashedPill(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Center(child: _label(day, isBlocked: true)),
              ),
            ),
          ),
    ],
  );

  static Widget _label(DateTime day, {bool isBlocked = false}) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      '${dayNames[day.weekday - 1].substring(0, 2)} ${day.day}',
      semanticsLabel: dayText(day),
      style: isBlocked
          ? const TextStyle(
              color: AppColors.secondary,
              decoration: TextDecoration.lineThrough,
            )
          : const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}

class _TimeGrid extends StatelessWidget {
  const _TimeGrid({
    required this.times,
    required this.picked,
    required this.onPick,
  });

  final List<int> times;
  final int? picked;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => _Grid(
    columns: 3,
    height: 48,
    children: [
      for (final minute in times)
        Semantics(
          selected: minute == picked,
          child: FilledButton(
            style: _style(
              isPicked: minute == picked,
              pickedColor: AppColors.ink,
            ),
            onPressed: () => onPick(minute),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(clockText(minute)),
            ),
          ),
        ),
    ],
  );
}

ButtonStyle _style({required bool isPicked, required Color pickedColor}) =>
    FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      backgroundColor: isPicked ? pickedColor : AppColors.card,
      foregroundColor: isPicked ? AppColors.card : AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    );

class _Grid extends StatelessWidget {
  const _Grid({
    required this.columns,
    required this.height,
    required this.children,
  });

  final int columns;
  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      mainAxisExtent: height,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
    ),
    children: children,
  );
}

/// Flutter has no dashed border of its own.
class _DashedPill extends CustomPainter {
  const _DashedPill();

  @override
  void paint(Canvas canvas, Size size) {
    final pill = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      const Radius.circular(22),
    );
    canvas.drawRRect(pill, Paint()..color = AppColors.disabledTint);
    final line = Paint()
      ..color = AppColors.inputOutline
      ..style = PaintingStyle.stroke;
    for (final edge in (Path()..addRRect(pill)).computeMetrics()) {
      for (var start = 0.0; start < edge.length; start += 6) {
        canvas.drawPath(edge.extractPath(start, start + 3), line);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPill oldDelegate) => false;
}

/// Shown in place of the days when there is nothing to pick.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.details,
    required this.actions,
  });

  final String title;
  final String details;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              spacing: 8,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primaryTint,
                  foregroundColor: AppColors.primary,
                  child: Icon(Icons.calendar_today_outlined),
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  details,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ),
        ...actions,
      ],
    ),
  );
}
