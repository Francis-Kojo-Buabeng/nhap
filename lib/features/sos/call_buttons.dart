import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/intent_launchers.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/features/sos/emergency_providers.dart';

/// The national emergency lines, with the ambulance first and largest.
class CallButtons extends ConsumerWidget {
  const CallButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numbers = ref.watch(emergencyNumbersProvider).value?.numbers;
    // Keeps the page from jumping in the moment before the numbers are read.
    if (numbers == null || numbers.isEmpty) return const SizedBox(height: 134);

    final main = numbers.firstWhere(
      (n) => n.code == ambulanceCode,
      orElse: () => numbers.first,
    );
    final others = [
      for (final number in numbers)
        if (number != main) _SmallButton(number),
    ];
    // Three in a row leaves too little width for large text.
    final isLargeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _MainButton(main),
        if (isLargeText)
          ...others
        else
          Row(
            spacing: 10,
            children: [for (final button in others) Expanded(child: button)],
          ),
      ],
    );
  }
}

class _MainButton extends ConsumerWidget {
  const _MainButton(this.line);

  final EmergencyNumber line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: AppColors.sosTint,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.sos,
            minimumSize: const Size.fromHeight(60),
          ),
          onPressed: () => callNumber(context, ref, line.number),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              const Icon(Icons.phone, size: 26),
              Text(
                line.number,
                style: const TextStyle(
                  fontFamily: 'Archivo',
                  fontWeight: FontWeight.w800,
                  fontSize: 30,
                  height: 1.1,
                ),
              ),
              Text(
                'Call ${line.label.toLowerCase()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallButton extends ConsumerWidget {
  const _SmallButton(this.line);

  final EmergencyNumber line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: () => callNumber(context, ref, line.number),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            line.number,
            style: TextStyle(
              fontFamily: 'Archivo',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              height: 1.2,
              color: line.code == 'FIRE' ? AppColors.pending : null,
            ),
          ),
          Text(
            line.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.2),
          ),
        ],
      ),
    );
  }
}
