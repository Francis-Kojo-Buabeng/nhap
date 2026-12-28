import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/widgets/status_text.dart';
import 'package:nhap/features/nearby/facility_photo.dart';
import 'package:nhap/features/nearby/facility_text.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// One hospital in the hospital list and in search. Opens its page.
class FacilityTile extends ConsumerWidget {
  const FacilityTile(this.item, {super.key});

  final ListedFacility item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = item.facility;
    final (status, color) = statusOf(facility, ref.watch(ghanaTimeProvider));
    const grey = TextStyle(color: AppColors.secondary);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(context.push(AppRoutes.hospital(facility.id))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FacilityPhoto(facility.photoUrl, width: 56, height: 56),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      facility.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusText(status, color: color),
                    Text(placeAndNhis(item), style: grey),
                    Row(
                      spacing: 4,
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: AppColors.pending,
                        ),
                        Expanded(child: Text(ratingOf(facility), style: grey)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
