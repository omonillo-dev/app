import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../../widgets/app_icons.dart';

/// Language → country → profession. Shown after sign-up and from the profile.
class PathScreen extends StatelessWidget {
  const PathScreen({super.key, this.onboarding = false});

  /// First run: no back button, and a sign-out link instead.
  final bool onboarding;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context, listen: false);

    return AsyncLoader<Catalog>(
      listenToData: false,
      load: () async => Catalog.fromJson((await session.api.get('/catalog') as Json)['data'] as Json),
      frame: (child) => Scaffold(appBar: AppBar(leading: onboarding ? null : const BackButton(), automaticallyImplyLeading: false), body: child),
      builder: (context, catalog, reload) => _PathPicker(catalog: catalog, onboarding: onboarding),
    );
  }
}

class _PathPicker extends StatefulWidget {
  const _PathPicker({required this.catalog, required this.onboarding});

  final Catalog catalog;
  final bool onboarding;

  @override
  State<_PathPicker> createState() => _PathPickerState();
}

class _PathPickerState extends State<_PathPicker> {
  int _step = 0;
  late final List<int?> _selected;
  bool _busy = false;

  static const _titles = ['Qaysi tilni o‘rganasiz?', 'Qaysi davlatda ishlaysiz?', 'Kasbingiz qaysi?'];
  static final _stepIcons = [AppIcons.translateDuotone, AppIcons.globeHemisphereEastDuotone, AppIcons.briefcaseDuotone];

  static const _hints = [
    'Darslar shu tilda bo‘ladi.',
    'Davlatning ish madaniyati va iboralari hisobga olinadi.',
    'Kasbingizda kerak bo‘ladigan so‘zlar va dialoglar.',
  ];

  @override
  void initState() {
    super.initState();
    final user = SessionScope.of(context, listen: false).user;
    _selected = [user?.language?.id, user?.country?.id, user?.profession?.id];
  }

  List<PathItem> get _items => switch (_step) {
        0 => widget.catalog.languages,
        1 => widget.catalog.countries,
        _ => widget.catalog.professions,
      };

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    try {
      await SessionScope.of(context, listen: false).updatePath(
        languageId: _selected[0]!,
        countryId: _selected[1]!,
        professionId: _selected[2]!,
      );
      if (!widget.onboarding && mounted) {
        showMessage(context, 'Yo‘nalishingiz saqlandi.');
        navigator.pop();
      }
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else if (!widget.onboarding) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = SessionScope.of(context, listen: false);
    final items = _items;
    final selected = _selected[_step];

    return PopScope(
      canPop: _step == 0 && !widget.onboarding,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: _step > 0 || !widget.onboarding
              ? IconButton(icon: Glyph(AppIcons.arrowLeftBold), tooltip: 'Orqaga', onPressed: _back)
              : null,
          title: Text(widget.onboarding ? 'Yo‘nalishingiz' : 'Yo‘nalishni o‘zgartirish'),
          actions: [
            if (widget.onboarding)
              TextButton.icon(onPressed: session.logout, icon: Glyph(AppIcons.signOutBold, size: 18), label: const Text('Chiqish')),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                        decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(3)),
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          widthFactor: i <= _step ? 1 : 0,
                          child: Container(decoration: BoxDecoration(gradient: AppGradients.brass, borderRadius: BorderRadius.circular(3))),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
              child: Column(
                key: ValueKey(_step),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(icon: _stepIcons[_step], gradient: AppGradients.navy, color: AppColors.navy, size: 52),
                  const SizedBox(height: 14),
                  Text('${_step + 1}-QADAM / 3', style: const TextStyle(color: AppColors.brassDeep, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
                  const SizedBox(height: 6),
                  Text(_titles[_step], style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(_hints[_step], style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mist)),
                ],
              ).animate(key: ValueKey(_step)).fadeIn(duration: 350.ms).slideX(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
            ),
            Expanded(
              child: items.isEmpty
                  ? EmptyView(icon: AppIcons.trayDuotone, title: 'Hozircha variantlar yo‘q')
                  : _step == 2
                      ? GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) => _ProfessionTile(
                            key: ValueKey('p${items[index].id}'),
                            item: items[index],
                            selected: items[index].id == selected,
                            onTap: () => setState(() => _selected[_step] = items[index].id),
                          ).animate(delay: (index.clamp(0, 10) * 50).ms).fadeIn(duration: 350.ms).scaleXY(begin: 0.9, end: 1, curve: Curves.easeOutBack),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: items.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) => _ChoiceTile(
                            key: ValueKey('${_step}c${items[index].id}'),
                            item: items[index],
                            isCountry: _step == 1,
                            selected: items[index].id == selected,
                            onTap: () => setState(() => _selected[_step] = items[index].id),
                          ).entrance(index.clamp(0, 10), stepMs: 45),
                        ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: AppShadows.lifted,
                ),
                child: GradientButton(
                  label: _step < 2 ? 'Davom etish' : 'Saqlash va boshlash',
                  icon: _step < 2 ? AppIcons.arrowRightBold : AppIcons.rocketLaunchBold,
                  iconAfter: true,
                  gradient: _step < 2 ? AppGradients.night : AppGradients.brass,
                  foreground: Colors.white,
                  busy: _busy,
                  onPressed: selected == null ? null : _next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({super.key, required this.item, required this.selected, required this.onTap, required this.isCountry});

  final PathItem item;
  final bool selected;
  final bool isCountry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = (item.code ?? '').toUpperCase();
    final subtitle = isCountry ? item.description : [item.nativeName, item.description].whereType<String>().join(' · ');

    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? AppColors.tint : AppColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.navy : Colors.transparent, width: 1.6),
          boxShadow: selected ? AppShadows.glow(AppColors.navy, alpha: 0.15) : AppShadows.soft,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? null : AppColors.sand,
                  gradient: selected ? AppGradients.night : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.brassBright : AppColors.navy,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: theme.textTheme.titleSmall),
                    if (subtitle != null && subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                child: selected
                    ? Glyph(AppIcons.checkCircleFill, key: ValueKey(true), color: AppColors.navy, size: 26)
                    : Glyph(AppIcons.circle, key: ValueKey(false), color: AppColors.line, size: 26),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfessionTile extends StatelessWidget {
  const _ProfessionTile({super.key, required this.item, required this.selected, required this.onTap});

  final PathItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? AppColors.brass : Colors.transparent, width: 2.5),
          boxShadow: selected ? AppShadows.glow(AppColors.brass, alpha: 0.3) : AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(item.imageUrl),
                  if (selected)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.brass),
                        child: Glyph(AppIcons.checkBold, size: 16, color: Colors.white),
                      ).animate().scaleXY(begin: 0, end: 1, curve: Curves.easeOutBack, duration: 400.ms),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
