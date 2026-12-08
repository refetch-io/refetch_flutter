import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../moderation/data/mutes_repository.dart';
import '../../vote/data/vote_repository.dart';
import '../../vote/domain/vote_state.dart';
import '../../vote/presentation/vote_controller.dart';
import '../data/feed_repository.dart';
import '../domain/post.dart';
import 'post_card.dart';
import '../../../core/theme/app_icons.dart';

/// Which mutes a list applies: the Home feeds hide muted sites, channels,
/// topics and words too; pages opened on purpose (a channel, a site, someone's
/// profile) show everything, as on the web.
enum MuteScope { none, authors, all }

/// Stories the app API pages for the signed-in person, such as Saved.
class ApiFeed {
  const ApiFeed({required this.name, required this.load});

  /// For analytics, as [PostFeed.name].
  final String name;

  /// [page] counts from 1.
  final Future<PostPage> Function(int page) load;
}

/// A paginated, pull-to-refresh list of stories.
///
/// Pagination state lives in this widget (rather than a Riverpod family) so each
/// tab keeps its own scroll position and page cursor while staying alive across
/// tab switches.
class FeedList extends ConsumerStatefulWidget {
  const FeedList({
    super.key,
    this.feed,
    this.api,
    this.header = const [],
    this.requiresAuth = false,
    this.signedOut,
    this.empty,
    this.mutes = MuteScope.authors,
  }) : assert((feed == null) != (api == null), 'Give a feed or an api');

  /// Called for every page, so time windows stay current.
  final PostFeed Function()? feed;
  final ApiFeed? api;

  /// Slivers above the stories, such as a channel's header.
  final List<Widget> header;
  final bool requiresAuth;

  /// Shown signed out when [requiresAuth], in place of the Mines prompt.
  final Widget? signedOut;
  final Widget? empty;
  final MuteScope mutes;

  @override
  ConsumerState<FeedList> createState() => _FeedListState();
}

class _FeedListState extends ConsumerState<FeedList>
    with AutomaticKeepAliveClientMixin {
  final List<Post> _posts = [];
  final ScrollController _scrollController = ScrollController();

  int _offset = 0;
  int _page = 0;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  bool _initialLoadDone = false;

  /// Set by a pull to refresh: the next page replaces the list instead of
  /// extending it, so the current stories stay up while it loads.
  bool _replace = false;

  bool _ranked = false;
  String _name = '';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    if (widget.requiresAuth && ref.read(currentUserProvider) == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final List<Post> page;
      final bool more;
      if (widget.api case final api?) {
        _name = api.name;
        final result = await api.load(_page + 1);
        page = result.posts;
        more = result.hasMore;
      } else {
        final feed = widget.feed!();
        _ranked = feed.ranked;
        _name = feed.name;
        page = await ref
            .read(feedRepositoryProvider)
            .list(feed, limit: AppConfig.feedPageSize, offset: _offset);
        more = page.length == AppConfig.feedPageSize;
      }
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvents.feedLoaded,
            props: {'tab': _name, 'page': _page + 1, 'count': page.length},
          );
      if (!mounted) return;
      setState(() {
        if (_replace) _posts.clear();
        _replace = false;
        _posts.addAll(page);
        _offset += page.length;
        _page++;
        _hasMore = more;
        _loading = false;
        _initialLoadDone = true;
      });
      _primeVotes(page);
    } catch (error) {
      // Also logged so a failure is recoverable from device logs when someone
      // reports it, not only from what happens to be on screen.
      debugPrint('Feed load failed ($_name): $error');
      ref
          .read(analyticsProvider)
          .track(
            AnalyticsEvents.feedLoadFailed,
            props: {
              'tab': _name,
              'page': _page + 1,
              'reason': errorKind(error),
            },
          );
      if (!mounted) return;
      setState(() {
        _replace = false;
        _error = error;
        _loading = false;
        _initialLoadDone = true;
      });
    }
  }

  /// Loads the signed-in user's vote state for the freshly loaded page so the
  /// arrows render in the correct (already-voted) state.
  Future<void> _primeVotes(List<Post> page) async {
    if (page.isEmpty || ref.read(currentUserProvider) == null) return;
    try {
      final resources = <VoteResource>[
        for (final p in page) (id: p.id, type: 'post'),
      ];
      final votes = await ref.read(voteRepositoryProvider).batch(resources);
      if (!mounted) return;
      ref.read(voteControllerProvider.notifier).prime({
        for (final p in page)
          if (votes[p.id] != null)
            p.id: VoteState(count: p.count, currentVote: votes[p.id]),
      });
    } catch (_) {
      // Vote priming is best-effort; arrows fall back to default state.
    }
  }

  Future<void> _refresh() async {
    if (_loading) return;
    _offset = 0;
    _page = 0;
    _hasMore = true;
    _replace = true;
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Signing in or out swaps whose stories these are.
    ref.listen(currentUserProvider.select((user) => user?.id), (_, id) {
      if (widget.requiresAuth && id != null) _refresh();
    });

    if (widget.requiresAuth && ref.watch(currentUserProvider) == null) {
      if (widget.signedOut case final signedOut?) return signedOut;
      return EmptyState(
        icon: AppIcons.of(context).lock,
        title: 'Your stories live here',
        message: 'Sign in to see the stories you have shared.',
        action: FilledButton(
          onPressed: () => context.push('/signin'),
          child: const Text('Sign in'),
        ),
      );
    }

    if (!_initialLoadDone && _loading) {
      return CustomScrollView(
        slivers: [
          ...widget.header,
          SliverPadding(
            padding: readingPadding(context),
            sliver: SliverToBoxAdapter(
              child: SkeletonCard(
                count: 8,
                indent: PostCard.contentInset(ranked: _ranked),
                row: (i) => PostRowSkeleton(ranked: _ranked, seed: i),
              ),
            ),
          ),
        ],
      );
    }

    final muted = widget.mutes == MuteScope.none
        ? null
        : ref.watch(mutesProvider).value;
    final posts = muted == null || muted.isEmpty
        ? _posts
        : [
            for (final post in _posts)
              if (!muted.hides(post, stories: widget.mutes == MuteScope.all))
                post,
          ];

    // Mutes hid the whole page: fetch on rather than show "No stories".
    if (posts.isEmpty && _posts.isNotEmpty && _hasMore && !_loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadMore();
      });
    }

    if (posts.isEmpty) {
      return RefreshableScrollView(
        onRefresh: _refresh,
        slivers: [
          ...widget.header,
          SliverFillRemaining(
            hasScrollBody: false,
            child: _error != null
                ? _ErrorState(error: _error, onRetry: _refresh)
                : widget.empty ??
                      EmptyState(
                        icon: AppIcons.of(context).news,
                        title: 'No stories right now',
                        message: 'Pull down to check again in a bit.',
                      ),
          ),
        ],
      );
    }

    final ranked = _ranked;
    final c = context.colors;
    return RefreshableScrollView(
      controller: _scrollController,
      onRefresh: _refresh,
      slivers: [
        ...widget.header,
        SliverPadding(
          padding: readingPadding(context, bottom: 0),
          sliver: SliverList.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              // One rounded card for the whole list, with hairlines between
              // rows (an inset grouped list).
              final first = index == 0;
              final last = index == posts.length - 1;
              const r = Radius.circular(AppTheme.cardRadius);
              return Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.vertical(
                    top: first ? r : Radius.zero,
                    bottom: last ? r : Radius.zero,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    PostCard(
                      post: posts[index],
                      rank: ranked ? index + 1 : null,
                      source: 'feed_$_name',
                    ),
                    if (!last)
                      Padding(
                        padding: EdgeInsets.only(
                          left: PostCard.contentInset(ranked: ranked),
                        ),
                        child: const Divider(height: 0.5),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(
            child: _FooterLoader(loading: _loading, hasMore: _hasMore),
          ),
        ),
      ],
    );
  }
}

class _FooterLoader extends StatelessWidget {
  const _FooterLoader({required this.loading, required this.hasMore});

  final bool loading;
  final bool hasMore;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpace.l),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Center(
          child: Text(
            "You're all caught up.",
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      );
    }
    return const SizedBox(height: 48);
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final kind = errorKind(error);
    return EmptyState(
      icon: kind == 'network'
          ? AppIcons.of(context).offline
          : AppIcons.of(context).error,
      title: kind == 'network' ? "You're offline" : "Couldn't load stories",
      message: messageForError(
        error,
        fallback: 'Something went wrong. Please try again.',
      ),
      // Debug builds only: the friendly message already separates "offline"
      // from "server broke"; users gain nothing from an exception name.
      detail: kDebugMode ? detailForError(error) : null,
      action: OutlinedButton(
        onPressed: onRetry,
        child: const Text('Try again'),
      ),
    );
  }
}
