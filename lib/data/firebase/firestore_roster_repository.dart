import 'dart:async';

import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/parse_documents.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/domain/repositories/roster_repository.dart';

/// Clinicians and shifts from Firestore, saved copies first.
///
/// Clinicians are always read as one list and filtered on the phone. Reading
/// only one hospital would leave a part of the list in the cache, which would
/// then look like all of it.
class FirestoreRosterRepository implements RosterRepository {
  FirestoreRosterRepository({required this._store});

  final DocumentStore _store;

  // Protects the daily quota. Far above the current data.
  static const _maxClinicians = 200;

  /// Shared, so screens that ask together cause one read.
  Future<List<Clinician>>? _fetching;
  bool _isFresh = false;

  /// Rosters fetched since the app opened, by document path.
  final _freshRosters = <String>{};

  /// Rosters the server said do not exist, so that is asked once per launch.
  final _unpublished = <String>{};

  @override
  Future<List<Clinician>> getClinicians(String facilityId) async => [
    for (final clinician in await _clinicians())
      if (clinician.facilityId == facilityId) clinician,
  ];

  @override
  Future<List<Clinician>> searchClinicians(
    String query, {
    int limit = 20,
  }) async {
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    return (await _clinicians())
        .where((clinician) {
          final text = [
            clinician.fullName,
            clinician.roleTitle,
            clinician.specialty,
            clinician.departmentName,
          ].join(' ').toLowerCase();
          return words.every(text.contains);
        })
        .take(limit)
        .toList();
  }

  @override
  Future<Clinician?> getClinician(String clinicianId) async {
    for (final clinician in await _clinicians()) {
      if (clinician.id == clinicianId) return clinician;
    }
    return null;
  }

  Future<List<Clinician>> _clinicians() async {
    // Before the read: a fetch can finish while the cache is being read.
    final isFresh = _isFresh;
    final List<Clinician> saved;
    try {
      saved = await _list(ReadFrom.cache);
    } on DataUnavailableException {
      return _fetch(); // The phone could not answer, which is not "none".
    }
    if (isFresh) return saved;
    // An empty cache means "never fetched", not "no clinicians".
    if (saved.isEmpty) return _fetch();
    // Show the saved copy now, and update it for the next visit.
    unawaited(_fetch().onError<DataUnavailableException>((_, _) => const []));
    return saved;
  }

  Future<List<Clinician>> _fetch() => _fetching ??= () async {
    try {
      final clinicians = await _list(ReadFrom.server);
      _isFresh = true;
      return clinicians;
    } finally {
      _fetching = null;
    }
  }();

  Future<List<Clinician>> _list(ReadFrom from) async => parseDocuments(
    await _store.list('clinicians', from: from, limit: _maxClinicians),
    (document) => Clinician.fromMap(document.data, id: document.id),
  );

  @override
  Future<MonthShiftRoster?> getRoster(
    String clinicianId,
    String monthKey,
  ) async {
    final path = 'clinicians/$clinicianId/shifts/$monthKey';
    if (_unpublished.contains(path)) return null;
    Future<MonthShiftRoster?> fetch() async {
      final data = await _store.get(path, from: ReadFrom.server);
      _freshRosters.add(path);
      if (data != null) return _roster(clinicianId, data);
      _unpublished.add(path);
      return null;
    }

    final Map<String, dynamic>? saved;
    try {
      saved = await _store.get(path, from: ReadFrom.cache);
    } on DataUnavailableException {
      return fetch();
    }
    if (saved == null) return fetch();
    if (!_freshRosters.contains(path)) {
      unawaited(fetch().onError<DataUnavailableException>((_, _) => null));
    }
    return _roster(clinicianId, saved);
  }

  /// A broken roster is "we do not know", never "not published".
  static MonthShiftRoster _roster(
    String clinicianId,
    Map<String, dynamic> data,
  ) {
    final parsed = parseDocuments(
      [(id: clinicianId, data: data)],
      (document) =>
          MonthShiftRoster.fromMap(document.data, clinicianId: clinicianId),
    );
    return parsed.firstOrNull ?? (throw const DataUnavailableException());
  }
}
