import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_icons.dart';
import '../../widgets/common.dart';
import '../../widgets/course_cards.dart';
import '../../widgets/fx.dart';
import '../courses/course_detail_screen.dart';
import '../home_shell.dart';
import '../orders/orders_screen.dart';

/// "Today" tab, in the manner of Apple's own apps: a date eyebrow over a
/// large title, one hero card for the course in progress, small widget-like
/// stat tiles, and grouped lists below.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context, listen: false);

    return AsyncLoader<Dashboard>(
      load: () async => Dashboard.fromJson((await session.api.get('/dashboard') as Json)['data'] as Json),
      builder: (context, data, reload) => RefreshIndicator.adaptive(
        onRefresh: reload,
        edgeOffset: MediaQuery.paddingOf(context).top,
        child: _HomeBody(data: data, onOpenTab: onOpenTab),
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  const _HomeBody({required this.data, required this.onOpenTab});

  final Dashboard data;
  final ValueChanged<int> onOpenTab;

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  /// Selected profession chip; null means "Barchasi".
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final hero = data.continueCourse ?? (data.enrolled.where((c) => c.progress < 1).firstOrNull);
    final others = data.enrolled.where((c) => c.id != hero?.id && c.progress < 1).take(4).toList();

    final categories = <String>{for (final c in data.recommended) ?c.profession?.name}.toList();
    final grid = _filter == null ? data.recommended : data.recommended.where((c) => c.profession?.name == _filter).toList();
    final bottom = MediaQuery.paddingOf(context).bottom + kTabBarHeight + 24;

    var i = 0;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 10, 16, bottom),
      children: [
        _Header(user: data.user, onAvatar: () => widget.onOpenTab(HomeTabs.profile)).entrance(i++),
        const SizedBox(height: 16),
        if (hero != null)
          _ContinueCard(course: hero, lessonTitle: data.continueLessonTitle, onTap: () => openCourse(context, hero.slug)).entrance(i++)
        else
          _FirstStepCard(onBrowse: () => widget.onOpenTab(HomeTabs.courses)).entrance(i++),
        const SizedBox(height: 12),
        _StatTiles(stats: data.stats, onTap: () => widget.onOpenTab(HomeTabs.progress)).entrance(i++),
        if (data.stats.pendingOrders > 0) ...[
          const SizedBox(height: 12),
          _PendingRow(count: data.stats.pendingOrders).entrance(i++),
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Kurslarim',
            actionLabel: 'Barchasi',
            onAction: () => widget.onOpenTab(HomeTabs.courses),
          ).entrance(i++),
          const SizedBox(height: 10),
          InsetGroup(
            children: [
              for (final c in others) _CourseRow(course: c, onTap: () => openCourse(context, c.slug)),
            ],
          ).entrance(i++),
        ],
        const SizedBox(height: 12),
        _FreeLessonsRow(onTap: () => widget.onOpenTab(HomeTabs.courses)).entrance(i++),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Siz uchun').entrance(i++),
        const SizedBox(height: 12),
        if (categories.length > 1) ...[
          ChoiceChips<String?>(
            items: [(null, 'Barchasi'), for (final c in categories) (c, c)],
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ).entrance(i++),
          const SizedBox(height: 12),
        ],
        if (grid.isEmpty)
          SurfaceCard(
            child: EmptyView(
              icon: AppIcons.booksDuotone,
              title: 'Bu yo‘nalishda hozircha kurs yo‘q',
              message: 'Yangi kurslar qo‘shilishi bilan shu yerda ko‘rinadi.',
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 214,
            ),
            itemCount: grid.length,
            itemBuilder: (context, index) => CourseGridCard(
              key: ValueKey(grid[index].id),
              course: grid[index],
              onTap: () => openCourse(context, grid[index].slug),
            ).animate(delay: (index * 50).ms).fadeIn(duration: 320.ms),
          ),
      ],
    );
  }
}

/// Date eyebrow, large title and the avatar button, as in the App Store.
class _Header extends StatelessWidget {
  const _Header({required this.user, required this.onAvatar});

  final AppUser user;
  final VoidCallback onAvatar;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 5) return 'Xayrli tun';
    if (h < 11) return 'Xayrli tong';
    if (h < 18) return 'Xayrli kun';
    return 'Xayrli kech';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatToday(DateTime.now()).toUpperCase(),
                style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.1),
              ),
              const SizedBox(height: 2),
              Text(
                '$_greeting, ${user.firstName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.text, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pressable(
          onTap: onAvatar,
          scale: 0.92,
          child: Semantics(
            button: true,
            label: 'Profil',
            child: Container(
              width: 38,
              height: 38,
              margin: const EdgeInsets.only(bottom: 2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFA5A5AD), Color(0xFF85858C)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              alignment: Alignment.center,
              child: Text(user.initials, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The course in progress: a blue hero card with the next lesson and a
/// white "Davom etish" capsule.
class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.course, required this.onTap, this.lessonTitle});

  final Course course;
  final String? lessonTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        decoration: BoxDecoration(gradient: AppGradients.promo, borderRadius: BorderRadius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0)]),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAVOM ETTIRISH',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6, height: 1.15),
                  ),
                  if (lessonTitle != null && lessonTitle!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Keyingi dars: $lessonTitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 15, letterSpacing: -0.2),
                    ),
                  ],
                  const SizedBox(height: 18),
                  GradientProgress(
                    value: course.progress,
                    height: 6,
                    track: Colors.white.withValues(alpha: 0.25),
                    gradient: const LinearGradient(colors: [Colors.white, Colors.white]),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 8, 16, 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Glyph(AppIcons.playFill, size: 14, color: AppColors.accent),
                            const SizedBox(width: 6),
                            const Text('Davom etish',
                                style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 15, letterSpacing: -0.2)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${course.completedLessonsCount} / ${course.lessonsCount} dars · ${percent(course.progress)}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when the student has not started a course yet.
class _FirstStepCard extends StatelessWidget {
  const _FirstStepCard({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIconTile(icon: AppIcons.sparkleFill, color: AppColors.accent, size: 40),
          const SizedBox(height: 14),
          const Text('Birinchi kursingizni tanlang',
              style: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
          const SizedBox(height: 6),
          const Text(
            'Kursni boshlaganingizdan keyin jarayoningiz shu yerda ko‘rinadi.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 15, height: 1.35),
          ),
          const SizedBox(height: 16),
          GradientButton(label: 'Kurslarni ko‘rish', height: 48, onPressed: onBrowse),
        ],
      ),
    );
  }
}

/// Three small tiles in the manner of iOS widgets.
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.stats, required this.onTap});

  final DashboardStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Row(
        children: [
          Expanded(
            child: _Tile(
              icon: AppIcons.flameFill,
              color: AppColors.warning,
              value: '${stats.streakDays}',
              unit: 'kun',
              label: 'Seriya',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(
              icon: AppIcons.checkCircleFill,
              color: AppColors.success,
              value: '${stats.completedLessons}',
              unit: 'ta',
              label: 'Darslar',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Tile(
              icon: AppIcons.clockFill,
              color: AppColors.accent,
              value: '${stats.learningMinutes}',
              unit: 'daq',
              label: 'O‘qish vaqti',
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.value, required this.unit, required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Glyph(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6)),
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                  ),
                ],
              ),
              style: const TextStyle(color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// One course in an inset grouped list.
class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GroupRow(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(dimension: 44, child: NetImage(course.imageUrl)),
      ),
      title: course.title,
      bottom: Padding(
        padding: const EdgeInsets.only(top: 7),
        child: Row(
          children: [
            Expanded(child: GradientProgress(value: course.progress, height: 4)),
            const SizedBox(width: 10),
            Text(percent(course.progress), style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          ],
        ),
      ),
    );
  }
}

class _FreeLessonsRow extends StatelessWidget {
  const _FreeLessonsRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InsetGroup(
      children: [
        GroupRow(
          onTap: onTap,
          leading: AppIconTile(icon: AppIcons.giftFill, color: const Color(0xFFFF2D55)),
          title: 'Har kursda bepul darslar',
          subtitle: 'Sotib olishdan oldin sinab ko‘ring',
        ),
      ],
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return InsetGroup(
      children: [
        GroupRow(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrdersScreen())),
          leading: AppIconTile(icon: AppIcons.hourglassMediumFill, color: AppColors.warning),
          title: '$count ta buyurtma to‘lovni kutmoqda',
        ),
      ],
    );
  }
}
