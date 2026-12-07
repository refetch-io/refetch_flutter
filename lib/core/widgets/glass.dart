import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/platform.dart';

/// The web's spring easing (`--ease-spring`).
const springCurve = Cubic(0.34, 1.36, 0.64, 1);

/// Liquid Glass, as refetch.io draws its floating tab bar: a blurred,
/// translucent fill with a bright top sheen, a fine rim and a lifted shadow.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 999,
    this.lifted = true,
  });

  final Widget child;
  final double radius;

  /// The deep floating shadow; header buttons sit on the page and take only
  /// the soft contact shadow.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(radius);
    return CustomPaint(
      painter: _OuterShadow(
        shadows: lifted ? c.glassShadow : c.glassShadow.skip(1).toList(),
        radius: radius,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(color: c.glassFill),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: shape,
                border: Border.all(color: c.glassRim, width: 0.5),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.glassSheen, c.glassSheen.withValues(alpha: 0)],
                  stops: const [0, 0.42],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws shadows only outside the shape, as CSS does, so they don't darken
/// the translucent glass.
class _OuterShadow extends CustomPainter {
  const _OuterShadow({required this.shadows, required this.radius});

  final List<BoxShadow> shadows;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (shadows.isEmpty) return;
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect((Offset.zero & size).inflate(80)),
        Path()..addRRect(shape),
      ),
    );
    for (final shadow in shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadow old) =>
      old.shadows != shadows || old.radius != radius;
}

/// A header action: a round glass button on Apple platforms (as Beep's
/// toolbar buttons), a Material icon button elsewhere.
class HeaderButton extends StatelessWidget {
  const HeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!isApple(context)) {
      return IconButton(
        tooltip: tooltip,
        icon: Icon(icon),
        onPressed: onPressed,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
      child: Semantics(
        button: true,
        label: tooltip,
        child: Pressable(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 40,
            child: Glass(
              lifted: false,
              child: Center(child: Icon(icon, size: 20, color: c.label)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shrinks a little while held, like the web's `pressable` and UIKit's
/// highlighted state.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: onTap == null ? null : (_) => _set(true),
      onTapUp: onTap == null ? null : (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap();
            },
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: Duration(milliseconds: _down ? 80 : 280),
        curve: _down ? Curves.easeOut : springCurve,
        child: widget.child,
      ),
    );
  }
}

/// One destination in a [GlassTabBar].
typedef GlassTab = ({String label, IconData icon, IconData selectedIcon});

/// refetch.io's floating mobile tab bar: a glass capsule of tabs with a
/// sliding selection, and a round search button beside it (as in iOS 26).
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
    required this.searchIcon,
    required this.onSearch,
  });

  final List<GlassTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final IconData searchIcon;
  final VoidCallback onSearch;

  static const height = 62.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.l,
        AppSpace.s,
        AppSpace.l,
        bottom > 14 ? bottom : 14,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: SizedBox(
                height: height,
                child: Glass(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final slot = box.maxWidth / tabs.length;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 500),
                              curve: springCurve,
                              left: slot * currentIndex,
                              top: 0,
                              bottom: 0,
                              width: slot,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: c.glassSelected,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (final (index, tab) in tabs.indexed)
                                  Expanded(
                                    child: _TabItem(
                                      tab: tab,
                                      selected: index == currentIndex,
                                      onTap: () => onTap(index),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: 'Search',
            child: Pressable(
              onTap: onSearch,
              child: SizedBox.square(
                dimension: height,
                child: Glass(
                  child: Center(
                    child: Icon(searchIcon, size: 22, color: c.label),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final GlassTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.brandText : c.label;
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? tab.selectedIcon : tab.icon,
              size: 23,
              color: color,
            ),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
