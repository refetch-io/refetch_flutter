import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show IOS26NativeTabBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:refetch/app.dart';
import 'package:refetch/core/analytics/analytics_providers.dart';
import 'package:refetch/core/analytics/analytics_service.dart';
import 'package:refetch/core/widgets/inset_section.dart';
import 'package:refetch/features/channels/presentation/channels_screen.dart';
import 'package:refetch/features/feed/presentation/post_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screenshot_helper.dart';

/// Captures the store screenshots from the live feed.
///
/// ```sh
/// flutter drive \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/screenshot_test.dart \
///   -d <device>
/// ```
///
/// Files land in `build/screenshots/`; `tool/screenshot_job.dart` and moksha
/// turn them into store images (see screenshots/README.md). Scene names must
/// match the ids in `screenshots/headlines.json`.
///
/// Do not wrap steps in try/catch; see the note on [ScreenshotHelper].
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final screenshots = ScreenshotHelper(binding);

  testWidgets('store screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Screenshot runs must not show up in the app's analytics.
          analyticsBackendProvider.overrideWithValue(const NoopAnalytics()),
        ],
        child: const RefetchApp(),
      ),
    );

    // Top: the front page, ranked.
    await waitFor(tester, find.byType(PostCard));
    await screenshots.prepare(tester);
    await screenshots.take(tester, 'top');

    // A thread: the story, its AI summary and the discussion.
    await tester.tap(find.byType(PostCard).at(1));
    await waitFor(tester, find.text('Read article'));
    await screenshots.take(tester, 'thread');
    await tester.pageBack();
    await settle(tester, const Duration(seconds: 1));

    // New: the latest stories.
    await tester.tap(find.text('New'));
    await waitFor(tester, find.byType(PostCard));
    await screenshots.take(tester, 'new');

    // Past: the front pages of earlier days.
    await tester.tap(find.text('Past'));
    await waitFor(tester, find.byType(SectionRow));
    await screenshots.take(tester, 'past');

    // Channels, then one channel with its sources and feed.
    await openTab(tester, 1, 'Channels');
    await waitFor(tester, find.byType(ChannelRow));
    await screenshots.take(tester, 'channels');
    await tester.tap(find.byType(ChannelRow).first);
    await waitFor(tester, find.byType(PostCard));
    await screenshots.take(tester, 'channel');
    await tester.pageBack();
    await settle(tester, const Duration(seconds: 1));

    // Stats: today's stories by hour, trending topics, popular channels.
    await openTab(tester, 2, 'Stats');
    await waitFor(tester, find.textContaining('shared'));
    await screenshots.take(tester, 'stats');

    // Account: the privacy switch, reachable without signing in.
    await openTab(tester, 3, 'Account');
    await waitFor(tester, find.text('Share anonymous usage data'));
    await screenshots.take(tester, 'account');

    screenshots.assertCaptured(minimum: 8);
  });
}

/// Selects a tab. The iOS 26 tab bar is a native view the test can't tap, so
/// this calls its handler, as a tap on it would.
Future<void> openTab(WidgetTester tester, int index, String label) async {
  final native = find.byType(IOS26NativeTabBar);
  if (native.evaluate().isEmpty) return tester.tap(find.text(label));
  tester.widget<IOS26NativeTabBar>(native).onTap(index);
}
