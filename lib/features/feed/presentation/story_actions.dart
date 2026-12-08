import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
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
      if (post.userId case final userId? when userId.isNotEmpty)
        SheetAction(
          label: 'View ${post.author}’s profile',
          icon: icons.person,
          onPressed: () => pushDetail(context, '/users/$userId'),
        ),
      SheetAction(
        label: 'Share',
        icon: icons.share,
        onPressed: () => shareStory(context, ref, post, source: source),
      ),
    ],
  );
}
