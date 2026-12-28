import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/widgets/screen_header.dart';

/// True when [uid] has agreed to share health information, now or before. Call
/// this before the first booking or doctor chat, and do nothing on false.
Future<bool> hasOrAsksHealthConsent(
  BuildContext context,
  WidgetRef ref,
  String uid,
) async {
  final settings = ref.read(settingsRepositoryProvider);
  if (await settings.hasHealthConsent(uid)) return true;
  if (!context.mounted) return false;
  if (await context.push<bool>(AppRoutes.healthConsent) != true) return false;
  await settings.saveHealthConsent(uid);
  return true;
}

/// Asked once for each person on this phone.
class HealthConsentScreen extends StatelessWidget {
  const HealthConsentScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        children: [
          const ScreenHeader(title: 'Your health information'),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                const Text(
                  'What you write or record may describe your health. We use '
                  'it only for your bookings and chats. You can delete your '
                  'account at any time.',
                  style: TextStyle(fontSize: 18),
                ),
                FilledButton(
                  onPressed: () => context.pop(true),
                  child: const Text('I agree'),
                ),
                OutlinedButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: const Text('Not now'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
