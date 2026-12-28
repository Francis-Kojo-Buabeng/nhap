import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';
import 'package:nhap/features/nearby/nearest_facilities_view.dart';

/// Lets the person choose a district when the phone's position is not known,
/// or is an old one, and go back from a district. Takes no space otherwise.
class LocationChoice extends ConsumerWidget {
  const LocationChoice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final origin = ref.watch(nearbyOriginProvider);
    final hasDistrict = origin.district != null;
    final hasPosition =
        origin.position != null && (!origin.isLastKnown || origin.isLocating);
    if (hasPosition && !hasDistrict) return const SizedBox.shrink();
    final style = TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.zero,
      foregroundColor: AppColors.primaryText,
    );
    return Wrap(
      spacing: 20,
      children: [
        TextButton(
          style: style,
          onPressed: () => unawaited(chooseDistrict(context, ref)),
          child: Text(hasDistrict ? 'Change district' : 'Choose your district'),
        ),
        if (hasDistrict)
          TextButton(
            style: style,
            onPressed: () => unawaited(
              ref.read(nearbyOriginProvider.notifier).usePhoneLocation(),
            ),
            child: const Text('Use my location'),
          ),
      ],
    );
  }
}
