import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/features/booking/booking_providers.dart';
import 'package:nhap/features/booking/booking_result_screen.dart';
import 'package:nhap/features/booking/choose_doctor_screen.dart';
import 'package:nhap/features/booking/choose_hospital_screen.dart';
import 'package:nhap/features/booking/choose_time_screen.dart';
import 'package:nhap/features/booking/confirm_booking_screen.dart';
import 'package:nhap/features/care/my_care_screen.dart';
import 'package:nhap/features/coming_soon/coming_soon_screens.dart';
import 'package:nhap/features/consent/health_consent_screen.dart';
import 'package:nhap/features/first_aid/guide_screen.dart';
import 'package:nhap/features/first_aid/library_screen.dart';
import 'package:nhap/features/home/home_screen.dart';
import 'package:nhap/features/home/hospital_list_screen.dart';
import 'package:nhap/features/home/search_screen.dart';
import 'package:nhap/features/hospital/department_rosters_screen.dart';
import 'package:nhap/features/hospital/doctor_profile_screen.dart';
import 'package:nhap/features/hospital/hospital_screen.dart';
import 'package:nhap/features/hospital/reviews_screen.dart';
import 'package:nhap/features/hospital/shift_calendar_screen.dart';
import 'package:nhap/features/onboarding/onboarding_screen.dart';
import 'package:nhap/features/onboarding/splash_screen.dart';
import 'package:nhap/features/onboarding/welcome_screen.dart';
import 'package:nhap/features/profile/profile_screen.dart';
import 'package:nhap/features/sos/map_screen.dart';
import 'package:nhap/features/sos/sos_screen.dart';

/// The app's router. A provider, not a global, so each test gets a fresh one
/// and it is disposed with its scope.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = _createRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter _createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInHoldingScreen(),
      ),
      GoRoute(
        path: AppRoutes.healthConsent,
        builder: (context, state) => const HealthConsentScreen(),
      ),
      GoRoute(
        path: AppRoutes.doctorChat,
        builder: (context, state) => const DoctorChatHoldingScreen(),
      ),
      GoRoute(
        path: AppRoutes.forum,
        builder: (context, state) => const ForumHoldingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const SearchScreen(),
                  ),
                  GoRoute(
                    path: 'booking-result',
                    parentNavigatorKey: rootKey, // Covers the tab bar.
                    // Nothing to show after a restart. My Care has the visit.
                    redirect: (context, state) =>
                        state.extra is BookingResult ? null : AppRoutes.home,
                    builder: (context, state) {
                      final (:booking, :who) = state.extra! as BookingResult;
                      return BookingResultScreen(booking: booking, who: who);
                    },
                  ),
                  GoRoute(
                    path: 'hospitals',
                    builder: (context, state) => const HospitalListScreen(),
                  ),
                  // Beside the list, not inside it, so Back returns to the
                  // screen that opened the hospital.
                  GoRoute(
                    path: 'hospitals/:facilityId',
                    builder: (context, state) => HospitalScreen(
                      facilityId: state.pathParameters['facilityId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'reviews',
                        builder: (context, state) => ReviewsScreen(
                          facilityId: state.pathParameters['facilityId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'shifts',
                        builder: (context, state) => ShiftCalendarScreen(
                          facilityId: state.pathParameters['facilityId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'rosters',
                        builder: (context, state) => DepartmentRostersScreen(
                          facilityId: state.pathParameters['facilityId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'doctors/:clinicianId',
                    builder: (context, state) => DoctorProfileScreen(
                      clinicianId: state.pathParameters['clinicianId']!,
                    ),
                  ),
                  // The same library as in SOS, so Back returns to Home.
                  GoRoute(
                    path: 'guides',
                    builder: (context, state) => const LibraryScreen(),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.book,
                builder: (context, state) => const ChooseHospitalScreen(),
                routes: [
                  GoRoute(
                    path: ':facilityId',
                    builder: (context, state) => ChooseDoctorScreen(
                      facilityId: state.pathParameters['facilityId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'date',
                        parentNavigatorKey: rootKey, // Covers the tab bar.
                        builder: (context, state) =>
                            ChooseTimeScreen(_bookingTarget(state)),
                      ),
                      GoRoute(
                        path: 'confirm',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) {
                          final chosen = state.uri.queryParameters;
                          return ConfirmBookingScreen(
                            target: _bookingTarget(state),
                            serviceName: chosen['service'] ?? '',
                            day: DateTime.parse('${chosen['day']}T00:00:00Z'),
                            minute: int.parse(chosen['minute']!),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sos,
                builder: (context, state) => const SosScreen(),
                routes: [
                  GoRoute(
                    path: 'map',
                    parentNavigatorKey: rootKey, // Covers the tab bar.
                    builder: (context, state) => const MapScreen(),
                  ),
                  GoRoute(
                    path: 'guides',
                    builder: (context, state) => const LibraryScreen(),
                  ),
                  // Beside the library, not inside it, so Back from a guide
                  // returns to the screen that opened it.
                  GoRoute(
                    path: 'guides/:guideId',
                    parentNavigatorKey: rootKey, // Covers the tab bar.
                    builder: (context, state) =>
                        GuideScreen(guideId: state.pathParameters['guideId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.care,
                builder: (context, state) => const MyCareScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

BookingTarget _bookingTarget(GoRouterState state) => (
  facilityId: state.pathParameters['facilityId']!,
  department: state.uri.queryParameters['department'] ?? '',
  clinicianId: state.uri.queryParameters['doctor'],
);

/// Four-tab shell. Wraps the active tab body in SafeArea so content never
/// sits behind the system status bar or gesture navigation bar.
class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false, // NavigationBar handles its own bottom inset
        child: shell,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'SOS',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'My Care',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
