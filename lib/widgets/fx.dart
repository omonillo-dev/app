import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';

/// Staggered entrance used by lists and sections: fade + short rise.
extension Entrance on Widget {
  Widget entrance(int index, {int stepMs = 60, double rise = 0.08}) => animate(delay: (40 + index * stepMs).ms)
      .fadeIn(duration: 420.ms, curve: Curves.easeOutCubic)
      .slideY(begin: rise, end: 0, duration: 520.ms, curve: Curves.easeOutCubic);
}

/// Deep night-blue hero with slowly drifting blue glows and a few stars —
/// Cholpon, "the morning star". Used behind white text only.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, this.child, this.stars = 46, this.intensity = 1});

  final Widget? child;
  final int stars;
  final double intensity;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  late final List<_Star> _stars = _Star.generate(widget.stars);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.hero),
      // Passthrough: fills the screen when the parent is tight, and sizes to
      // the child inside scrolling lists.
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _AuroraPainter(t: _c.value, stars: _stars, intensity: widget.intensity),
                ),
              ),
            ),
          ),
          widget.child ?? const SizedBox.expand(),
        ],
      ),
    );
  }
}

class _Star {
  _Star(this.x, this.y, this.r, this.phase, this.speed);

  final double x, y, r, phase, speed;

  static List<_Star> generate(int count) {
    final rnd = math.Random(7);
    return List.generate(
      count,
      (_) => _Star(rnd.nextDouble(), rnd.nextDouble(), 0.4 + rnd.nextDouble() * 1.3, rnd.nextDouble() * math.pi * 2, 1 + rnd.nextInt(3).toDouble()),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.t, required this.stars, required this.intensity});

  final double t;
  final List<_Star> stars;
  final double intensity;

  void _blob(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final a = t * math.pi * 2;
    final w = size.width, h = size.height;
    final m = math.max(w, h);

    // One wide violet bloom from the top, like stage light, plus two quieter
    // glows drifting at the sides.
    _blob(canvas, Offset(w * (0.5 + 0.06 * math.sin(a)), -h * 0.08), m * 0.75,
        AppColors.accent.withValues(alpha: 0.42 * intensity));
    _blob(canvas, Offset(w * (0.05 + 0.08 * math.cos(a)), h * (0.45 + 0.06 * math.sin(a * 2))), m * 0.4,
        AppColors.indigoAccent.withValues(alpha: 0.30 * intensity));
    _blob(canvas, Offset(w * (0.95 + 0.05 * math.sin(a + 1.4)), h * (0.8 + 0.05 * math.cos(a))), m * 0.4,
        const Color(0xFF5AC8FA).withValues(alpha: 0.16 * intensity));

    // Fine glitter, denser near the glow.
    final paint = Paint();
    for (final s in stars) {
      final twinkle = 0.2 + 0.8 * (0.5 + 0.5 * math.sin(a * s.speed + s.phase));
      final y = s.y * s.y; // bias towards the top
      paint.color = Colors.white.withValues(alpha: 0.55 * twinkle * (1 - y * 0.6));
      canvas.drawCircle(Offset(s.x * w, y * h), s.r * 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) => old.t != t;
}

/// Frosted glass panel for dark backgrounds.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 24, this.opacity = 0.08});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              colors: [Colors.white.withValues(alpha: opacity + 0.04), Colors.white.withValues(alpha: opacity * 0.5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Scales down slightly while pressed, with a light haptic tap.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.97, this.haptic = true});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (widget.onTap == null || _down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Primary call to action: a flat system-blue button, as on iOS.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = AppGradients.violet,
    this.foreground = Colors.white,
    this.busy = false,
    this.height = 52,
    this.shine = false,
    this.iconAfter = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Gradient gradient;
  final Color foreground;
  final bool busy;
  final double height;
  final bool shine;
  final bool iconAfter;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final iconWidget = icon == null ? null : Glyph(icon!, size: 20, color: foreground);
    Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: busy
          ? [SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground))]
          : [
              if (iconWidget != null && !iconAfter) ...[iconWidget, const SizedBox(width: 10)],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: foreground, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.4),
                ),
              ),
              if (iconWidget != null && iconAfter) ...[const SizedBox(width: 10), iconWidget],
            ],
    );

    Widget fill = DecoratedBox(decoration: BoxDecoration(gradient: gradient));
    if (shine && enabled) {
      fill = fill
          .animate(onPlay: (c) => c.repeat())
          .shimmer(delay: 2600.ms, duration: 1300.ms, color: Colors.white.withValues(alpha: 0.3), angle: 0.5);
    }

    Widget button = Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: fill),
            Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: content)),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: enabled || busy ? 1 : 0.45,
          duration: const Duration(milliseconds: 200),
          child: Pressable(onTap: enabled ? onPressed : null, child: button),
        ),
      ),
    );
  }
}

/// Rounded square with a soft tint behind a duotone icon.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.navy,
    this.size = 44,
    this.gradient,
    this.radius,
  });

  final IconData icon;
  final Color color;
  final double size;
  final Gradient? gradient;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final onGradient = gradient != null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onGradient ? null : color.withValues(alpha: 0.12),
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius ?? size * 0.28),
      ),
      child: Center(
        child: Glyph(
          icon,
          size: size * 0.5,
          color: onGradient ? Colors.white : color,
          duotoneSecondaryOpacity: onGradient ? 0.35 : 0.25,
        ),
      ),
    );
  }
}

/// Circular progress with a gradient sweep, animated from zero.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 7,
    this.track,
    this.gradient = AppGradients.ring,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? track;
  final Gradient gradient;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 1300),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(value: v, stroke: stroke, track: track ?? AppColors.tint, gradient: gradient),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.stroke, required this.track, required this.gradient});

  final double value;
  final double stroke;
  final Color track;
  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(arcRect, 0, math.pi * 2, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track);
    if (value <= 0) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 2);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawArc(arcRect, 0, math.pi * 2 * value, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value || old.track != track;
}

/// Rounded progress bar: light grey track and a solid blue fill, grown in on
/// first build.
class GradientProgress extends StatelessWidget {
  const GradientProgress({super.key, required this.value, this.height = 8, this.track, this.gradient = AppGradients.violet});

  final double value;
  final double height;
  final Color? track;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(color: track ?? AppColors.surfaceTop, borderRadius: BorderRadius.circular(height)),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => FractionallySizedBox(
          widthFactor: v <= 0 ? 0 : math.max(v, 0.06),
          child: Container(
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(height)),
          ),
        ),
      ),
    );
  }
}

/// Number that counts up to [value].
class CountUp extends StatelessWidget {
  const CountUp({super.key, required this.value, this.style, this.suffix = ''});

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text('${v.round()}$suffix', style: style),
    );
  }
}

/// Flame that gently flickers — used for the learning streak.
class FlickerFlame extends StatelessWidget {
  const FlickerFlame({super.key, this.size = 28, this.active = true});

  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final icon = ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        colors: [Color(0xFFFFE08A), Color(0xFFF59E3B), Color(0xFFE2543A)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect),
      child: Glyph(AppIcons.flameFill, size: size, color: Colors.white),
    );
    if (!active) return Opacity(opacity: 0.45, child: icon);
    return icon
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 0.92, end: 1.06, duration: 900.ms, curve: Curves.easeInOut)
        .rotate(begin: -0.012, end: 0.012, duration: 700.ms);
  }
}

/// Short star burst shown when a lesson is finished.
Future<void> showCelebration(BuildContext context, {String title = 'Barakalla!', String? subtitle}) async {
  HapticFeedback.mediumImpact();
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _Celebration(title: title, subtitle: subtitle, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.title, required this.subtitle, required this.onDone});

  final String title;
  final String? subtitle;
  final VoidCallback onDone;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))
    ..forward().whenComplete(widget.onDone);
  late final List<_Particle> _particles = _Particle.burst(42);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final fadeOut = t < 0.75 ? 1.0 : 1 - (t - 0.75) / 0.25;
          final pop = Curves.elasticOut.transform((t * 2.2).clamp(0, 1));
          return Opacity(
            opacity: fadeOut.clamp(0, 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.black.withValues(alpha: 0.55 * fadeOut)),
                CustomPaint(painter: _BurstPainter(t: t, particles: _particles)),
                Center(
                  child: Transform.scale(
                    scale: pop,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppGradients.success,
                              boxShadow: AppShadows.glow(AppColors.success, alpha: 0.55),
                            ),
                            child: Glyph(AppIcons.checkBold, color: Colors.white, size: 48),
                          ),
                          const SizedBox(height: 18),
                          Text(widget.title,
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 6),
                            Text(widget.subtitle!, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Particle {
  _Particle(this.angle, this.speed, this.size, this.color, this.spin);

  final double angle, speed, size, spin;
  final Color color;

  static List<_Particle> burst(int n) {
    final rnd = math.Random();
    const colors = [AppColors.accent, Color(0xFF5AC8FA), AppColors.warning, Colors.white, AppColors.success, Color(0xFFFF2D55)];
    return List.generate(
      n,
      (_) => _Particle(rnd.nextDouble() * math.pi * 2, 180 + rnd.nextDouble() * 260, 4 + rnd.nextDouble() * 7,
          colors[rnd.nextInt(colors.length)], rnd.nextDouble() * 6 - 3),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.t, required this.particles});

  final double t;
  final List<_Particle> particles;

  Path _star(double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final rr = i.isEven ? r : r * 0.42;
      final a = i * math.pi / 4 - math.pi / 2;
      final o = Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 20);
    final e = Curves.easeOutCubic.transform(t);
    for (final p in particles) {
      final d = p.speed * e;
      final pos = center + Offset(math.cos(p.angle) * d, math.sin(p.angle) * d + 160 * t * t);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * t);
      canvas.drawPath(_star(p.size * (1 - t * 0.4)), Paint()..color = p.color.withValues(alpha: (1 - t).clamp(0, 1)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}
