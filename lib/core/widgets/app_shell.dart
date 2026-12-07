import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../analytics/analytics_providers.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../theme/platform.dart';
import 'glass.dart';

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

    if (isApple(context)) {
      // Content runs under the floating bar; MediaQuery's bottom padding
      // grows by the bar's height, so lists end clear of it.
      return Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: GlassTabBar(
          currentIndex: shell.currentIndex,
          onTap: _select,
          searchIcon: icons.search,
          onSearch: () => GoRouter.of(context).push('/search'),
          tabs: [
            for (final (label, icon, selected) in tabs)
              (label: label, icon: icon, selectedIcon: selected),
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
