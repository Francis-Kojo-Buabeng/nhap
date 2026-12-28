import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/core/device_providers.dart';
import 'package:nhap/core/repository_providers.dart';
import 'package:nhap/core/session_providers.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/service_schedule.dart';

/// The most reviews to read at once, to protect the daily quota.
const maxReviews = 20;

/// Reads again after sign-in and when the internet comes back.
void watchForAccess(Ref ref) {
  ref.watch(currentUidProvider);
  ref.watch(isConnectedProvider.select((connected) => connected.value));
}

/// Every service of one hospital, for the whole week. Fails when none are saved
/// and the server cannot answer.
final servicesProvider = FutureProvider.autoDispose
    .family<List<ServiceSchedule>, String>((ref, facilityId) {
      watchForAccess(ref);
      return ref
          .watch(facilityRepositoryProvider)
          .getServiceSchedules(facilityId);
    });

/// The newest [maxReviews] reviews of one hospital.
final reviewsProvider = FutureProvider.autoDispose
    .family<List<FacilityReview>, String>((ref, facilityId) {
      watchForAccess(ref);
      return ref
          .watch(facilityRepositoryProvider)
          .getReviews(facilityId, limit: maxReviews);
    });

/// The average star rating, or null with no reviews. Worked out here because
/// the app cannot update the hospital's own `averageRating`.
double? averageRating(List<FacilityReview> reviews) => reviews.isEmpty
    ? null
    : reviews.fold(0, (sum, review) => sum + review.rating) / reviews.length;
