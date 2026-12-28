import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhap/core/router/app_routes.dart';
import 'package:nhap/features/care/my_care_screen.dart';
import 'package:nhap/features/first_aid/guide_screen.dart';
import 'package:nhap/features/first_aid/library_screen.dart';
import 'package:nhap/features/home/home_screen.dart';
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
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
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
