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
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Draws a Material Symbol filled, for an "on" state.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!isApple(context)) {
      return IconButton(
        tooltip: tooltip,
        icon: Icon(icon, fill: filled ? 1 : null),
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
