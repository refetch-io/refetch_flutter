import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pulses its child while content loads, holding the content's space so
/// nothing moves when it arrives (Beep's placeholders).
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: Tween<double>(
        begin: 1,
        end: 0.45,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// A rounded stand-in for a line of text, an icon or a number.
class Bone extends StatelessWidget {
  const Bone({super.key, this.width, required this.height, this.radius = 6});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.fill,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A card of [count] placeholder rows with hairlines between, the shape of an
/// inset grouped list while it loads.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.count,
    required this.row,
    this.indent = AppSpace.l,
  });

  final int count;
  final Widget Function(int index) row;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: Shimmer(
          child: DecoratedBox(
            decoration: AppTheme.cardDecoration(context.colors),
            child: Column(
              children: [
                for (var i = 0; i < count; i++) ...[
                  if (i > 0) Divider(indent: indent, height: 0.5),
                  row(i),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A story row while the feed loads: rank, vote, two title lines, meta.
class PostRowSkeleton extends StatelessWidget {
  const PostRowSkeleton({super.key, this.ranked = true, this.seed = 0});

  final bool ranked;
  final int seed;

  @override
  Widget build(BuildContext context) {
    // Vary line lengths so the list doesn't look stamped.
    final short = 0.45 + (seed * 37 % 40) / 100;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s, 14, AppSpace.l, 14),
      child: Row(
        children: [
          if (ranked) ...[
            const SizedBox(
              width: 24,
              child: Align(
                alignment: Alignment.centerRight,
                child: Bone(width: 10, height: 12),
              ),
            ),
            const SizedBox(width: AppSpace.xxs),
          ],
          const SizedBox(
            width: 32,
            child: Column(
              children: [
                Bone(width: 14, height: 10),
                SizedBox(height: 6),
                Bone(width: 16, height: 12),
                SizedBox(height: 6),
                Bone(width: 14, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Bone(height: 14),
                  const SizedBox(height: 7),
                  Bone(width: box.maxWidth * short, height: 14),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Bone(width: 16, height: 16, radius: 4),
                      SizedBox(width: AppSpace.xs),
                      Bone(width: 110, height: 11),
                      SizedBox(width: AppSpace.s),
                      Bone(width: 36, height: 11),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A list row while it loads: an optional icon and one or two lines.
class RowSkeleton extends StatelessWidget {
  const RowSkeleton({
    super.key,
    this.icon = 0,
    this.subtitle = true,
    this.seed = 0,
  });

  /// Size of the leading icon placeholder; 0 for none.
  final double icon;
  final bool subtitle;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final title = 90.0 + (seed * 53 % 90);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.l,
        vertical: AppSpace.m,
      ),
      child: Row(
        children: [
          if (icon > 0) ...[
            Bone(width: icon, height: icon, radius: icon * 0.22),
            const SizedBox(width: AppSpace.m),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(width: title, height: 14),
              if (subtitle) ...[
                const SizedBox(height: 6),
                const Bone(width: 70, height: 11),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
