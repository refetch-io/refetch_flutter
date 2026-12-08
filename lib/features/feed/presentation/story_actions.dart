import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/share/share_story.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/action_sheet.dart';
import '../../saves/data/saves_repository.dart';
import '../../saves/presentation/save_actions.dart';
import '../domain/post.dart';

/// What a long press on a story row offers.
Future<void> showStoryActions(
  BuildContext context,
  WidgetRef ref,
  Post post, {
  required String source,
}) {
  final icons = AppIcons.of(context);
  final saved = ref.read(savesProvider.notifier).isSaved(post.id);
  return showActionSheet(
    context,
    title: post.title,
    actions: [
      SheetAction(
        label: saved ? 'Remove from saved' : 'Save for later',
        icon: saved ? icons.bookmarkSelected : icons.bookmark,
        onPressed: () => toggleSave(context, ref, post.id),
      ),
      SheetAction(
        label: 'Share',
        icon: icons.share,
        onPressed: () => shareStory(context, ref, post, source: source),
      ),
    ],
  );
}
