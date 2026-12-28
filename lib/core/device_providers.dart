import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/repository_providers.dart';

/// False only when the phone has no connection at all.
final isConnectedProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(connectionRepositoryProvider).watchIsConnected(),
);

/// The time in Ghana, updated every minute so "Closes 4:00 pm" never goes
/// stale. Ghana is on UTC all year, so this is right even when the phone is set
/// to another time zone.
final ghanaTimeProvider =
    NotifierProvider.autoDispose<GhanaTimeNotifier, DateTime>(
      GhanaTimeNotifier.new,
    );

class GhanaTimeNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => state = _now(),
    );
    ref.onDispose(timer.cancel);
    return _now();
  }

  static DateTime _now() => DateTime.now().toUtc();
}
