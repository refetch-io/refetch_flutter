import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../feed/presentation/feed_list.dart';
import '../data/saves_repository.dart';

/// Stories the signed-in person saved, most recent first.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = AppIcons.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: FeedList(
        api: ApiFeed(
          name: 'saved',
          load: (page) => ref.read(savesRepositoryProvider).list(page),
        ),
        requiresAuth: true,
        mutes: MuteScope.none,
        signedOut: EmptyState(
          icon: icons.bookmark,
          title: 'Save stories for later',
          message: 'Sign in to keep stories here and read them later.',
          action: FilledButton(
            onPressed: () => context.push('/signin'),
            child: const Text('Sign in'),
          ),
        ),
        empty: EmptyState(
          icon: icons.bookmark,
          title: 'Nothing saved yet',
          message:
              'Tap the bookmark on any story, or press and hold it in a '
              'feed, to keep it here for later.',
          action: FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Browse top stories'),
          ),
        ),
      ),
    );
  }
}
