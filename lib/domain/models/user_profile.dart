import 'package:nhap/domain/models/map_reader.dart';

/// A registered patient: `users/{patientUid}`. Guests have no profile document.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.nhisNumber,
    required this.preferredLanguage,
    this.fcmToken,
    this.createdAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, {required String uid}) {
    final reader = MapReader(map, 'UserProfile');
    return UserProfile(
      uid: uid,
      fullName: reader.string('fullName'),
      email: reader.string('email'),
      phoneNumber: reader.stringOrNull('phoneNumber'),
      nhisNumber: reader.stringOrNull('nhisNumber'),
      preferredLanguage: reader.string('preferredLanguage'),
      fcmToken: reader.stringOrNull('fcmToken'),
      createdAt: reader.dateOrNull('createdAt'),
    );
  }

  /// The Firebase Auth user ID, which is also the document ID.
  final String uid;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? nhisNumber;

  /// Language code for first-aid audio only.
  final String preferredLanguage;

  /// Absent until the patient allows notifications.
  final String? fcmToken;

  /// Null until the server has set it, so sort null as newest.
  final DateTime? createdAt;

  /// The schema fields only, without the document ID. Absent optional fields
  /// are left out.
  Map<String, dynamic> toMap() => {
    'fullName': fullName,
    'email': email,
    'phoneNumber': ?phoneNumber,
    'nhisNumber': ?nhisNumber,
    'preferredLanguage': preferredLanguage,
    'fcmToken': ?fcmToken,
    'createdAt': ?createdAt,
  };
}
