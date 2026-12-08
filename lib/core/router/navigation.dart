import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Tabs whose stacks host detail screens, besides Home at `/`.
const detailTabs = ['/channels', '/stats', '/profile'];

/// The current tab's root, so a detail opens inside the tab it was tapped in.
String tabBase(BuildContext context) {
  final path = GoRouter.of(context).state.uri.path;
  for (final base in detailTabs) {
    if (path == base || path.startsWith('$base/')) return base;
  }
  return '';
}

/// Pushes a detail screen (`/thread/x`, `/channel/x`, …) onto the current
/// tab's stack.
Future<void> pushDetail(BuildContext context, String path) =>
    context.push('${tabBase(context)}$path');
