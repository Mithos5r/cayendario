import 'package:calendar/calendar.dart';
import 'package:dashboard/dashboard.dart';
import 'package:event_form/event_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:groups/groups.dart' hide myGroupsProvider, currentUserProvider;
import 'package:groups/providers/groups_provider.dart' as gprov;
import 'package:login/login.dart';
import 'package:profile/profile.dart';

import 'shell.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      if (authState.status == AuthStatus.initial) return null;
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isAuthRoute = switch (state.matchedLocation) {
        '/login' || '/create-account' || '/forgot-password' => true,
        _ => false,
      };

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/create-account',
        builder: (_, _) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            Shell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (_, _) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (_, _) => const GroupsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/event/add',
        builder: (_, state) {
          final dateStr = state.uri.queryParameters['date'];
          final initialDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
          return EventFormScreen(initialDate: initialDate);
        },
      ),
      GoRoute(
        path: '/event/:id',
        builder: (_, state) => EventFormScreen(
          eventId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/group/:id',
        builder: (_, state) => GroupDetailScreen(
          groupId: state.pathParameters['id']!,
        ),
      ),
    ],
  );

  ref.listen(authNotifierProvider, (prev, next) {
    if (prev?.status != next.status) {
      if (prev?.status == AuthStatus.authenticated &&
          next.status == AuthStatus.unauthenticated) {
        ref.invalidate(upcomingEventsProvider);
        ref.invalidate(myGroupsProvider);
        ref.invalidate(monthEventsProvider);
        ref.invalidate(gprov.myGroupsProvider);
        ref.invalidate(gprov.currentUserProvider);
        ref.invalidate(gprov.groupDetailProvider);
        ref.invalidate(gprov.groupMembersProvider);
        ref.invalidate(currentUserProvider);
        ref.invalidate(calendarEventsProvider);
        ref.invalidate(eventDetailProvider);
        ref.invalidate(searchUsersProvider);
        ref.invalidate(myGroupsForEventProvider);
      }
      router.refresh();
    }
  });

  return router;
});
