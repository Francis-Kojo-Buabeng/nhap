import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/core/theme/app_colors.dart';
import 'package:nhap/core/utils/date_text.dart';
import 'package:nhap/core/widgets/screen_header.dart';
import 'package:nhap/core/widgets/secondary_text.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/features/hospital/hospital_providers.dart';
import 'package:nhap/features/hospital/not_saved_card.dart';
import 'package:nhap/features/nearby/nearby_providers.dart';

/// What patients wrote. Writing one needs an account, so Task 8 adds the form.
class ReviewsScreen extends ConsumerWidget {
  const ReviewsScreen({required this.facilityId, super.key});

  final String facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = (ref.watch(facilitiesProvider).value ?? const <Facility>[])
        .where((facility) => facility.id == facilityId)
        .firstOrNull;
    final loaded = ref.watch(reviewsProvider(facilityId));
    final reviews = loaded.value;
    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(title: 'Patient reviews', subtitle: facility?.name),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 6, bottom: 16),
              children: [
                if (reviews != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Text(
                      summaryOf(reviews),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final review in reviews) _Review(review),
                ] else if (loaded.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  NotSavedCard(
                    what: 'Reviews',
                    onRetry: () => ref.invalidate(reviewsProvider(facilityId)),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: OutlinedButton(
                    onPressed: () => unawaited(context.push(AppRoutes.signIn)),
                    child: const Text('Sign in to write a review'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "4.0 out of 5, from 5 reviews". With a full page there may be more, so it
/// says which ones it used.
String summaryOf(List<FacilityReview> reviews) {
  final average = averageRating(reviews);
  if (average == null) return 'No reviews yet';
  final from = switch (reviews.length) {
    1 => '1 review',
    maxReviews => 'the latest $maxReviews reviews',
    final count => '$count reviews',
  };
  return '${average.toStringAsFixed(1)} out of 5, from $from';
}

class _Review extends StatelessWidget {
  const _Review(this.review);

  final FacilityReview review;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(
                review.patientName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              SecondaryText(switch (review.createdAt) {
                final date? => shortDate(context, date),
                null => 'Just now',
              }),
            ],
          ),
          Semantics(
            label: '${review.rating} out of 5',
            child: Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  Icon(
                    star <= review.rating ? Icons.star : Icons.star_border,
                    size: 18,
                    color: AppColors.pending,
                  ),
              ],
            ),
          ),
          if (review.comment.isNotEmpty) Text(review.comment),
        ],
      ),
    ),
  );
}
