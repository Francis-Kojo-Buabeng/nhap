import 'dart:async';

import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/parse_documents.dart';
import 'package:nhap/data/newest_copy.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';

class FirestoreFacilityRepository implements FacilityRepository {
  FirestoreFacilityRepository({required this._store, required this._bundled});

  final DocumentStore _store;
  final BundledData _bundled;

  // Limits protect the daily quota. Both are far above the current data.
  static const _maxFacilities = 200;
  static const _maxSchedules = 200;

  /// Facilities whose services were fetched since the app opened.
  final _freshSchedules = <String>{};

  @override
  Future<List<Facility>> getBundledFacilities() => _bundled.facilities;

  @override
  Future<List<Facility>> getFacilities() async {
    final bundled = await _bundled.facilities;
    try {
      return mergeNewest(
        bundled: bundled,
        saved: parseDocuments(
          await _store.list(
            'facilities',
            from: ReadFrom.cache,
            limit: _maxFacilities,
          ),
          (document) => Facility.fromMap(document.data, id: document.id),
        ),
        idOf: (facility) => facility.id,
        updatedAtOf: (facility) => facility.updatedAt,
      );
    } on DataUnavailableException {
      return bundled;
    }
  }

  @override
  Future<List<Facility>> refreshFacilities() async {
    try {
      // Firestore saves the answer in its cache, where getFacilities finds it.
      await _store.list(
        'facilities',
        from: ReadFrom.server,
        limit: _maxFacilities,
      );
    } on DataUnavailableException {
      // Offline or over the quota: the local copy is still good.
    }
    return getFacilities();
  }

  @override
  Future<Facility?> getFacility(String facilityId) async {
    for (final facility in await getFacilities()) {
      if (facility.id == facilityId) return facility;
    }
    return null;
  }

  @override
  Future<List<ServiceSchedule>> getServiceSchedules(String facilityId) async {
    final saved = await _schedules(
      facilityId,
      ReadFrom.cache,
    ).onError<DataUnavailableException>((_, _) => const []);
    // An empty cache means "never fetched", not "no services".
    if (saved.isEmpty) return _fetchSchedules(facilityId);
    if (!_freshSchedules.contains(facilityId)) {
      // Show the saved copy now, and update it for the next visit.
      unawaited(
        _fetchSchedules(
          facilityId,
        ).onError<DataUnavailableException>((_, _) => const []),
      );
    }
    return saved;
  }

  Future<List<ServiceSchedule>> _fetchSchedules(String facilityId) async {
    final schedules = await _schedules(facilityId, ReadFrom.server);
    _freshSchedules.add(facilityId);
    return schedules;
  }

  Future<List<ServiceSchedule>> _schedules(
    String facilityId,
    ReadFrom from,
  ) async => parseDocuments(
    await _store.list(
      'facilities/$facilityId/service_schedules',
      from: from,
      limit: _maxSchedules,
    ),
    (document) => ServiceSchedule.fromMap(document.data, id: document.id),
  );

  @override
  Future<List<FacilityReview>> getReviews(
    String facilityId, {
    int limit = 20,
    DateTime? before,
  }) async {
    Future<List<FacilityReview>> read(ReadFrom from) async => parseDocuments(
      await _store.list(
        'facilities/$facilityId/reviews',
        from: from,
        limit: limit,
        newestFirstBy: 'createdAt',
        before: before,
      ),
      (document) => FacilityReview.fromMap(document.data),
    );

    // Server first, unlike facilities: the cache may hold only the patient's
    // own review, which would look like the full list.
    try {
      return await read(ReadFrom.server);
    } on DataUnavailableException {
      final saved = await read(ReadFrom.cache);
      if (saved.isEmpty) rethrow;
      return saved;
    }
  }

  @override
  Future<void> saveReview(String facilityId, FacilityReview review) =>
      _store.set(
        'facilities/$facilityId/reviews/${review.patientUid}',
        review.toMap(),
        serverTimeField: 'createdAt',
      );
}
