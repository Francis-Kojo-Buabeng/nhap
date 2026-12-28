import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/last_updated_label.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/features/hospital/department_icon.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/nhis_cost_label.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/nearby/opening_status.dart';

/// The services on one day of the week, starting with today.
class ServicesTab extends ConsumerStatefulWidget {
  const ServicesTab(this.facility, {super.key});

  final Facility facility;

  @override
  ConsumerState<ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends ConsumerState<ServicesTab> {
  /// Null until the person picks one, which means today.
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final facility = widget.facility;
    final services = ref.watch(servicesProvider(facility.id));
    final now = ref.watch(ghanaTimeProvider);
    final day = _picked ?? now.weekday;
    final all = services.value;
    if (all == null) {
      return services.isLoading
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          : NotSavedCard(
              what: 'Services',
              onRetry: () => ref.invalidate(servicesProvider(facility.id)),
            );
    }
    final rows = servicesOn(day, all, facility.departments);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayPicker(day: day, onPick: (day) => setState(() => _picked = day)),
        if (all.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('No services are listed. Call the desk to ask.'),
          ),
        for (final service in rows.open)
          _ServiceRow(
            iconKey: service.iconKey,
            department: service.departmentName,
            service: service.serviceName,
            details:
                '${hoursText(service)}. '
                '${nhisCostLabel(nhisCovered: isNhisCovered(service, facility), estimatedCostGhs: service.estimatedCostGhs)}',
            status: serviceStatus(service, facility, now),
          ),
        for (final department in rows.closed)
          _ServiceRow(
            iconKey: department.iconKey,
            department: department.label,
            details: 'Closed on ${dayNames[day - 1]}s',
            status: ('Closed', AppColors.sos),
          ),
        if (all.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: LastUpdatedLabel(
              all
                  .map((service) => service.updatedAt)
                  .reduce((a, b) => a.isBefore(b) ? a : b),
            ),
          ),
      ],
    );
  }
}

/// The services on [day], in the hospital's own department order, and the
/// departments that have services only on other days.
({List<ServiceSchedule> open, List<FacilityDepartment> closed}) servicesOn(
  int day,
  List<ServiceSchedule> all,
  List<FacilityDepartment> departments,
) {
  final order = [for (final department in departments) department.label];
  int place(ServiceSchedule service) {
    final index = order.indexOf(service.departmentName);
    return index < 0 ? order.length : index;
  }

  final open = all.where((service) => service.dayOfWeek == day).toList()
    ..sort((a, b) {
      final byDepartment = place(a).compareTo(place(b));
      return byDepartment != 0
          ? byDepartment
          : a.serviceName.compareTo(b.serviceName);
    });
  bool has(List<ServiceSchedule> services, String label) =>
      services.any((service) => service.departmentName == label);
  return (
    open: open,
    closed: [
      for (final department in departments)
        if (has(all, department.label) && !has(open, department.label))
          department,
    ],
  );
}

/// "8:00 am to 5:00 pm", or "Day and night".
String hoursText(ServiceSchedule service) {
  final start = minutesOfDay(service.startTime);
  final end = minutesOfDay(service.endTime);
  if (start == null || end == null) return 'Hours not listed';
  if (start == 0 && end == 24 * 60) return 'Day and night';
  return '${clockText(start)} to ${clockText(end)}';
}

/// Outside its hours today, an open service says "Closed now", as the hospital
/// list does.
(String, Color) serviceStatus(
  ServiceSchedule service,
  Facility facility,
  DateTime now,
) {
  const closed = ('Closed', AppColors.sos);
  if (facility.operationalStatus == OperationalStatus.closed) return closed;
  if (service.operationalStatus == OperationalStatus.closed) return closed;
  if (service.operationalStatus == OperationalStatus.equipmentDown) {
    return ('Equipment down', AppColors.sos);
  }
  final start = minutesOfDay(service.startTime);
  final end = minutesOfDay(service.endTime);
  final minute = now.hour * 60 + now.minute;
  if (service.dayOfWeek == now.weekday &&
      start != null &&
      end != null &&
      (minute < start || minute >= end)) {
    return ('Closed now', AppColors.sos);
  }
  return service.operationalStatus == OperationalStatus.limited
      ? ('Limited', AppColors.pending)
      : ('Open', AppColors.onDuty);
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({required this.day, required this.onPick});

  final int day;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: LayoutBuilder(
      // Seven across when they fit at 48dp, or more rows on a small phone.
      builder: (context, constraints) {
        final fits = constraints.maxWidth >= 7 * 48 + 6 * 3;
        return Wrap(
          spacing: 3,
          runSpacing: 3,
          children: [
            for (var i = 1; i <= 7; i++)
              SizedBox(
                width: fits ? (constraints.maxWidth - 6 * 3) / 7 : 64,
                child: Semantics(
                  selected: i == day,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: i == day
                          ? AppColors.ink
                          : AppColors.card,
                      foregroundColor: i == day
                          ? AppColors.card
                          : AppColors.ink,
                    ),
                    onPressed: () => onPick(i),
                    child: FittedBox(
                      child: Text(
                        dayNames[i - 1].substring(0, 3),
                        semanticsLabel: dayNames[i - 1],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.iconKey,
    required this.department,
    required this.details,
    required this.status,
    this.service,
  });

  final String iconKey;
  final String department;
  final String? service;
  final String details;
  final (String, Color) status;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(departmentIcon(iconKey), color: AppColors.primary),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  department,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (service case final service?) Text(service),
                SecondaryText(details),
              ],
            ),
          ),
          // Large text wraps here instead of squeezing the name.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 112),
            child: IntrinsicWidth(
              child: StatusText(status.$1, color: status.$2),
            ),
          ),
        ],
      ),
    ),
  );
}
