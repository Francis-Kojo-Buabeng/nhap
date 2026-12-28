import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// Shown when something was never saved on this phone and the server cannot
/// answer. The Call desk button above it still works.
class NotSavedCard extends ConsumerWidget {
  const NotSavedCard({required this.what, required this.onRetry, super.key});

  /// For example "Services".
  final String what;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
                Text(
                  '$what are not saved on this phone yet',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Connect to the internet to load them. You can still call '
                  'the hospital desk.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ),
        FilledButton(
          onPressed: () {
            // Without a guest sign-in the server would refuse again.
            ref.invalidate(guestSignInProvider);
            onRetry();
          },
          child: const Text('Try again'),
        ),
      ],
    ),
  );
}
