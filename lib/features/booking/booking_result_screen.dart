import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/section_heading.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/domain/repositories/booking_repository.dart';
import 'package:nhap/features/booking/time_slot.dart';
import 'package:nhap/features/hospital/info_card.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// Passed to the route.
typedef BookingResult = ({SentBooking booking, String who});

/// What happened to a request: waiting to send, sent, or refused. It changes by
/// itself when the server answers, and never says the visit is confirmed.
class BookingResultScreen extends ConsumerWidget {
  const BookingResultScreen({
    required this.booking,
    required this.who,
    super.key,
  });

  final SentBooking booking;

  /// The doctor's name, or "Any available doctor".
  final String who;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointment = booking.appointment;
    final facility = ref.watch(facilityProvider(appointment.facilityId));
    final isConnected = ref.watch(isConnectedProvider).value ?? true;
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder(
          future: booking.isAccepted,
          builder: (context, answer) {
            final isAccepted = answer.data;
            return ListView(
              children: [
                ScreenHeader(
                  title: switch (isAccepted) {
                    null => 'Waiting to send',
                    true => 'Request sent',
                    false => 'Request not sent',
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
                  child: Semantics(
                    liveRegion: true, // Says so when the answer arrives.
                    child: switch (isAccepted) {
                      null => const _Waiting(),
                      true => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          const StatusText('Pending', color: AppColors.pending),
                          SectionHeading(
                            'Reference ${appointment.bookingReference}',
                          ),
                        ],
                      ),
                      false => const StatusText(
                        'Not sent',
                        color: AppColors.sos,
                      ),
                    },
                  ),
                ),
                InfoCard(
                  title: appointment.facilityName,
                  details: [
                    appointment.departmentName,
                    ?appointment.serviceName,
                  ].join(', '),
                ),
                InfoCard(
                  title: who,
                  details:
                      '${dayText(DateTime.parse(appointment.appointmentDate))}, '
                      '${startOfSlot(appointment.timeSlot)}',
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Text(switch (isAccepted) {
                        null when isConnected =>
                          'We are sending your request now.',
                        null =>
                          'No internet. We will send your request when you are '
                              'back online.',
                        true =>
                          'The hospital has not confirmed yet. Check My Care '
                              'for updates.',
                        false =>
                          'We could not send your request, so you have no '
                              'booking. Call the hospital, or try again.',
                      }),
                      if (isAccepted ?? true)
                        FilledButton(
                          onPressed: () => context.go(AppRoutes.care),
                          child: const Text('See my visits'),
                        )
                      else ...[
                        if (facility != null)
                          FilledButton(
                            onPressed: () =>
                                callNumber(context, ref, facility.deskPhone),
                            child: const Text('Call desk'),
                          ),
                        OutlinedButton(
                          onPressed: () => context.go(
                            AppRoutes.bookAt(appointment.facilityId),
                          ),
                          child: const Text('Book again'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: 6,
    children: [
      Icon(Icons.schedule, size: 18, color: AppColors.pending),
      Expanded(
        child: Text(
          'Waiting to send',
          style: TextStyle(
            color: AppColors.pending,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    ],
  );
}
