import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';

/// The first screen. People who have used the app before go straight to Home.
/// It waits only for one setting saved on the phone, and not for long.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _settingLimit = Duration(seconds: 1);
  static const _firstRunPause = Duration(milliseconds: 1200);

  Timer? _pause;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final hasSeenWelcome = await ref
        .read(settingsRepositoryProvider)
        .hasSeenWelcome()
        .timeout(_settingLimit, onTimeout: () => true);
    if (!mounted) return;
    if (hasSeenWelcome) return context.go(AppRoutes.home);
    setState(() => _pause = Timer(_firstRunPause, _openTour));
  }

  void _openTour() => context.go(AppRoutes.onboarding);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Only saves a second, so screen readers need not offer it.
          excludeFromSemantics: true,
          onTap: _pause == null ? null : _openTour,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  spacing: 16,
                  children: [
                    const ExcludeSemantics(
                      child: CustomPaint(
                        size: Size.square(63),
                        painter: _CrossPainter(),
                      ),
                    ),
                    Text(
                      'NHAP',
                      style: text.displaySmall?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        color: AppColors.card,
                      ),
                    ),
                    Text(
                      'National Health Access Platform',
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(
                        fontSize: 17,
                        color: AppColors.card,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The medical cross in the logo: two bars, each a third as thick as it is long.
class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.card;
    final third = size.width / 3;
    canvas
      ..drawRect(Rect.fromLTWH(third, 0, third, size.height), paint)
      ..drawRect(Rect.fromLTWH(0, third, size.width, third), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter oldDelegate) => false;
}
