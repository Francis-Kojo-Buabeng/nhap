import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/router/app_router.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/core/theme/app_theme.dart';

void main() {
  runApp(
    ProviderScope(
      // Riverpod retries failed providers by default. Offline or over the daily
      // quota that only wastes reads, so screens offer "Try again" instead.
      retry: (retryCount, error) => null,
      child: const NhapApp(),
    ),
  );
}

class NhapApp extends ConsumerWidget {
  const NhapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the background guest sign-in running. No screen waits for it.
    ref.listen(guestSignInProvider, (_, _) {});
    return MaterialApp.router(
      title: 'NHAP',
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      // Dark status bar icons. The green screens ask for light ones, and
      // without this they would stay light on every screen after.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark, // Android
          statusBarBrightness: Brightness.light, // iOS
        ),
        child: child!,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
