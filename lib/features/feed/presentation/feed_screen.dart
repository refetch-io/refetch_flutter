import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/platform.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/refetch_logo.dart';
import '../data/feed_repository.dart';
import 'feed_list.dart';

/// Home screen: the Refetch wordmark, the four feed tabs (Top / New / Show /
/// Mines), and actions for submitting and the account. The tabs are a
/// segmented control on Apple platforms and Material tabs elsewhere.
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final apple = isApple(context);
    return DefaultTabController(
      length: FeedTab.values.length,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: AppSpace.l,
          title: const RefetchLogo(height: 24),
          actions: [
            IconButton(
              tooltip: 'Submit a story',
              icon: Icon(LucideIcons.squarePen, size: apple ? 24 : 22),
              onPressed: () => context.push('/submit'),
            ),
            // Account works signed out too: it offers sign-in and holds the
            // analytics switch, which signed-out people need as well.
            IconButton(
              tooltip: 'Account',
              icon: Icon(LucideIcons.circleUserRound, size: apple ? 26 : 24),
              onPressed: () => context.push('/profile'),
            ),
            const SizedBox(width: AppSpace.xxs),
          ],
          bottom: apple ? const _FeedSegments() : const _FeedTabs(),
        ),
        body: TabBarView(
          children: [for (final tab in FeedTab.values) FeedList(tab: tab)],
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
