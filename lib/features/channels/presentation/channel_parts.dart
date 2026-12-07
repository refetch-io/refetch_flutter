import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/navigation.dart';
import '../../../core/theme/app_theme.dart';
import '../../feed/domain/post.dart';
import '../data/channel_repository.dart';
import '../domain/channel.dart';

/// The channel's icon from the catalog bucket, or its glyph on its colour.
class ChannelIcon extends StatelessWidget {
  const ChannelIcon({super.key, required this.channel, this.size = 32});

  final Channel channel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glyph = Center(
      child: Text(
        channel.glyph,
        style: TextStyle(
          fontFamily: AppTheme.display,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          fontSize: (size * (channel.glyph.length > 2 ? 0.32 : 0.4))
              .roundToDouble(),
          color: inkFor(channel.color),
        ),
      ),
    );
    final url = channel.iconUrl;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Opacity(
      // Saturated brand colours glare on dark surfaces, as on the web.
      opacity: dark ? 0.85 : 1,
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: channel.color,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: url == null
            ? glyph
            : Image.network(
                url,
                fit: BoxFit.cover,
                cacheWidth: (size * dpr).round(),
                errorBuilder: (_, _, _) => glyph,
              ),
      ),
    );
  }
}

/// A quiet pill naming the story's channel; tapping opens it.
class ChannelTag extends ConsumerWidget {
  const ChannelTag({super.key, required this.post, this.padding});

  final Post post;

  /// Space around the tag, only when there is one.
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channel = ref
        .watch(channelCatalogProvider)
        .value
        ?.forPost(channel: post.channel, topics: post.topics);
    if (channel == null) return const SizedBox.shrink();
    final pill = Pill(
      label: channel.name,
      onTap: () => pushDetail(context, '/channel/${channel.id}'),
    );
    return padding == null ? pill : Padding(padding: padding!, child: pill);
  }
}

/// A small rounded label on the `fill` token (the web's tag style).
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.onTap, this.brand = false});

  final String label;
  final VoidCallback? onTap;

  /// Brand tint, for "Show RF".
  final bool brand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: 4),
      decoration: BoxDecoration(
        color: brand ? c.brandTint : c.fill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1,
          color: brand ? c.brandText : c.labelSecondary,
        ),
      ),
    );
    if (onTap == null) return pill;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: pill,
    );
  }
}
