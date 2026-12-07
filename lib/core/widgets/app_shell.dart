import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../analytics/analytics_providers.dart';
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

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final c = context.colors;
    final icons = AppIcons.of(context);
    final tabs = [
      ('Home', icons.home, icons.homeSelected),
      ('Channels', icons.channels, icons.channelsSelected),
      ('Stats', icons.stats, icons.statsSelected),
      ('Account', icons.account, icons.accountSelected),
    ];

    return Scaffold(
      body: shell,
      bottomNavigationBar: isApple(context)
          ? CupertinoTabBar(
              currentIndex: shell.currentIndex,
              onTap: _select,
              backgroundColor: c.bg,
              activeColor: c.brandText,
              inactiveColor: c.labelTertiary,
              border: Border(top: BorderSide(color: c.separator, width: 0)),
              items: [
                for (final (label, icon, selected) in tabs)
                  BottomNavigationBarItem(
                    icon: Icon(icon),
                    activeIcon: Icon(selected),
                    label: label,
                  ),
              ],
            )
          : NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              backgroundColor: c.bg,
              indicatorColor: c.brandTint,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final (label, icon, selected) in tabs)
                  NavigationDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected, color: c.brandText),
                    label: label,
                  ),
              ],
            ),
    );
  }
}
