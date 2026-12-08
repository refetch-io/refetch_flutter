import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../analytics/analytics_providers.dart';
import '../widgets/app_shell.dart';

import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/channels/presentation/channel_screen.dart';
import '../../features/channels/presentation/channels_screen.dart';
import '../../features/feed/presentation/domain_screen.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/past/domain/past_day.dart';
import '../../features/past/presentation/past_days.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/topics/presentation/topic_screen.dart';
import '../../features/moderation/presentation/mutes_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/people/presentation/people_list_screen.dart';
import '../../features/people/presentation/user_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/saves/presentation/saved_screen.dart';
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
                  ..._detailRoutes(),
                  GoRoute(
                    path: 'search',
                    name: 'search',
                    builder: (context, state) => const SearchScreen(),
                  ),
                  GoRoute(
                    path: 'submit',
                    name: 'submit',
                    builder: (context, state) => const SubmitScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [AnalyticsRouteObserver(analytics)],
            routes: [
              GoRoute(
                path: '/channels',
                name: 'channels',
                builder: (context, state) => const ChannelsScreen(),
                routes: _detailRoutes('channels'),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [AnalyticsRouteObserver(analytics)],
            routes: [
              GoRoute(
                path: '/stats',
                name: 'stats',
                builder: (context, state) => const StatsScreen(),
                routes: _detailRoutes('stats'),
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
                routes: [
                  ..._detailRoutes('account'),
                  GoRoute(
                    path: 'saved',
                    name: 'saved',
                    builder: (context, state) => const SavedScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    name: 'notifications',
                    builder: (context, state) => const NotificationsScreen(),
                  ),
                  GoRoute(
                    path: 'muted',
                    name: 'muted',
                    builder: (context, state) => const MutesScreen(),
                  ),
                ],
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

/// Screens a tab can open on its own stack. Names are prefixed outside
/// Home, since go_router needs them unique (`thread`, `channels_thread`).
List<GoRoute> _detailRoutes([String? tab]) {
  String name(String screen) => tab == null ? screen : '${tab}_$screen';
  return [
    GoRoute(
      path: 'thread/:id',
      name: name('thread'),
      builder: (context, state) =>
          ThreadScreen(postId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: 'channel/:id',
      name: name('channel'),
      builder: (context, state) =>
          ChannelScreen(channelId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: 'topics/:key',
      name: name('topic'),
      builder: (context, state) =>
          TopicScreen(topicKey: state.pathParameters['key']!),
    ),
    GoRoute(
      path: 'from/:domain',
      name: name('domain'),
      builder: (context, state) =>
          DomainScreen(domain: state.pathParameters['domain']!),
    ),
    GoRoute(
      path: 'users/:id',
      name: name('user'),
      builder: (context, state) =>
          UserScreen(userId: state.pathParameters['id']!),
      routes: [
        for (final following in [false, true])
          GoRoute(
            path: following ? 'following' : 'followers',
            name: name(following ? 'user_following' : 'user_followers'),
            builder: (context, state) => PeopleListScreen(
              userId: state.pathParameters['id']!,
              following: following,
            ),
          ),
      ],
    ),
    GoRoute(
      path: 'past/:day',
      name: name('past_day'),
      redirect: (context, state) =>
          isDay(state.pathParameters['day']!) ? null : '/',
      builder: (context, state) =>
          PastDayScreen(day: state.pathParameters['day']!),
    ),
  ];
}
