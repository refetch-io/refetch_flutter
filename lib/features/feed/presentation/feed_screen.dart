import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/platform.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/glass.dart';
import '../../../core/widgets/refetch_logo.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../past/presentation/past_days.dart';
import '../../people/data/people_repository.dart';
import '../data/feed_repository.dart';
import 'feed_list.dart';

/// Home screen: the Refetch wordmark, search and compose, and the feed tabs
/// (Top / New / Show / Past / Following / Mines), a segmented control on Apple platforms
/// and Material tabs elsewhere.
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final apple = isApple(context);
    final icons = AppIcons.of(context);
    return DefaultTabController(
      length: FeedTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: AppSpace.l,
          title: const RefetchLogo(height: 24),
          actions: [
            // The native tab bar carries Search as its own tab.
            if (!hasNativeTabBar)
              HeaderButton(
                tooltip: 'Search',
                icon: icons.search,
                onPressed: () => context.push('/search'),
              ),
            HeaderButton(
              tooltip: 'Submit a story',
              icon: icons.compose,
              onPressed: () => context.push('/submit'),
            ),
            const SizedBox(width: AppSpace.s),
          ],
          bottom: apple ? const _FeedSegments() : const _FeedTabs(),
        ),
        body: TabBarView(
          children: [
            for (final tab in FeedTab.values)
              switch (tab) {
                FeedTab.past => const PastDays(),
                FeedTab.following => const _FollowingFeed(),
                FeedTab.mines => const _MinesFeed(),
                _ => FeedList(
                  feed: () => PostFeed.home(tab),
                  mutes: MuteScope.all,
                ),
              },
          ],
        ),
      ),
    );
  }
}

class _FollowingFeed extends ConsumerWidget {
  const _FollowingFeed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = AppIcons.of(context);
    return FeedList(
      requiresAuth: true,
      api: ApiFeed(
        name: 'following',
        load: (page) => ref.read(peopleRepositoryProvider).followingFeed(page),
      ),
      signedOut: EmptyState(
        icon: icons.lock,
        title: 'Your channels and people',
        message:
            'Sign in to see stories from the channels you join and the '
            'people you follow.',
        action: FilledButton(
          onPressed: () => context.push('/signin'),
          child: const Text('Sign in'),
        ),
      ),
      empty: EmptyState(
        icon: icons.channels,
        title: 'Pick a few channels',
        message:
            'Join the languages and topics you care about, and their best '
            'stories will gather here.',
        action: FilledButton(
          onPressed: () => context.go('/channels'),
          child: const Text('Browse channels'),
        ),
      ),
    );
  }
}

class _MinesFeed extends ConsumerWidget {
  const _MinesFeed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FeedList(
      requiresAuth: true,
      feed: () => PostFeed.home(
        FeedTab.mines,
        userId: ref.read(currentUserProvider)?.id,
      ),
      empty: EmptyState(
        icon: AppIcons.of(context).compose,
        title: 'Nothing shared yet',
        message: 'Stories you submit will show up here.',
        action: FilledButton(
          onPressed: () => context.push('/submit'),
          child: const Text('Submit a story'),
        ),
      ),
    );
  }
}

class _FeedTabs extends StatelessWidget implements PreferredSizeWidget {
  const _FeedTabs();

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
      onTap: (_) => HapticFeedback.selectionClick(),
      tabs: [for (final tab in FeedTab.values) Tab(text: tab.label)],
    );
  }
}

class _FeedSegments extends StatelessWidget implements PreferredSizeWidget {
  const _FeedSegments();

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    final controller = DefaultTabController.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.xxs,
        AppSpace.l,
        AppSpace.s,
      ),
      child: ListenableBuilder(
        // Follows swipes between pages as well as taps on the control.
        listenable: controller.animation!,
        builder: (context, _) {
          final selected =
              FeedTab.values[controller.animation!.value.round().clamp(
                0,
                FeedTab.values.length - 1,
              )];
          return SizedBox(
            width: double.infinity,
            child: CupertinoSlidingSegmentedControl<FeedTab>(
              groupValue: selected,
              thumbColor: c.thumb,
              backgroundColor: c.fill,
              onValueChanged: (tab) {
                if (tab == null) return;
                HapticFeedback.selectionClick();
                controller.animateTo(tab.index);
              },
              children: {
                for (final tab in FeedTab.values)
                  tab: Text(
                    tab.label,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
              },
            ),
          );
        },
      ),
    );
  }
}
