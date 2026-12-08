import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/saves_repository.dart';

/// Saves or unsaves a story, sending signed-out people to sign in as voting
/// does.
Future<void> toggleSave(
  BuildContext context,
  WidgetRef ref,
  String postId,
) async {
  if (ref.read(currentUserProvider) == null) {
    context.push('/signin');
    return;
  }
  HapticFeedback.selectionClick();
  final messenger = ScaffoldMessenger.of(context);
  try {
    final saved = await ref.read(savesProvider.notifier).toggle(postId);
    messenger.showSnackBar(
      SnackBar(content: Text(saved ? 'Saved for later' : 'Removed from saved')),
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          messageForError(error, fallback: 'Couldn’t save that story.'),
        ),
      ),
    );
  }
}
