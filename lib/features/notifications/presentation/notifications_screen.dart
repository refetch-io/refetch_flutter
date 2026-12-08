import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/error_message.dart';
import '../../../core/router/navigation.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../people/presentation/person_parts.dart';
import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

/// Replies, mentions, comments on your stories, new followers and
/// milestones. Opening it reads everything, as on the web; rows keep their
/// unread tint until the next visit.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final List<AppNotification> _items = [];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading || ref.read(currentUserProvider) == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(notificationsRepositoryProvider);
    try {
      final page = await repo.list(before: refresh ? null : _cursor);
      if (!mounted) return;
      setState(() {
        if (refresh) _items.clear();
        _items.addAll(page.notifications);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
        _loading = false;
      });
      if (page.notifications.any((n) => !n.read)) {
        await repo.markRead();
        ref.invalidate(unreadCountProvider);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final icons = AppIcons.of(context);
    final signedIn = ref.watch(currentUserProvider) != null;

    final Widget body;
    if (!signedIn) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: icons.bell,
          title: 'Your notifications',
          message: 'Sign in to hear about replies, mentions and new followers.',
          action: FilledButton(
            onPressed: () => context.push('/signin'),
            child: const Text('Sign in'),
          ),
        ),
      );
    } else if (_items.isEmpty && (_loading || (_error == null && _hasMore))) {
      body = SliverPadding(
        padding: readingPadding(context),
        sliver: SliverToBoxAdapter(
          child: SkeletonCard(
            count: 6,
            indent: AppSpace.l + 36 + AppSpace.m,
            row: (i) => RowSkeleton(icon: 36, seed: i),
          ),
        ),
      );
    } else if (_items.isEmpty && _error != null) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: errorKind(_error) == 'network' ? icons.offline : icons.error,
          title: "Couldn't load notifications",
          message: messageForError(_error),
          detail: kDebugMode ? detailForError(_error) : null,
          action: OutlinedButton(
            onPressed: () => _load(refresh: true),
            child: const Text('Try again'),
          ),
        ),
      );
    } else if (_items.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: icons.bell,
          title: 'Nothing yet',
          message:
              'When people reply to you, mention you, comment on your '
              'stories or follow you, you’ll see it here.',
        ),
      );
    } else {
      final c = context.colors;
      body = SliverPadding(
        padding: readingPadding(context),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: AppTheme.cardDecoration(c),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        for (final (i, item) in _items.indexed) ...[
                          if (i > 0)
                            const Divider(
                              indent: AppSpace.l + 36 + AppSpace.m,
                              height: 0.5,
                            ),
                          NotificationRow(notification: item),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (_hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.l),
                  child: Center(
                    child: _loading
                        ? const CircularProgressIndicator.adaptive()
                        : TextButton(
                            onPressed: _load,
                            child: const Text('Show older'),
                          ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshableScrollView(
        onRefresh: () => _load(refresh: true),
        slivers: [body],
      ),
    );
  }
}

/// One notification: who, what, the comment or story, and when.
class NotificationRow extends StatelessWidget {
  const NotificationRow({super.key, required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final n = notification;
    final detail = n.detail;
    final path = n.path;
    return InkWell(
      onTap: path == null ? null : () => pushDetail(context, path),
      child: Container(
        color: n.read ? null : c.brandTint.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.l,
          vertical: AppSpace.m,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.type == 'milestone' || n.actorName == null)
              CircleAvatar(
                radius: 18,
                backgroundColor: c.upTint,
                child: Icon(
                  AppIcons.of(context).trendUp,
                  size: 18,
                  color: c.up,
                ),
              )
            else
              PersonAvatar(name: n.actorName!, size: 36),
            const SizedBox(width: AppSpace.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.headline,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: n.read ? FontWeight.w500 : FontWeight.w600,
                      color: c.label,
                    ),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: c.labelSecondary),
                    ),
                  ],
                  if (n.timeAgo.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      n.timeAgo,
                      style: text.bodySmall?.copyWith(color: c.labelTertiary),
                    ),
                  ],
                ],
              ),
            ),
            if (!n.read)
              Padding(
                padding: const EdgeInsets.only(left: AppSpace.s, top: 6),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: c.brandText,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
