import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/service_schedule.dart';

/// Facilities, their weekly services and their reviews.
abstract interface class FacilityRepository {
  /// Returns the newer of the bundled and saved copies.
  ///
  /// Never waits for sign-in or the network, so SOS can call it on a first
  /// launch with no internet.
  Future<List<Facility>> getFacilities();

  /// Fetches facilities from the server, then returns the same result as
  /// [getFacilities].
  ///
  /// Offline, or over the daily quota, it returns the local copy and does not
  /// throw.
  Future<List<Facility>> refreshFacilities();

  /// Returns one facility from the local copy, or null if the ID is unknown.
  Future<Facility?> getFacility(String facilityId);

  /// Returns every service for the week, reading saved data first.
  ///
  /// Throws a `DataUnavailableException` if nothing is saved and the server
  /// cannot be reached.
  Future<List<ServiceSchedule>> getServiceSchedules(String facilityId);

  /// Returns up to [limit] reviews, newest first.
  ///
  /// For the next page, pass the last review's `createdAt` as [before].
  /// Throws a `DataUnavailableException` if nothing is saved and the server
  /// cannot be reached.
  Future<List<FacilityReview>> getReviews(
    String facilityId, {
    int limit = 20,
    DateTime? before,
  });

  /// Creates or replaces the patient's one review of this facility.
  ///
  /// Registered patients only. The server sets `createdAt`. Clients cannot
  /// change the facility's `averageRating` or `reviewCount`.
  Future<void> saveReview(String facilityId, FacilityReview review);
}
