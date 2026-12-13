import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../api/api_client.dart';
import '../state/session.dart';
import '../theme/app_theme.dart';
import 'fx.dart';
import 'logo.dart';
import 'app_icons.dart';

/// Brand loader: the Cholpon mark breathing inside a soft glow.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [AppColors.brass.withValues(alpha: dark ? 0.35 : 0.22), Colors.transparent]),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 0.8, end: 1.25, duration: 1100.ms, curve: Curves.easeInOut),
          const CholponMark(size: 40)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.94, end: 1.04, duration: 1100.ms, curve: Curves.easeInOut),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon: AppIcons.wifiSlashDuotone, color: AppColors.danger, size: 76)
                .animate()
                .fadeIn(duration: 300.ms)
                .shake(hz: 3, offset: const Offset(4, 0), duration: 600.ms),
            const SizedBox(height: 18),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (onRetry != null) ...[
              const SizedBox(height: 22),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: Glyph(AppIcons.arrowClockwiseBold, size: 18),
                label: const Text('Qayta urinish'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [AppColors.indigo.withValues(alpha: 0.12), Colors.transparent]),
                ),
              ),
              IconBadge(icon: icon, size: 72, color: AppColors.navy),
            ],
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: -3, end: 3, duration: 1800.ms, curve: Curves.easeInOut),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mist)),
          ],
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0),
    );
  }
}

/// Large screen title for the main tabs.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle != null)
                Text(subtitle!.toUpperCase(),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2)),
              if (subtitle != null) const SizedBox(height: 2),
              Text(title, style: theme.textTheme.headlineMedium?.copyWith(fontSize: 34, letterSpacing: -0.9, height: 1.15)),
            ],
          ),
        ),
        ?trailing,
      ],
    ).animate().fadeIn(duration: 350.ms).slideX(begin: -0.04, end: 0, curve: Curves.easeOutCubic);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction, this.icon});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Glyph(icon!, size: 20, color: AppColors.accent),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: AppColors.text)),
        ),
        if (actionLabel != null)
          Pressable(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(actionLabel!, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w400, fontSize: 16, letterSpacing: -0.3)),
            ),
          ),
      ],
    );
  }
}

/// Round grey button with an icon, used in card corners and app bars.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, this.onTap, this.size = 36, this.filled = false, this.tooltip});

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final bool filled;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? AppColors.accent : AppColors.surfaceTop,
        ),
        child: Center(child: Glyph(icon, size: size * 0.46, color: filled ? Colors.white : AppColors.text)),
      ),
    );
    return tooltip == null ? button : Semantics(button: true, label: tooltip, child: button);
  }
}

/// Category chips: the selected one is a filled dark pill, the rest are
/// white pills, like the filters in Apple's own apps.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({super.key, required this.items, required this.selected, required this.onSelected, this.padding = EdgeInsets.zero});

  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final (value, label) in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Pressable(
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: value == selected ? AppColors.text : AppColors.surface,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                      color: value == selected ? Colors.white : AppColors.text,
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

/// White rounded card on the grey canvas — the base surface of the app.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 18, this.onTap, this.gradient});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? AppColors.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
    return onTap == null ? card : Pressable(onTap: onTap, child: card);
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.icon, this.background = AppColors.surfaceTop, this.foreground = AppColors.text, this.border});

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Glyph(icon!, size: 14, color: foreground), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glassy pill for use on images and dark surfaces.
class GlassPill extends StatelessWidget {
  const GlassPill({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 99,
      opacity: 0.14,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Glyph(icon!, size: 14, color: Colors.white), const SizedBox(width: 5)],
          Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.height = 8, this.track, this.gradient = AppGradients.brass});

  final double value;
  final double height;
  final Color? track;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => GradientProgress(value: value, height: height, track: track, gradient: gradient);
}

/// Network image with a branded placeholder. Uses an <img> element on the web
/// so images load without CORS headers.
class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return const _ImagePlaceholder();
    return Image.network(
      url!,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stack) => const _ImagePlaceholder(),
      frameBuilder: (context, child, frame, sync) => sync
          ? child
          : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: const Duration(milliseconds: 350), child: child),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.night),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(child: Glyph(AppIcons.bookOpenTextDuotone, color: AppColors.accent.withValues(alpha: 0.55), size: 34)),
        ],
      ),
    );
  }
}

void showMessage(BuildContext context, String message, {IconData? icon}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Glyph(icon ?? AppIcons.infoFill, color: AppColors.brassBright, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Loads data from the API, shows loading and error states, and reloads
/// whenever [Session.touchData] signals a change (purchase, finished lesson…).
class AsyncLoader<T> extends StatefulWidget {
  const AsyncLoader({super.key, required this.load, required this.builder, this.frame, this.listenToData = true});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  /// Wraps the loading and error states (for example in a Scaffold).
  final Widget Function(Widget child)? frame;
  final bool listenToData;

  @override
  State<AsyncLoader<T>> createState() => _AsyncLoaderState<T>();
}

class _AsyncLoaderState<T> extends State<AsyncLoader<T>> {
  T? _data;
  bool _hasData = false;
  String? _error;
  ValueNotifier<int>? _version;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.listenToData) return;
    final version = SessionScope.of(context, listen: false).dataVersion;
    if (!identical(version, _version)) {
      _version?.removeListener(_reload);
      _version = version..addListener(_reload);
    }
  }

  @override
  void dispose() {
    _version?.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    if (!_hasData && _error != null) setState(() => _error = null);
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _hasData = true;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      if (_hasData) {
        showMessage(context, error.message, icon: AppIcons.warningCircleFill);
      } else {
        setState(() => _error = error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (_hasData) {
      child = KeyedSubtree(key: const ValueKey('data'), child: widget.builder(context, _data as T, _reload));
    } else {
      final state = _error == null
          ? const LoadingView(key: ValueKey('loading'))
          : ErrorView(key: const ValueKey('error'), message: _error!, onRetry: _reload);
      child = widget.frame?.call(state) ?? state;
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: child,
    );
  }
}

/// Settings-style icon: a white glyph on a small coloured rounded square.
class AppIconTile extends StatelessWidget {
  const AppIconTile({super.key, required this.icon, required this.color, this.size = 30});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * 0.24)),
      alignment: Alignment.center,
      child: Glyph(icon, size: size * 0.6, color: Colors.white),
    );
  }
}

/// iOS inset grouped list: a white rounded block of rows split by hairlines
/// that start under the text, not under the icon.
class InsetGroup extends StatelessWidget {
  const InsetGroup({super.key, required this.children, this.header, this.footer, this.dividerIndent = 58});

  final List<Widget> children;
  final String? header;
  final String? footer;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 7),
            child: Text(header!.toUpperCase(),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 13, letterSpacing: -0.1)),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: ColoredBox(
            color: AppColors.surface,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(height: 0.5, thickness: 0.5, indent: dividerIndent, color: AppColors.separator),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 0),
            child: Text(footer!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.35)),
          ),
      ],
    );
  }
}

/// One row of an [InsetGroup]: optional leading icon, title, subtitle or a
/// custom bottom widget, and a trailing value or chevron.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.bottom,
    this.onTap,
    this.titleColor,
    this.chevron = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final String? value;
  final Widget? bottom;
  final VoidCallback? onTap;
  final Color? titleColor;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: titleColor ?? AppColors.text, fontSize: 16.5, letterSpacing: -0.35, height: 1.25),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5, height: 1.3)),
                ],
                ?bottom,
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            Text(value!, style: const TextStyle(color: AppColors.textMuted, fontSize: 16, letterSpacing: -0.3)),
          ],
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          if (onTap != null && chevron && trailing == null) ...[
            const SizedBox(width: 8),
            Glyph(AppIcons.caretRightBold, size: 14, color: AppColors.textFaint),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, highlightColor: const Color(0xFFE5E5EA), child: row),
    );
  }
}
