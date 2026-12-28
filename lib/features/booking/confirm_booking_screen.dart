import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/features/booking/booking_plan.dart';
import 'package:nhap/features/booking/booking_providers.dart';
import 'package:nhap/features/booking/booking_result_screen.dart';
import 'package:nhap/features/booking/roster_guard.dart';
import 'package:nhap/features/booking/time_slot.dart';
import 'package:nhap/features/consent/health_consent_screen.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/hospital/nhis_cost_label.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/opening_status.dart';

/// Booking step 3. Checks the roster again, because the time may have passed or
/// the roster may have changed since step 2.
class ConfirmBookingScreen extends ConsumerStatefulWidget {
  const ConfirmBookingScreen({
    required this.target,
    required this.serviceName,
    required this.day,
    required this.minute,
    super.key,
  });

  final BookingTarget target;
  final String serviceName;
  final DateTime day;

  /// The start time, as minutes after midnight.
  final int minute;

  @override
  ConsumerState<ConfirmBookingScreen> createState() =>
      _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends ConsumerState<ConfirmBookingScreen> {
  /// Health information: never log it.
  final _reason = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  /// The clinic for the chosen time, or null when it cannot be booked now.
  ServiceSchedule? _clinic(BookingData data, DateTime now) => BookingPlan(
    guard: data.guard,
    clinicianIds: [for (final person in data.staff) person.id],
    schedules: [
      for (final schedule in data.services)
        if (schedule.serviceName == widget.serviceName) schedule,
    ],
    now: now,
  ).clinicAt(widget.day, widget.minute);

  Future<void> _send() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null || user.isGuest) {
      // On top of this screen, so nothing typed is lost.
      unawaited(context.push(AppRoutes.signIn));
      return;
    }
    setState(() => _isSending = true);
    try {
      if (!await hasOrAsksHealthConsent(context, ref, user.uid)) return;
      if (!mounted) return;
      // The last check, because time passed while the person was reading.
      final target = widget.target;
      final data = ref.read(bookingDataProvider(_key)).value;
      final facility = ref.read(facilityProvider(target.facilityId));
      final clinic = data == null
          ? null
          : _clinic(data, ref.read(ghanaTimeProvider));
      if (data == null || clinic == null || facility == null) return;
      final doctor = target.clinicianId == null ? null : data.staff.single;
      final booking = await ref
          .read(bookingRepositoryProvider)
          .requestBooking(
            patientUid: user.uid,
            facilityId: facility.id,
            facilityName: facility.name,
            departmentName: target.department,
            serviceName: widget.serviceName,
            clinicianId: doctor?.id,
            clinicianName: doctor?.fullName,
            appointmentDate: widget.day.toIso8601String().substring(0, 10),
            timeSlot: timeSlotText(widget.minute),
            nhisCovered: isNhisCovered(clinic, facility),
            estimatedCostGhs: clinic.estimatedCostGhs,
            reason: _reason.text,
          );
      if (!mounted) return;
      final BookingResult result = (
        booking: booking,
        who: doctor?.fullName ?? anyoneText(data.staff),
      );
      context.go(AppRoutes.bookingResult, extra: result);
    } on DataUnavailableException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('We could not save your request. Call the hospital.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  ({BookingTarget target, String monthKey}) get _key =>
      (target: widget.target, monthKey: monthKeyOf(widget.day));

  @override
  Widget build(BuildContext context) {
    final ConfirmBookingScreen(:target, :serviceName, :day, :minute) = widget;
    final facility = ref.watch(facilityProvider(target.facilityId));
    final loaded = ref.watch(bookingDataProvider(_key));
    final data = loaded.value;
    final clinic = data == null
        ? null
        : _clinic(data, ref.watch(ghanaTimeProvider));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 10),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  // Scrolls, so large text leaves room for the list.
                  const ScreenHeader(
                    title: 'Check and confirm',
                    subtitle: 'Step 3 of 3',
                  ),
                  const SizedBox(height: 10),
                  InfoCard(
                    title: facility?.name ?? 'Hospital',
                    details: '${target.department}, $serviceName',
                  ),
                  InfoCard(
                    title: data == null || data.staff.isEmpty
                        ? 'Doctor'
                        : target.clinicianId == null
                        ? anyoneText(data.staff)
                        : data.staff.single.fullName,
                    details: '${dayText(day)}, ${clockText(minute)}',
                  ),
                  if (clinic != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          const ExcludeSemantics(
                            child: Text(
                              'Reason for visit (optional)',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Semantics(
                            label: 'Reason for visit (optional)',
                            child: TextField(
                              controller: _reason,
                              minLines: 3,
                              maxLines: 6,
                              maxLength: 1000, // As in the security rules.
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                hintText:
                                    'For example, headache for three days',
                                counterText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Cost(
                      isCovered: isNhisCovered(clinic, facility),
                      amount: clinic.estimatedCostGhs,
                    ),
                  ] else if (data != null || loaded.hasError)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Text(
                        'This time can no longer be booked. Choose another '
                        'time.',
                        style: TextStyle(
                          color: AppColors.sosText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: SizedBox(
                width: double.infinity,
                child: clinic != null
                    ? FilledButton(
                        onPressed: _isSending ? null : _send,
                        child: const Text('Send request'),
                      )
                    : OutlinedButton(
                        onPressed: () => Navigator.maybePop(context),
                        child: const Text('Choose another time'),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cost extends StatelessWidget {
  const _Cost({required this.isCovered, required this.amount});

  final bool isCovered;

  /// In Ghana cedis, without NHIS.
  final double amount;

  @override
  Widget build(BuildContext context) {
    final color = isCovered ? AppColors.primaryText : AppColors.pending;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isCovered ? AppColors.primaryTint : AppColors.pendingTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: isCovered
          ? Text(
              'NHIS covered',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            )
          // Wraps, so large text does not squeeze the words.
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Text.rich(
                  const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Not covered by NHIS\n',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: 'Estimated cost, pay at the hospital'),
                    ],
                  ),
                  style: TextStyle(color: color),
                ),
                Text(
                  cedis(amount),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
    );
  }
}
