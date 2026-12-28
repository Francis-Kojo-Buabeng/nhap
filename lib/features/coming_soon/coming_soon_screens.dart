import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

// Stand-ins for screens that later tasks build, so no button on Home is dead.
// Each task replaces its screen in the router and deletes it here.

/// Until Task 7. Offers to call the hospital instead.
class BookingHoldingScreen extends ConsumerWidget {
  const BookingHoldingScreen({this.facilityId, super.key});

  /// Null when no hospital has been chosen.
  final String? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities =
        ref.watch(facilitiesProvider).value ?? const <Facility>[];
    final facility = facilities.where((f) => f.id == facilityId).firstOrNull;
    return _HoldingScreen(
      title: 'Book a visit',
      message:
          'You cannot book in the app yet. Call the hospital to ask for a '
          'visit.',
      action: facility == null ? 'Find a hospital' : 'Call ${facility.name}',
      onAction: () => facility == null
          ? context.go(AppRoutes.hospitals)
          : callNumber(context, ref, facility.deskPhone),
    );
  }
}

/// Until Task 9.
class DoctorChatHoldingScreen extends StatelessWidget {
  const DoctorChatHoldingScreen({super.key});

  @override
  Widget build(BuildContext context) => _HoldingScreen(
    title: 'Doctor chat',
    message:
        'You cannot chat with a doctor in the app yet. Call a hospital to '
        'speak to someone.',
    action: 'Find a hospital',
    onAction: () => context.go(AppRoutes.hospitals),
  );
}

/// Until Task 8.
class SignInHoldingScreen extends StatelessWidget {
  const SignInHoldingScreen({super.key});

  @override
  Widget build(BuildContext context) => _HoldingScreen(
    title: 'Sign in',
    message:
        'Accounts are not ready yet. Hospitals, SOS and first aid all work '
        'without one.',
    action: 'Continue as guest',
    onAction: () => context.go(AppRoutes.home),
  );
}

/// Until Task 10b.
class ForumHoldingScreen extends StatelessWidget {
  const ForumHoldingScreen({super.key});

  @override
  Widget build(BuildContext context) => _HoldingScreen(
    title: 'Community forum',
    message:
        'The forum is not open yet. The first-aid guides have health '
        'information you can read now.',
    action: 'Open the guides',
    onAction: () => context.go(AppRoutes.homeGuides),
  );
}

class _HoldingScreen extends StatelessWidget {
  const _HoldingScreen({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          ScreenHeader(title: title),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              children: [
                Text(message, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 20),
                FilledButton(onPressed: onAction, child: Text(action)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
