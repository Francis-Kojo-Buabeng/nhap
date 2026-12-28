import 'dart:async';

import 'package:nhap/data/firebase/document_store.dart';
import 'package:nhap/domain/models/appointment.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/coordinates.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/facility_review.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/domain/models/month_shift_roster.dart';
import 'package:nhap/domain/models/operational_status.dart';
import 'package:nhap/domain/models/service_schedule.dart';
import 'package:nhap/domain/repositories/auth_repository.dart';
import 'package:nhap/domain/repositories/booking_repository.dart';
import 'package:nhap/domain/repositories/clip_player.dart';
import 'package:nhap/domain/repositories/connection_repository.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';
import 'package:nhap/domain/repositories/emergency_repository.dart';
import 'package:nhap/domain/repositories/facility_repository.dart';
import 'package:nhap/domain/repositories/location_repository.dart';
import 'package:nhap/domain/repositories/roster_repository.dart';
import 'package:nhap/domain/repositories/settings_repository.dart';

final testDate = DateTime.utc(2026, 12, 26, 12);

Facility buildFacility(
  String id, {
  double latitude = 6.686,
  double longitude = -1.5738,
  String district = 'Oforikrom',
  String? name,
  DateTime? updatedAt,
  bool has24hrEmergency = true,
  OperationalStatus operationalStatus = OperationalStatus.open,
  String address = '',
  bool nhisAccredited = true,
  double averageRating = 0,
  int reviewCount = 0,
  List<OpeningHours> openingHours = const [],
  List<FacilityDepartment> departments = const [],
}) => Facility(
  id: id,
  name: name ?? id,
  photoUrl: '',
  aboutFullText: '',
  level: FacilityLevel.chps,
  region: 'Ashanti',
  district: district,
  address: address,
  latitude: latitude,
  longitude: longitude,
  deskPhone: '0300000011',
  whatsappPhone: '233300000012',
  emergencyPhone: '0300000013',
  nhisAccredited: nhisAccredited,
  has24hrEmergency: has24hrEmergency,
  hasAmbulance: false,
  availableBeds: 0,
  operationalStatus: operationalStatus,
  averageRating: averageRating,
  reviewCount: reviewCount,
  departments: departments,
  capabilities: const [],
  openingHours: openingHours,
  updatedAt: updatedAt ?? testDate,
);

/// A phone with no internet: refreshing gives back [facilities] unless
/// [refreshed] is set.
class FakeFacilityRepository implements FacilityRepository {
  FakeFacilityRepository({
    this.facilities = const [],
    this.refreshed,
    this.services,
    this.reviews,
  });

  final List<Facility> facilities;
  final List<Facility>? refreshed;

  /// Null means none are saved and there is no internet.
  List<ServiceSchedule>? services;
  List<FacilityReview>? reviews;
  int refreshes = 0;

  @override
  Future<List<Facility>> getBundledFacilities() async => facilities;

  @override
  Future<List<Facility>> getFacilities() async => facilities;

  @override
  Future<List<Facility>> refreshFacilities() async {
    refreshes++;
    return refreshed ?? facilities;
  }

  @override
  Future<Facility?> getFacility(String facilityId) async =>
      facilities.where((f) => f.id == facilityId).firstOrNull;

  @override
  Future<List<ServiceSchedule>> getServiceSchedules(String facilityId) async =>
      services ?? (throw const DataUnavailableException());

  @override
  Future<List<FacilityReview>> getReviews(
    String facilityId, {
    int limit = 20,
    DateTime? before,
  }) async => reviews ?? (throw const DataUnavailableException());

  @override
  Future<void> saveReview(String facilityId, FacilityReview review) =>
      throw const DataUnavailableException();
}

ServiceSchedule buildService(
  String name, {
  String departmentName = 'Eye care',
  int dayOfWeek = 1,
  String startTime = '08:00',
  String endTime = '17:00',
  bool nhisCovered = true,
  double estimatedCostGhs = 20,
  OperationalStatus operationalStatus = OperationalStatus.open,
}) => ServiceSchedule(
  id: '${name}_$dayOfWeek',
  departmentName: departmentName,
  serviceName: name,
  iconKey: 'eye',
  dayOfWeek: dayOfWeek,
  startTime: startTime,
  endTime: endTime,
  nhisCovered: nhisCovered,
  estimatedCostGhs: estimatedCostGhs,
  operationalStatus: operationalStatus,
  updatedAt: testDate,
);

FacilityReview buildReview(String name, int rating) => FacilityReview(
  patientUid: name,
  patientName: name,
  rating: rating,
  comment: 'Comment by $name',
  createdAt: testDate,
);

/// Nobody is signed in until [signInAsGuest], unless [user] is given.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._user, this.isOnline = true});

  AuthUser? _user;
  bool isOnline;
  int guestSignIns = 0;
  final _changes = StreamController<AuthUser?>.broadcast();

  void become(AuthUser user) => _changes.add(_user = user);

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> watchUser() => Stream.multi((listener) {
    listener.add(_user);
    final changes = _changes.stream.listen(listener.add);
    // Not returned: its future never ends inside a widget test's fake time.
    listener.onCancel = () => unawaited(changes.cancel());
  });

  @override
  Future<AuthUser> signInAsGuest() async {
    guestSignIns++;
    if (!isOnline) throw const AuthException(AuthFailure.networkUnavailable);
    const guest = AuthUser(uid: 'guest', isGuest: true);
    become(guest);
    return guest;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Clinician buildClinician(
  String id, {
  String facilityId = 'KNUST',
  String departmentName = 'Eye care',
  String? fullName,
  bool acceptingTeleconsults = true,
}) => Clinician(
  id: id,
  facilityId: facilityId,
  facilityName: facilityId,
  departmentName: departmentName,
  fullName: fullName ?? 'Dr. $id',
  roleTitle: 'Medical officer',
  specialty: 'Eye health',
  bio: '',
  avatarUrl: '',
  acceptingTeleconsults: acceptingTeleconsults,
  updatedAt: testDate,
);

/// With no [clinicians], a phone that has none saved and no internet.
class FakeRosterRepository implements RosterRepository {
  FakeRosterRepository({
    this.clinicians = const [],
    this.dailyCodes,
    this.codesOf = const {},
    this.unreadable = const {},
  });

  List<Clinician> clinicians;

  /// Every clinician's shifts, every month. Null means not published.
  Map<String, ShiftCode>? dailyCodes;

  /// One clinician's own shifts, used in place of [dailyCodes].
  final Map<String, Map<String, ShiftCode>> codesOf;

  /// Clinicians whose rosters are not saved, with no internet.
  Set<String> unreadable;

  final searches = <String>[];

  List<Clinician> get _saved =>
      clinicians.isEmpty ? throw const DataUnavailableException() : clinicians;

  @override
  Future<List<Clinician>> getClinicians(String facilityId) async =>
      _saved.where((c) => c.facilityId == facilityId).toList();

  @override
  Future<List<Clinician>> searchClinicians(
    String query, {
    int limit = 20,
  }) async {
    searches.add(query);
    return _saved
        .where((c) => c.fullName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<Clinician?> getClinician(String clinicianId) async =>
      _saved.where((c) => c.id == clinicianId).firstOrNull;

  @override
  Future<MonthShiftRoster?> getRoster(
    String clinicianId,
    String monthKey,
  ) async => switch (codesOf[clinicianId] ?? dailyCodes) {
    _ when unreadable.contains(clinicianId) =>
      throw const DataUnavailableException(),
    final codes? => MonthShiftRoster(
      clinicianId: clinicianId,
      monthKey: monthKey,
      dailyCodes: codes,
      updatedAt: testDate,
    ),
    null => null,
  };
}

KnowledgePack buildGuide(
  String id, {
  KnowledgeKind kind = KnowledgeKind.emergency,
  int sortOrder = 1,
  List<String> keywords = const [],
  Map<String, String> audioAssets = const {},
  int stepCount = 1,
}) => KnowledgePack(
  id: id,
  kind: kind,
  sortOrder: sortOrder,
  category: KnowledgeCategory.injuries,
  title: 'Title of $id',
  summary: '',
  steps: List.filled(
    stepCount,
    const GuideStep(title: 'Press', text: 'Press hard.'),
  ),
  warningText: 'Get medical help if it does not stop.',
  sources: const [],
  keywords: keywords,
  audioAssets: audioAssets,
  updatedAt: testDate,
);

EmergencyNumberList buildNumbers({String ambulance = '193'}) =>
    EmergencyNumberList(
      numbers: [
        EmergencyNumber(
          code: 'AMBULANCE',
          label: 'Ambulance',
          number: ambulance,
        ),
        const EmergencyNumber(
          code: 'ALL_SERVICES',
          label: 'All services',
          number: '112',
        ),
        const EmergencyNumber(code: 'POLICE', label: 'Police', number: '191'),
        const EmergencyNumber(code: 'FIRE', label: 'Fire', number: '192'),
      ],
      updatedAt: testDate,
    );

/// [saved] stands for the Firestore cache, which can be slow to answer.
class FakeEmergencyRepository implements EmergencyRepository {
  FakeEmergencyRepository({this.saved, this.guides = const []});

  final Future<EmergencyNumberList>? saved;
  final List<KnowledgePack> guides;
  int numberRefreshes = 0;

  @override
  Future<EmergencyNumberList> getBundledEmergencyNumbers() async =>
      buildNumbers();

  @override
  Future<EmergencyNumberList> getEmergencyNumbers() async =>
      await saved ?? buildNumbers();

  @override
  Future<EmergencyNumberList> refreshEmergencyNumbers() {
    numberRefreshes++;
    return getEmergencyNumbers();
  }

  @override
  Future<List<KnowledgePack>> getBundledKnowledgePacks() async => guides;

  @override
  Future<List<KnowledgePack>> getKnowledgePacks() async => guides;

  @override
  Future<List<KnowledgePack>> refreshKnowledgePacks() async => guides;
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

/// The server answers only when a test completes [answer].
class FakeBookingRepository implements BookingRepository {
  final sent = <Appointment>[];
  final answer = Completer<bool>();

  /// False when nothing can be saved, even on the phone.
  bool isAvailable = true;

  @override
  Future<SentBooking> requestBooking({
    required String patientUid,
    required String facilityId,
    required String facilityName,
    required String departmentName,
    required String appointmentDate,
    required String timeSlot,
    required bool nhisCovered,
    required double estimatedCostGhs,
    String? serviceName,
    String? clinicianId,
    String? clinicianName,
    String? reason,
  }) async {
    if (!isAvailable) throw const DataUnavailableException();
    final appointment = Appointment(
      id: 'new',
      bookingReference: 'NHAP-849213',
      patientUid: patientUid,
      facilityId: facilityId,
      facilityName: facilityName,
      clinicianId: clinicianId,
      clinicianName: clinicianName,
      departmentName: departmentName,
      serviceName: serviceName,
      appointmentDate: appointmentDate,
      timeSlot: timeSlot,
      reason: reason,
      nhisCovered: nhisCovered,
      estimatedCostGhs: estimatedCostGhs,
      status: AppointmentStatus.pending,
      isWaitingToSend: true,
    );
    sent.add(appointment);
    return (appointment: appointment, isAccepted: answer.future);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.code, this.isWelcomeSeen = true]);

  String? code;
  bool isWelcomeSeen;

  /// Set this to hold back the saved code.
  Future<void>? delay;

  @override
  Future<String?> getAudioLanguageCode() async {
    final saved = code;
    await delay;
    return saved;
  }

  @override
  Future<void> saveAudioLanguageCode(String code) async => this.code = code;

  @override
  Future<bool> hasSeenWelcome() async => isWelcomeSeen;

  @override
  Future<void> saveWelcomeSeen() async => isWelcomeSeen = true;

  final consents = <String>{};

  @override
  Future<bool> hasHealthConsent(String uid) async => consents.contains(uid);

  @override
  Future<void> saveHealthConsent(String uid) async => consents.add(uid);
}

class FakeConnectionRepository implements ConnectionRepository {
  FakeConnectionRepository({this.isConnected = true});

  final bool isConnected;

  @override
  Stream<bool> watchIsConnected() => Stream.value(isConnected);
}

/// A 48 second clip that moves only when a test calls [moveTo].
class FakeClipPlayer implements ClipPlayer {
  FakeClipPlayer({this.unreadable = const {}});

  static const duration = Duration(seconds: 48);

  /// Listed files that will not open.
  final Set<String> unreadable;
  final _progress = StreamController<ClipProgress>.broadcast();
  String? path;
  bool isPlaying = false;
  bool isDisposed = false;
  Duration position = Duration.zero;

  void moveTo(Duration time) {
    position = time;
    _progress.add((
      isPlaying: isPlaying,
      isFinished: time >= duration,
      position: time,
      duration: duration,
    ));
  }

  @override
  Future<bool> load(String assetPath) async {
    path = assetPath;
    return !unreadable.contains(assetPath);
  }

  @override
  Future<void> play() async {
    isPlaying = true;
    moveTo(position);
  }

  @override
  Future<void> pause() async {
    isPlaying = false;
    moveTo(position);
  }

  @override
  Future<void> rewind() async {
    isPlaying = false;
    moveTo(Duration.zero);
  }

  @override
  Stream<ClipProgress> get progress => _progress.stream;

  @override
  Future<void> dispose() async {
    isDisposed = true;
    isPlaying = false;
    await _progress.close();
  }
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
    void Function({required bool isAccepted})? onAnswer,
  }) async {
    if (!isAvailable) throw const DataUnavailableException();
    cache[path] = data;
    pending.add(path);
    if (onAnswer != null) _waiting.add((path, onAnswer));
    _changes.add(null);
  }

  /// Writes the server has not answered yet.
  final pending = <String>{};
  final _waiting = <(String, void Function({required bool isAccepted}))>[];
  final _changes = StreamController<void>.broadcast();

  /// The internet comes back. A refused write is undone, as Firestore does.
  void answerWrites({required bool isAccepted}) {
    for (final (path, onAnswer) in _waiting) {
      if (!isAccepted) cache.remove(path);
      onAnswer(isAccepted: isAccepted);
    }
    _waiting.clear();
    pending.clear();
    _changes.add(null);
  }

  @override
  Future<void> update(String path, Map<String, dynamic> changes) async {
    cache[path] = {...cache[path]!, ...changes};
    pending.add(path);
    _changes.add(null);
  }

  @override
  Stream<List<WatchedDocument>> watch(
    String collection, {
    required String field,
    required String isEqualTo,
    required String highestFirstBy,
    required int limit,
  }) async* {
    List<WatchedDocument> now() {
      final found =
          cache.entries
              .where(
                (entry) =>
                    entry.key.startsWith('$collection/') &&
                    entry.value[field] == isEqualTo,
              )
              .toList()
            ..sort(
              (a, b) => (b.value[highestFirstBy] as String).compareTo(
                a.value[highestFirstBy] as String,
              ),
            );
      return [
        for (final MapEntry(key: path, value: data) in found.take(limit))
          (
            document: (id: path.split('/').last, data: data),
            isPending: pending.contains(path),
          ),
      ];
    }

    yield now();
    yield* _changes.stream.map((_) => now());
  }

  Map<String, Map<String, dynamic>> _open(ReadFrom from, String path) {
    reads.add((from, path));
    if (!isAvailable || (from == ReadFrom.server && !isOnline)) {
      throw const DataUnavailableException();
    }
    return from == ReadFrom.cache ? cache : server;
  }
}
