/// Every route path. Use these instead of writing paths in screens.
///
/// In its own file so that screens can use it without importing the router,
/// which imports the screens.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String sos = '/sos';
  static const String care = '/care';
  static const String profile = '/profile';

  static const String emergencyMap = '$sos/map';
  static const String guides = '$sos/guides';

  static String guide(String guideId) => '$guides/$guideId';
}
