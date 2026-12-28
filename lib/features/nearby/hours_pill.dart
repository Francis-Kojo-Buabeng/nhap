import 'package:flutter/material.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/opening_status.dart';

/// "Open 24 hours" or "Closes 4:00 pm" on a coloured background.
class HoursPill extends StatelessWidget {
  const HoursPill(this.hours, {super.key});

  final OpeningStatus hours;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (hours.kind) {
      OpeningKind.allDay => (AppColors.onDutyTint, AppColors.onDutyText),
      OpeningKind.open => (AppColors.pendingTint, AppColors.pending),
      OpeningKind.closed => (AppColors.sosTint, AppColors.sosText),
      OpeningKind.unknown => (AppColors.disabledTint, AppColors.secondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        hours.label,
        style: TextStyle(
          color: foreground,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
