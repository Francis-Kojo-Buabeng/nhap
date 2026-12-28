/// Every route path. Use these instead of writing paths in screens.
///
/// In its own file so that screens can use it without importing the router,
/// which imports the screens.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';

  static const String home = '/home';
  static const String sos = '/sos';
  static const String care = '/care';
  static const String profile = '/profile';

  static const String search = '$home/search';
  static const String hospitals = '$home/hospitals';
  static const String homeGuides = '$home/guides';

  static String hospital(String facilityId) => '$hospitals/$facilityId';
  static String shifts(String facilityId) => '${hospital(facilityId)}/shifts';
  static String rosters(String facilityId) => '${hospital(facilityId)}/rosters';
  static String doctor(String clinicianId) => '$home/doctors/$clinicianId';
  static String reviews(String facilityId) => '${hospital(facilityId)}/reviews';

  // Holding screens until their tasks are built.
  static const String signIn = '/sign-in';
  static const String doctorChat = '/doctor-chat';
  static const String forum = '/forum';
  static const String book = '/book';

  static String bookAt(String facilityId) => '$book/$facilityId';

  static const String emergencyMap = '$sos/map';
  static const String guides = '$sos/guides';

  static String guide(String guideId) => '$guides/$guideId';
}
