import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/platform.dart';
import '../theme/app_theme.dart';

/// Insets that keep content clear of the notch and home indicator, and hold
/// it to a reading column on wide screens.
EdgeInsets readingPadding(
  BuildContext context, {
  double top = AppSpace.s,
  double bottom = AppSpace.xxl,
  double gutter = AppSpace.m,
}) {
  final width = MediaQuery.sizeOf(context).width;
  final safe = MediaQuery.paddingOf(context);
  final side = math.max(gutter, (width - AppTheme.readingWidth) / 2);
  return EdgeInsets.fromLTRB(
    side + safe.left,
    top,
    side + safe.right,
    bottom + safe.bottom,
  );
}

/// A scroll view with each platform's pull-to-refresh: the bouncing
/// spinner above the content on Apple platforms, the Material indicator
/// elsewhere.
class RefreshableScrollView extends StatelessWidget {
  const RefreshableScrollView({
    super.key,
    required this.onRefresh,
    required this.slivers,
    this.controller,
    this.leading = const [],
  });

  final Future<void> Function() onRefresh;
  final List<Widget> slivers;
  final ScrollController? controller;

  /// Slivers above the refresh control, such as a large-title bar.
  final List<Widget> leading;

  Future<void> _refresh() {
    HapticFeedback.mediumImpact();
    return onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    if (isApple(context)) {
      return CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          ...leading,
          CupertinoSliverRefreshControl(onRefresh: _refresh),
          ...slivers,
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [...leading, ...slivers],
      ),
    );
  }
}

/// A screen with a title: a collapsing large title on Apple platforms, a
/// Material top app bar elsewhere.
class AdaptivePage extends StatelessWidget {
  const AdaptivePage({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.onRefresh,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;

  /// Adds each platform's pull to refresh.
  final Future<void> Function()? onRefresh;

  Future<void> _refresh() {
    HapticFeedback.mediumImpact();
    return onRefresh!();
  }

  @override
  Widget build(BuildContext context) {
    if (isApple(context)) {
      final c = context.colors;
      // The Cupertino scaffold lets the bar stay clear until content
      // scrolls under it; the Material one hosts snackbars.
      return Scaffold(
        body: CupertinoPageScaffold(
          backgroundColor: c.bg,
          child: CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(title),
                backgroundColor: c.glass,
                border: null,
                trailing: actions.isEmpty
                    ? null
                    : Row(mainAxisSize: MainAxisSize.min, children: actions),
              ),
              if (onRefresh != null)
                CupertinoSliverRefreshControl(onRefresh: _refresh),
              ...slivers,
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: onRefresh == null
          ? CustomScrollView(slivers: slivers)
          : RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: slivers,
              ),
            ),
    );
  }
}

/// A switch in the Refetch `up` green: the native switch on Apple platforms,
/// the Material 3 one elsewhere. Ticks on change.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Switch.adaptive(
      value: value,
      activeTrackColor: context.colors.up,
      onChanged: onChanged == null
          ? null
          : (value) {
              HapticFeedback.selectionClick();
              onChanged(value);
            },
    );
  }
}

/// Asks before an action that can't be taken back: an alert on Apple
/// platforms, a Material dialog elsewhere. Resolves to whether it was
/// confirmed.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final apple = isApple(context);
  final c = context.colors;
  Widget action(String label, bool result, {bool primary = false}) {
    if (apple) {
      return CupertinoDialogAction(
        isDefaultAction: primary && !destructive,
        isDestructiveAction: primary && destructive,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(result),
        child: Text(label),
      );
    }
    return TextButton(
      style: primary && destructive
          ? TextButton.styleFrom(foregroundColor: c.down)
          : null,
      onPressed: () => Navigator.of(context, rootNavigator: true).pop(result),
      child: Text(label),
    );
  }

  final confirmed = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) => AlertDialog.adaptive(
      title: Text(title),
      content: Text(message),
      actions: [
        action('Cancel', false),
        action(confirmLabel, true, primary: true),
      ],
    ),
  );
  return confirmed ?? false;
}
