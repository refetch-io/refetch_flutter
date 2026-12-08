import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/platform.dart';

/// One choice in [showActionSheet].
class SheetAction {
  const SheetAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool destructive;
}

/// A list of actions: an action sheet on Apple platforms, a bottom sheet
/// elsewhere. The sheet closes before the chosen action runs.
Future<void> showActionSheet(
  BuildContext context, {
  String? title,
  required List<SheetAction> actions,
}) async {
  final c = context.colors;
  final chosen = isApple(context)
      ? await showCupertinoModalPopup<SheetAction>(
          context: context,
          builder: (sheet) => CupertinoActionSheet(
            title: title == null
                ? null
                : Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
            actions: [
              for (final action in actions)
                CupertinoActionSheetAction(
                  isDestructiveAction: action.destructive,
                  onPressed: () => Navigator.pop(sheet, action),
                  child: Text(action.label),
                ),
            ],
            cancelButton: CupertinoActionSheetAction(
              isDefaultAction: true,
              onPressed: () => Navigator.pop(sheet),
              child: const Text('Cancel'),
            ),
          ),
        )
      : await showModalBottomSheet<SheetAction>(
          context: context,
          showDragHandle: true,
          useSafeArea: true,
          builder: (sheet) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.xl,
                      0,
                      AppSpace.xl,
                      AppSpace.s,
                    ),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        sheet,
                      ).textTheme.bodyMedium?.copyWith(color: c.labelSecondary),
                    ),
                  ),
                for (final action in actions)
                  ListTile(
                    leading: Icon(
                      action.icon,
                      color: action.destructive ? c.down : c.labelSecondary,
                    ),
                    title: Text(
                      action.label,
                      style: action.destructive
                          ? TextStyle(color: c.down)
                          : null,
                    ),
                    onTap: () => Navigator.pop(sheet, action),
                  ),
                const SizedBox(height: AppSpace.s),
              ],
            ),
          ),
        );
  chosen?.onPressed();
}
