import 'package:nhap/domain/models/map_reader.dart';

/// A patient review: `facilities/{facilityId}/reviews/{reviewId}`.
///
/// The document ID is [patientUid], so each patient has one review per facility.
class FacilityReview {
  const FacilityReview({
    required this.patientUid,
    required this.patientName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory FacilityReview.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'FacilityReview');
    return FacilityReview(
      patientUid: reader.string('patientUid'),
      patientName: reader.string('patientName'),
      rating: reader.integer('rating'),
      comment: reader.string('comment'),
      createdAt: reader.dateOrNull('createdAt'),
    );
  }

  final String patientUid;
  final String patientName;

  /// 1 to 5.
  final int rating;
  final String comment;

  /// Null until the server has set it, so sort null as newest.
  final DateTime? createdAt;

  /// The schema fields only. Absent optional fields are left out.
  Map<String, dynamic> toMap() => {
    'patientUid': patientUid,
    'patientName': patientName,
    'rating': rating,
    'comment': comment,
    'createdAt': ?createdAt,
  };
}
