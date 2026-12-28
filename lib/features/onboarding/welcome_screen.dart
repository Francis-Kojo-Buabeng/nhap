import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// The end of the first run. Every button works with no account and no
/// internet, and none of them waits.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    void leave(String route) {
      unawaited(ref.read(settingsRepositoryProvider).saveWelcomeSeen());
      context.go(route);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Fills the screen, and scrolls when large text needs more room.
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 56, 28, 28),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: AppColors.card),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'NHAP',
                          style: text.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.card,
                          ),
                        ),
                        const SizedBox(height: 58),
                        Semantics(
                          header: true,
                          child: Text(
                            'Help near you, even with no data',
                            style: text.displayMedium?.copyWith(
                              fontSize: 44,
                              height: 1.05,
                              fontWeight: FontWeight.w800,
                              color: AppColors.card,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Call for help, find a hospital and hear first-aid '
                          'steps. No account needed.',
                          style: TextStyle(fontSize: 19, height: 1.35),
                        ),
                        const SizedBox(height: 24),
                        const Spacer(),
                        FilledButton(
                          style: _style(AppColors.card, AppColors.ink),
                          onPressed: () => leave(AppRoutes.home),
                          child: const Text('Continue as guest'),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: _style(
                            AppColors.primary,
                            AppColors.card,
                            side: const BorderSide(
                              color: AppColors.card,
                              width: 2,
                            ),
                          ),
                          onPressed: () {
                            final router = GoRouter.of(context);
                            leave(AppRoutes.home); // So Back opens Home.
                            unawaited(router.push(AppRoutes.signIn));
                          },
                          child: const Text('Sign in or register'),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: _style(AppColors.sos, AppColors.card),
                          onPressed: () => leave(AppRoutes.sos),
                          child: const Text('Emergency now'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static ButtonStyle _style(
    Color background,
    Color foreground, {
    BorderSide? side,
  }) => FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    side: side,
    minimumSize: const Size.fromHeight(52),
    textStyle: const TextStyle(
      fontFamily: 'SourceSans3',
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  );
}
