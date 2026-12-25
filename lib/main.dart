import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/router/app_router.dart';
import 'package:nhap/core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: NhapApp()));
}

class NhapApp extends ConsumerWidget {
  const NhapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NHAP',
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}
