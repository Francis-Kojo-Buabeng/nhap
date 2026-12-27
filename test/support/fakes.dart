import 'dart:async';

import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';
import 'package:nhap/domain/repositories/location_repository.dart';

final testDate = DateTime.utc(2026, 12, 26, 12);

Facility buildFacility(
  String id, {
  double latitude = 6.686,
  double longitude = -1.5738,
  String district = 'Oforikrom',
  String? name,
  DateTime? updatedAt,
}) => Facility(
  id: id,
  name: name ?? id,
  photoUrl: '',
  aboutFullText: '',
  level: FacilityLevel.chps,
  region: 'Ashanti',
  district: district,
  address: '',
  latitude: latitude,
  longitude: longitude,
  deskPhone: '',
  whatsappPhone: '',
  emergencyPhone: '',
  nhisAccredited: true,
  has24hrEmergency: true,
  hasAmbulance: false,
  availableBeds: 0,
  operationalStatus: OperationalStatus.open,
  averageRating: 0,
  reviewCount: 0,
  departments: const [],
  capabilities: const [],
  openingHours: const [],
  updatedAt: updatedAt ?? testDate,
);

/// A phone with no internet: refreshing gives back [facilities] unless
/// [refreshed] is set.
class FakeFacilityRepository implements FacilityRepository {
  FakeFacilityRepository({this.facilities = const [], this.refreshed});

  final List<Facility> facilities;
  final List<Facility>? refreshed;

  @override
  Future<List<Facility>> getFacilities() async => facilities;

  @override
  Future<List<Facility>> refreshFacilities() async => refreshed ?? facilities;

  @override
  Future<Facility?> getFacility(String facilityId) async =>
      facilities.where((f) => f.id == facilityId).firstOrNull;

  @override
  Future<List<ServiceSchedule>> getServiceSchedules(String facilityId) =>
      throw const DataUnavailableException();

  @override
  Future<List<FacilityReview>> getReviews(
    String facilityId, {
    int limit = 20,
    DateTime? before,
  }) => throw const DataUnavailableException();

  @override
  Future<void> saveReview(String facilityId, FacilityReview review) =>
      throw const DataUnavailableException();
}

class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({
    this.lastKnown,
    this.current,
    this.problem = LocationProblem.refused,
  });

  DevicePosition? lastKnown;

  /// Null means there is none, because of [problem].
  Future<DevicePosition?>? current;
  LocationProblem problem;

  final openedSettings = <LocationProblem>[];
  int attempts = 0;

  @override
  Future<DevicePosition?> getLastKnownPosition() async => lastKnown;

  @override
  Future<LocationResult> getCurrentPosition() async {
    attempts++;
    final position = await current;
    return (position: position, problem: position == null ? problem : null);
  }

  @override
  Future<void> openSettings(LocationProblem problem) async =>
      openedSettings.add(problem);
}

/// Firestore in memory. Like the real one, a server read fills the cache.
class FakeDocumentStore implements DocumentStore {
  /// Documents by path.
  final Map<String, Map<String, dynamic>> cache = {};
  final Map<String, Map<String, dynamic>> server = {};

  bool isOnline = true;

  /// False when Firebase could not start.
  bool isAvailable = true;

  final reads = <(ReadFrom, String)>[];

  @override
  Future<List<StoredDocument>> list(
    String collection, {
    required ReadFrom from,
    required int limit,
    String? newestFirstBy,
    DateTime? before,
  }) async {
    final isMatch = RegExp('^${RegExp.escape(collection)}/[^/]+\$').hasMatch;
    final source = _open(from, collection);
    final found = {
      for (final entry in source.entries)
        if (isMatch(entry.key)) entry.key: entry.value,
    };
    if (from == ReadFrom.server) cache.addAll(found);
    return [
      for (final MapEntry(:key, :value) in found.entries.take(limit))
        (id: key.split('/').last, data: value),
    ];
  }

  @override
  Future<Map<String, dynamic>?> get(
    String path, {
    required ReadFrom from,
  }) async {
    final data = _open(from, path)[path];
    if (from == ReadFrom.cache && data == null) {
      throw const DataUnavailableException(); // As Firestore does.
    }
    if (from == ReadFrom.server && data != null) cache[path] = data;
    return data;
  }

  @override
  Future<void> set(
    String path,
    Map<String, dynamic> data, {
    required String serverTimeField,
  }) async => cache[path] = data;

  Map<String, Map<String, dynamic>> _open(ReadFrom from, String path) {
    reads.add((from, path));
    if (!isAvailable || (from == ReadFrom.server && !isOnline)) {
      throw const DataUnavailableException();
    }
    return from == ReadFrom.cache ? cache : server;
  }
}
