import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/action_sheet.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/mutes_repository.dart';
import '../domain/mute.dart';

/// Mute or Unmute an author, on this device; works signed out.
SheetAction muteAuthorAction(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  required String name,
}) {
  final muted = ref.read(mutesProvider).value?.hidesAuthor(userId) ?? false;
  return SheetAction(
    label: '${muted ? 'Unmute' : 'Mute'} $name',
    icon: muted ? AppIcons.of(context).unmute : AppIcons.of(context).mute,
    onPressed: () => setAuthorMuted(context, ref, userId, name, !muted),
  );
}

Future<void> setAuthorMuted(
  BuildContext context,
  WidgetRef ref,
  String userId,
  String name,
  bool muted,
) async {
  HapticFeedback.selectionClick();
  final messenger = ScaffoldMessenger.of(context);
  await ref
      .read(mutesProvider.notifier)
      .setAuthorMuted(MutedAuthor(id: userId, name: name), muted);
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        muted
            ? 'Muted $name. Their stories and comments are hidden.'
            : 'Unmuted $name',
      ),
    ),
  );
}

/// Mute or Unmute a site, channel or topic on refetch.io.
SheetAction muteAction(
  BuildContext context,
  WidgetRef ref, {
  required String kind,
  required String value,
  required String label,
}) {
  final muted = ref.read(mutesProvider).value?.isMuted(kind, value) ?? false;
  return SheetAction(
    label: '${muted ? 'Unmute' : 'Mute'} $label',
    icon: muted ? AppIcons.of(context).unmute : AppIcons.of(context).mute,
    onPressed: () => setMuted(context, ref, kind, value, label, !muted),
  );
}

/// Signed-out people go to sign in, as voting does.
Future<void> setMuted(
  BuildContext context,
  WidgetRef ref,
  String kind,
  String value,
  String label,
  bool muted,
) async {
  if (ref.read(currentUserProvider) == null) {
    context.push('/signin');
    return;
  }
  HapticFeedback.selectionClick();
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(mutesProvider.notifier).setMuted(kind, value, muted);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          muted
              ? 'Muted $label. Its stories are hidden from your feeds and '
                    'digests.'
              : 'Unmuted $label',
        ),
      ),
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          messageForError(error, fallback: 'Couldn’t save that. Try again.'),
        ),
      ),
    );
  }
}

SheetAction reportAction(
  BuildContext context,
  WidgetRef ref, {
  required String resourceType,
  required String resourceId,
}) {
  return SheetAction(
    label: 'Report ${resourceType == 'post' ? 'story' : 'comment'}',
    icon: AppIcons.of(context).flag,
    destructive: true,
    onPressed: () => report(context, ref, resourceType, resourceId),
  );
}

/// Picks a reason, confirms, then sends the report. Signed-out people go to
/// sign in.
Future<void> report(
  BuildContext context,
  WidgetRef ref,
  String resourceType,
  String resourceId,
) async {
  if (ref.read(currentUserProvider) == null) {
    context.push('/signin');
    return;
  }
  final noun = resourceType == 'post' ? 'story' : 'comment';
  String? reason;
  await showActionSheet(
    context,
    title: 'Report this $noun',
    actions: [
      for (final option in reportReasons)
        SheetAction(
          label: option.label,
          icon: AppIcons.of(context).flag,
          onPressed: () => reason = option.value,
        ),
    ],
  );
  if (reason == null || !context.mounted) return;
  final confirmed = await confirmAction(
    context,
    title: 'Report this $noun?',
    message:
        'Reports are private. Moderators review them and remove what breaks '
        'the rules.',
    confirmLabel: 'Send report',
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(moderationRepositoryProvider)
        .report(
          resourceType: resourceType,
          resourceId: resourceId,
          reason: reason!,
        );
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Thanks for reporting. A moderator will take a look.'),
      ),
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          messageForError(error, fallback: 'Couldn’t send your report.'),
        ),
      ),
    );
  }
}
