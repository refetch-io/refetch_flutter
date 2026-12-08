import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show AdaptiveNavigationDestination, IOS26NativeTabBar;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../analytics/analytics_providers.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../theme/platform.dart';

/// The bottom tab bar around the Home, Channels, Stats and Account tabs. Each tab keeps
/// its own stack; tapping the current tab returns it to its first screen.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final Set<int> _visited = {widget.shell.currentIndex};

  void _select(int index) {
    final shell = widget.shell;
    HapticFeedback.selectionClick();
    final revisit = index != shell.currentIndex && !_visited.add(index);
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
    // The tab's navigator only reports its first screen; log returns here.
    if (revisit) {
      final router = GoRouter.of(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final name = router.state.topRoute?.name;
        if (name != null) ref.read(analyticsProvider).screenView(name);
      });
    }
  }

  // SF Symbols for the native tab bar, in the order of the tabs.
  static const _symbols = [
    ('house', 'house.fill'),
    ('number.square', 'number.square.fill'),
    ('chart.bar', 'chart.bar.fill'),
    ('person.crop.circle', 'person.crop.circle.fill'),
  ];

  static const _accountTab = 3;

  /// The unread notification count on the Account tab.
  Widget _badged(int tab, int unread, Widget icon) {
    if (tab != _accountTab || unread == 0) return icon;
    return Badge(label: Text(unread > 99 ? '99+' : '$unread'), child: icon);
  }

  void _search() {
    HapticFeedback.selectionClick();
    GoRouter.of(context).push('/search');
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final c = context.colors;
    final icons = AppIcons.of(context);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final tabs = [
      ('Home', icons.home, icons.homeSelected),
      ('Channels', icons.channels, icons.channelsSelected),
      ('Stats', icons.stats, icons.statsSelected),
      ('Account', icons.account, icons.accountSelected),
    ];

    if (hasNativeTabBar) {
      // The system UITabBar, in Liquid Glass, with Search as its own tab.
      // Content runs under it; MediaQuery's bottom padding grows by its
      // height, so lists end clear of it.
      return Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: IOS26NativeTabBar(
          selectedIndex: shell.currentIndex,
          tint: c.brandText,
          onTap: (index) =>
              index == _symbols.length ? _search() : _select(index),
          destinations: [
            for (final (i, (label, _, _)) in tabs.indexed)
              AdaptiveNavigationDestination(
                label: label,
                icon: _symbols[i].$1,
                selectedIcon: _symbols[i].$2,
                badgeCount: i == _accountTab && unread > 0 ? unread : null,
              ),
            const AdaptiveNavigationDestination(
              label: 'Search',
              icon: 'magnifyingglass',
              isSearch: true,
            ),
          ],
        ),
      );
    }
    if (isApple(context)) {
      // Older iOS and macOS: the classic translucent bar.
      return Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: CupertinoTabBar(
          currentIndex: shell.currentIndex,
          onTap: _select,
          activeColor: c.brandText,
          items: [
            for (final (i, (label, icon, selected)) in tabs.indexed)
              BottomNavigationBarItem(
                icon: _badged(i, unread, Icon(icon)),
                activeIcon: _badged(i, unread, Icon(selected)),
                label: label,
              ),
          ],
        ),
      );
    }
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _select,
        backgroundColor: c.bg,
        indicatorColor: c.brandTint,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final (i, (label, icon, selected)) in tabs.indexed)
            NavigationDestination(
              icon: _badged(i, unread, Icon(icon)),
              selectedIcon: _badged(
                i,
                unread,
                Icon(selected, fill: 1, color: c.brandText),
              ),
              label: label,
            ),
        ],
      ),
    );
  }
}
