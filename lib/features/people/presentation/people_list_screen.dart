import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inset_section.dart';
import '../../../core/widgets/skeleton.dart';
import '../data/people_repository.dart';
import '../domain/person.dart';
import 'person_parts.dart';

/// Someone's followers, or the people they follow.
class PeopleListScreen extends ConsumerStatefulWidget {
  const PeopleListScreen({
    super.key,
    required this.userId,
    required this.following,
  });

  final String userId;

  /// The people they follow, rather than their followers.
  final bool following;

  @override
  ConsumerState<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends ConsumerState<PeopleListScreen> {
  final List<PersonCard> _people = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(peopleRepositoryProvider);
      final page = refresh ? 1 : _page + 1;
      final result = widget.following
          ? await repo.following(widget.userId, page)
          : await repo.followers(widget.userId, page);
      if (!mounted) return;
      setState(() {
        if (refresh) _people.clear();
        _people.addAll(result.people);
        _page = page;
        _hasMore = result.hasMore;
        _loading = false;
      });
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
    final name = ref.watch(profileProvider(widget.userId)).value?.name;
    final title = widget.following ? 'Following' : 'Followers';
    final icons = AppIcons.of(context);

    final Widget body;
    if (_people.isEmpty && _loading) {
      body = SliverPadding(
        padding: readingPadding(context),
        sliver: SliverToBoxAdapter(
          child: SkeletonCard(
            count: 6,
            indent: AppSpace.l + 32 + AppSpace.m,
            row: (i) => RowSkeleton(icon: 32, seed: i),
          ),
        ),
      );
    } else if (_people.isEmpty && _error != null) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: errorKind(_error) == 'network' ? icons.offline : icons.error,
          title: "Couldn't load these people",
          message: messageForError(_error),
          detail: kDebugMode ? detailForError(_error) : null,
          action: OutlinedButton(
            onPressed: () => _load(refresh: true),
            child: const Text('Try again'),
          ),
        ),
      );
    } else if (_people.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: icons.person,
          title: widget.following
              ? 'Not following anyone yet'
              : 'No followers yet',
          message: widget.following
              ? '${name ?? 'They'} isn’t following anyone yet.'
              : 'Nobody follows ${name ?? 'them'} yet.',
        ),
      );
    } else {
      body = SliverPadding(
        padding: readingPadding(context),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InsetSection(
                children: [
                  for (final person in _people) PersonRow(person: person),
                ],
              ),
              if (_hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.l),
                  child: Center(
                    child: _loading
                        ? const CircularProgressIndicator.adaptive()
                        : TextButton(
                            onPressed: _load,
                            child: const Text('Show more'),
                          ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: RefreshableScrollView(
        onRefresh: () => _load(refresh: true),
        slivers: [body],
      ),
    );
  }
}
