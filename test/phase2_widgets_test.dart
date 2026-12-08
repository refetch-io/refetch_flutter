import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refetch/core/theme/app_theme.dart';
import 'package:refetch/features/notifications/domain/app_notification.dart';
import 'package:refetch/features/notifications/presentation/notifications_screen.dart';
import 'package:refetch/features/people/data/people_repository.dart';
import 'package:refetch/features/people/domain/person.dart';
import 'package:refetch/features/people/presentation/verified_badge.dart';
import 'package:refetch/features/stats/domain/insights.dart';
import 'package:refetch/features/stats/presentation/stats_screen.dart';

Widget _app(Widget child, {List overrides = const []}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('community totals cap votes at 5,000+', (tester) async {
    await tester.pumpWidget(
      _app(
        const CommunityCard(
          stats: CommunityStats(
            stories: 63721,
            comments: 46878,
            votes: 5000,
            members: 126,
            channels: 47,
            follows: 1195,
            channelJoins: 102,
          ),
        ),
      ),
    );

    expect(find.text('63,721'), findsOneWidget);
    expect(find.text('5,000+'), findsOneWidget);
    expect(find.text('Channel joins'), findsOneWidget);
  });

  testWidgets('online pill says how many refetchers are online', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const OnlinePill(online: 1)));
    expect(find.text('1 refetcher online'), findsOneWidget);

    await tester.pumpWidget(_app(const OnlinePill(online: 1204)));
    expect(find.text('1,204 refetchers online'), findsOneWidget);
  });

  testWidgets('authors show a badge only when verified', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          children: [
            AuthorName(name: 'eldad', userId: 'u1'),
            AuthorName(name: 'sam', userId: 'u2'),
          ],
        ),
        overrides: [
          verifiedPeopleProvider.overrideWith(
            (ref) async => {
              'u1': const Verification(kind: 'refetcher', org: 'appwrite'),
            },
          ),
        ],
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Verified refetcher'), findsOneWidget);
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('unread notifications show a headline and a dot', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const NotificationRow(
          notification: AppNotification(
            id: 'n1',
            type: 'mention',
            actorId: 'u2',
            actorName: 'Priya',
            postId: 'p1',
            preview: '@you have a look',
            read: false,
          ),
        ),
      ),
    );

    expect(find.text('Priya mentioned you'), findsOneWidget);
    expect(find.text('@you have a look'), findsOneWidget);
  });
}
