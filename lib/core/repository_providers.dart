import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/data/device/device_connection_repository.dart';
import 'package:nhap/data/device/geolocator_location_repository.dart';
import 'package:nhap/data/device/just_audio_clip_player.dart';
import 'package:nhap/data/device/preferences_settings_repository.dart';
import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/data/firebase/firebase_auth_repository.dart';
import 'package:nhap/data/firebase/firestore_booking_repository.dart';
import 'package:nhap/data/firebase/firestore_connection.dart';
import 'package:nhap/data/firebase/firestore_emergency_repository.dart';
import 'package:nhap/data/firebase/firestore_facility_repository.dart';
import 'package:nhap/data/firebase/firestore_roster_repository.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';
import 'package:nhap/domain/repositories/booking_repository.dart';
import 'package:nhap/domain/repositories/clip_player.dart';
import 'package:nhap/domain/repositories/connection_repository.dart';
import 'package:nhap/domain/repositories/emergency_repository.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';
import 'package:nhap/domain/repositories/location_repository.dart';
import 'package:nhap/domain/repositories/roster_repository.dart';
import 'package:nhap/domain/repositories/settings_repository.dart';

// The one place that joins the domain interfaces to their implementations.
// Screens read these providers and see only the interfaces. Tests override them.

final _bundledDataProvider = Provider<BundledData>((ref) => BundledData());

final _firebaseProvider = Provider<Future<FirebaseServices?>>(
  (ref) => openFirebase(),
);

final _documentStoreProvider = Provider<DocumentStore>(
  (ref) => FirestoreDocumentStore(
    ref.watch(_firebaseProvider).then((firebase) => firebase?.firestore),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    ref.watch(_firebaseProvider).then((firebase) => firebase?.auth),
  ),
);

final facilityRepositoryProvider = Provider<FacilityRepository>(
  (ref) => FirestoreFacilityRepository(
    store: ref.watch(_documentStoreProvider),
    bundled: ref.watch(_bundledDataProvider),
  ),
);

final rosterRepositoryProvider = Provider<RosterRepository>(
  (ref) => FirestoreRosterRepository(store: ref.watch(_documentStoreProvider)),
);

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => FirestoreBookingRepository(store: ref.watch(_documentStoreProvider)),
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

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => PreferencesSettingsRepository(),
);

final connectionRepositoryProvider = Provider<ConnectionRepository>(
  (ref) => DeviceConnectionRepository(),
);

/// Makes a new player. Whoever makes one must dispose it.
final clipPlayerFactoryProvider = Provider<ClipPlayer Function()>(
  (ref) => JustAudioClipPlayer.new,
);
