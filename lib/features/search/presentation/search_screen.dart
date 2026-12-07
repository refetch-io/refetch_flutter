import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/error_message.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/platform.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inset_section.dart';
import '../../channels/data/channel_repository.dart';
import '../../channels/domain/channel.dart';
import '../../channels/presentation/channels_screen.dart';
import '../../feed/data/feed_repository.dart';
import '../../feed/domain/post.dart';
import '../../feed/presentation/post_card.dart';

/// Finds stories by title and channels by name, as the web's command center.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _term = '';
  List<Post> _stories = const [];
  bool _searching = false;
  Object? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
  }

  Future<void> _search(String value) async {
    final term = value.trim();
    setState(() {
      _term = term;
      _error = null;
      _searching = term.isNotEmpty;
      if (term.isEmpty) _stories = const [];
    });
    if (term.isEmpty) return;
    try {
      final stories = await ref.read(feedRepositoryProvider).search(term);
      if (!mounted || term != _term) return;
      setState(() {
        _stories = stories;
        _searching = false;
      });
    } catch (error) {
      if (!mounted || term != _term) return;
      setState(() {
        _error = error;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final channels = _term.isEmpty
        ? const <Channel>[]
        : (ref.watch(channelCatalogProvider).value?.channels ?? const [])
              .where((channel) => channelMatches(channel, _term))
              .take(5)
              .toList();

    final field = isApple(context)
        ? CupertinoSearchTextField(
            controller: _controller,
            autofocus: true,
            placeholder: 'Search Refetch',
            onChanged: _onChanged,
            onSubmitted: _search,
          )
        : TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search Refetch',
              prefixIcon: Icon(AppIcons.of(context).search),
              isDense: true,
            ),
          );

    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: field),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (_term.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: AppIcons.of(context).search,
                title: 'Search Refetch',
                message: 'Find stories by title, and channels by name.',
              ),
            )
          else ...[
            if (channels.isNotEmpty)
              SliverPadding(
                padding: readingPadding(context, bottom: AppSpace.xl),
                sliver: SliverToBoxAdapter(
                  child: InsetSection(
                    title: 'Channels',
                    children: [
                      for (final channel in channels)
                        ChannelRow(channel: channel),
                    ],
                  ),
                ),
              ),
            if (_searching)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppSpace.xl),
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
              )
            else if (_error != null)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: AppIcons.of(context).error,
                  title: "Couldn't search",
                  message: messageForError(
                    _error,
                    fallback: 'Something went wrong. Please try again.',
                  ),
                ),
              )
            else if (_stories.isEmpty && channels.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: AppIcons.of(context).search,
                  title: 'No results',
                  message: 'Nothing matches “$_term”.',
                ),
              )
            else if (_stories.isNotEmpty)
              SliverPadding(
                padding: readingPadding(context),
                sliver: SliverToBoxAdapter(
                  child: InsetSection(
                    title: 'Stories',
                    children: [
                      for (final post in _stories)
                        ColoredBox(
                          color: c.surface,
                          child: PostCard(post: post, source: 'search'),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
