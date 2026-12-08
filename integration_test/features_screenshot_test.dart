import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:refetch/app.dart';
import 'package:refetch/core/analytics/analytics_providers.dart';
import 'package:refetch/core/analytics/analytics_service.dart';
import 'package:refetch/core/widgets/glass.dart';
import 'package:refetch/features/channels/presentation/channels_screen.dart';
import 'package:refetch/features/feed/presentation/post_card.dart';
import 'package:refetch/features/people/presentation/person_parts.dart';
import 'package:refetch/features/stats/presentation/stats_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screenshot_helper.dart';
import 'screenshot_test.dart' show openTab;

/// Captures the community features against live refetch.io, signed out:
/// stats, row and thread menus, profiles, Following, search and Muted.
/// Nothing is written to refetch.io; the one mute is an author mute, which
/// stays in the test's in-memory preferences.
///
/// ```sh
/// flutter drive \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/features_screenshot_test.dart \
///   -d <device>
/// ```
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final screenshots = ScreenshotHelper(binding);

  /// A verified refetcher, so the profile shows a badge.
  const person = '68963467d3b94892ac83';

  testWidgets('feature screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsBackendProvider.overrideWithValue(const NoopAnalytics()),
        ],
        child: const RefetchApp(),
      ),
    );
    await waitFor(tester, find.byType(PostCard));
    await screenshots.prepare(tester);
    final more = find.byWidgetPredicate(
      (w) => w is HeaderButton && w.tooltip == 'More',
    );
    final router = GoRouter.of(tester.element(find.byType(PostCard).first));

    // A row's long-press menu.
    final story = tester.widget<PostCard>(find.byType(PostCard).first).post;
    await tester.longPress(find.byType(PostCard).first);
    await waitFor(tester, find.text('Save for later'));
    await screenshots.take(tester, 'row_actions');
    // Outside the sheet closes it.
    await tester.tapAt(const Offset(20, 120));
    await settle(tester, const Duration(seconds: 1));

    // A thread with its Save, Share and More buttons, and the More menu.
    await tester.tap(find.byType(PostCard).at(1));
    await waitFor(tester, find.text('Read article'));
    await screenshots.take(tester, 'thread');
    await tester.tap(more);
    await waitFor(tester, find.text('Report story'));
    await screenshots.take(tester, 'thread_actions');

    // Reporting signed out asks to sign in first.
    await tester.tap(find.text('Report story'));
    await waitFor(tester, find.text('Welcome back'));
    await screenshots.take(tester, 'report_signin');
    router.pop();
    await settle(tester, const Duration(seconds: 1));
    router.pop();
    await settle(tester, const Duration(seconds: 1));

    // A profile, and its followers.
    router.push('/users/$person');
    await waitFor(tester, find.byType(FollowButton));
    await waitFor(tester, find.byType(PostCard));
    await screenshots.take(tester, 'profile');
    await tester.tap(find.text('Followers'));
    await waitFor(tester, find.byType(PersonRow));
    await screenshots.take(tester, 'followers');
    router.pop();
    await settle(tester, const Duration(seconds: 1));
    router.pop();
    await settle(tester, const Duration(seconds: 1));

    // Following, signed out.
    await tester.tap(find.text('Following').first);
    await waitFor(tester, find.text('Your channels and people'));
    await screenshots.take(tester, 'following');

    // Search finds people once signed in.
    router.push('/search');
    await waitFor(tester, find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'rust');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester, const Duration(seconds: 3));
    await screenshots.take(tester, 'search');
    router.pop();
    await settle(tester, const Duration(seconds: 1));

    // A channel with its Join button.
    await openTab(tester, 1, 'Channels');
    await waitFor(tester, find.byType(ChannelRow));
    await tester.tap(find.byType(ChannelRow).first);
    await waitFor(tester, find.text('Join'));
    await waitFor(tester, find.byType(PostCard));
    await screenshots.take(tester, 'channel_join');

    // Stats: Today with votes, Visitors, and the community totals.
    await openTab(tester, 2, 'Stats');
    await waitFor(tester, find.textContaining('online'));
    await waitFor(tester, find.textContaining('shared'));
    await screenshots.take(tester, 'stats');
    await tester.scrollUntilVisible(
      find.byType(CommunityCard),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await waitFor(tester, find.text('Votes cast'));
    await screenshots.take(tester, 'stats_community');

    // Mute that story's author from its thread (kept on the device).
    await openTab(tester, 0, 'Home');
    router.push('/thread/${story.id}');
    await waitFor(tester, more);
    await tester.tap(more);
    await waitFor(tester, find.textContaining('Mute '));
    await tester.tap(find.textContaining('Mute ').first);
    await settle(tester, const Duration(seconds: 1));
    router.pop();
    await settle(tester, const Duration(seconds: 1));

    await openTab(tester, 3, 'Account');
    await waitFor(tester, find.text('Muted'));
    await screenshots.take(tester, 'account');
    await tester.tap(find.text('Muted'));
    await waitFor(tester, find.text('Unmute'));
    await screenshots.take(tester, 'muted');

    screenshots.assertCaptured(minimum: 13);
  });
}
