import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/device/geolocator_location_repository.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/firestore_connection.dart';
import 'package:nhap/data/firebase/firestore_emergency_repository.dart';
import 'package:nhap/data/firebase/firestore_facility_repository.dart';
import 'package:nhap/domain/repositories/emergency_repository.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';
import 'package:nhap/domain/repositories/location_repository.dart';

// The one place that joins the domain interfaces to their implementations.
// Screens read these providers and see only the interfaces. Tests override them.

final _bundledDataProvider = Provider<BundledData>((ref) => BundledData());

final _documentStoreProvider = Provider<DocumentStore>(
  (ref) => FirestoreDocumentStore(openFirestore()),
);

final facilityRepositoryProvider = Provider<FacilityRepository>(
  (ref) => FirestoreFacilityRepository(
    store: ref.watch(_documentStoreProvider),
    bundled: ref.watch(_bundledDataProvider),
  ),
);

final emergencyRepositoryProvider = Provider<EmergencyRepository>(
  (ref) => FirestoreEmergencyRepository(
    store: ref.watch(_documentStoreProvider),
    bundled: ref.watch(_bundledDataProvider),
  ),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => const GeolocatorLocationRepository(),
);
