import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../analytics/analytics_providers.dart';
import '../widgets/app_shell.dart';

import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/submit/presentation/submit_screen.dart';
import '../../features/thread/presentation/thread_screen.dart';

/// Application routes. Plain (non-redirecting) config — auth-gated actions guard
/// themselves and push `/signin` as needed.
final routerProvider = Provider<GoRouter>((ref) {
  final analytics = ref.read(analyticsProvider);
  return GoRouter(
    initialLocation: '/',
    // Route names double as analytics screen names; ids never reach analytics.
    observers: [AnalyticsRouteObserver(analytics)],
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            observers: [AnalyticsRouteObserver(analytics)],
            routes: [
              GoRoute(
                path: '/',
                name: 'feed',
                builder: (context, state) => const FeedScreen(),
                routes: [
                  GoRoute(
                    path: 'thread/:id',
                    name: 'thread',
                    builder: (context, state) =>
                        ThreadScreen(postId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [AnalyticsRouteObserver(analytics)],
            routes: [
              GoRoute(
                path: '/submit',
                name: 'submit',
                builder: (context, state) => const SubmitScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [AnalyticsRouteObserver(analytics)],
            routes: [
              GoRoute(
                path: '/profile',
                name: 'account',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/signin',
        name: 'sign_in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'sign_up',
        builder: (context, state) => const SignUpScreen(),
      ),
    ],
  );
});
