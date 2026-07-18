import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/main_layout.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/projects/presentation/projects_screen.dart';
import '../../features/project_details/presentation/project_details_screen.dart';
import '../../features/compare_projects/presentation/compare_projects_screen.dart';
import '../../features/authority_performance/presentation/authority_performance_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainLayout(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
              routes: [
                GoRoute(
                  path: 'authorities',
                  name: 'authorities',
                  builder: (context, state) => const AuthorityPerformanceScreen(),
                ),
              ],
            ),
          ],
        ),
        // Tab 2: Projects
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/projects',
              name: 'projects',
              builder: (context, state) {
                final authority = state.uri.queryParameters['authority'];
                return ProjectsScreen(initialAuthority: authority);
              },
              routes: [
                GoRoute(
                  path: ':id',
                  name: 'project_details',
                  builder: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    return ProjectDetailsScreen(projectId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        // Tab 3: Compare
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/compare',
              name: 'compare',
              builder: (context, state) => const CompareProjectsScreen(),
            ),
          ],
        ),
        // Tab 4: Analytics
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/analytics',
              name: 'analytics',
              builder: (context, state) => const AnalyticsScreen(),
            ),
          ],
        ),
        // Tab 5: Notifications
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/notifications',
              name: 'notifications',
              builder: (context, state) => const NotificationsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
