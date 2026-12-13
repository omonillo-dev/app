import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../lessons/lesson_screen.dart';
import '../orders/purchase.dart';
import '../../widgets/app_icons.dart';

void openCourse(BuildContext context, String slug) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourseDetailScreen(slug: slug)));
}

class CourseDetailScreen extends StatelessWidget {
  const CourseDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final api = SessionScope.of(context, listen: false).api;

    return AsyncLoader<Course>(
      load: () async => Course.fromJson((await api.get('/courses/$slug') as Json)['data'] as Json),
      frame: (child) => Scaffold(appBar: AppBar(leading: const BackButton()), body: child),
      builder: (context, course, reload) => _CourseView(course: course, reload: reload),
    );
  }
}

class _CourseView extends StatefulWidget {
  const _CourseView({required this.course, required this.reload});

  final Course course;
  final Future<void> Function() reload;

  @override
  State<_CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<_CourseView> {
  bool _buying = false;

  Course get course => widget.course;

  void _openLesson(int index) {
    final lesson = course.lessons[index];
    if (lesson.isLocked) {
      showMessage(context, 'Bu dars kursni olgandan keyin ochiladi.', icon: AppIcons.lockSimpleFill);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LessonScreen(course: course, initialIndex: index)));
  }

  int get _nextLessonIndex {
    final index = course.lessons.indexWhere((lesson) => !lesson.isLocked && !lesson.isCompleted);
    return index >= 0 ? index : 0;
  }

  Future<void> _buy() async {
    setState(() => _buying = true);
    await purchaseCourse(context, course);
    if (mounted) setState(() => _buying = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final freeLessons = course.lessons.where((lesson) => lesson.isPreview).length;
    final next = course.isEnrolled ? _nextLessonIndex : -1;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        onRefresh: widget.reload,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: 300,
              backgroundColor: AppColors.night,
              foregroundColor: Colors.white,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: GlassPanel(
                  radius: 14,
                  padding: EdgeInsets.zero,
                  child: IconButton(
                    tooltip: 'Orqaga',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Glyph(AppIcons.arrowLeftBold, color: Colors.white, size: 20),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetImage(course.imageUrl).animate().scaleXY(begin: 1.15, end: 1, duration: 1200.ms, curve: Curves.easeOutCubic),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0x80070F1F), Color(0x1A070F1F), Color(0xF2070F1F)],
                          stops: [0, 0.4, 1],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 22,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (course.language != null) GlassPill(label: course.language!.name, icon: AppIcons.translateBold),
                              if (course.country != null) GlassPill(label: course.country!.name, icon: AppIcons.globeHemisphereEastBold),
                              if (course.profession != null) GlassPill(label: course.profession!.name, icon: AppIcons.briefcaseBold),
                            ],
                          ).entrance(0),
                          const SizedBox(height: 12),
                          Text(
                            course.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, height: 1.2),
                          ).entrance(1),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              sliver: SliverList.list(
                children: [
                  if (course.summary != null && course.summary!.isNotEmpty) ...[
                    Text(course.summary!, style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.mist)).entrance(2),
                    const SizedBox(height: 18),
                  ],
                  Row(
                    children: [
                      Expanded(child: _InfoTile(icon: AppIcons.videoCameraDuotone, value: '${course.lessonsCount}', label: 'dars', color: AppColors.indigo)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTile(
                          icon: AppIcons.clockCountdownDuotone,
                          value: course.totalMinutes > 0 ? formatMinutes(course.totalMinutes) : '—',
                          label: 'davomiyligi',
                          color: AppColors.brassDeep,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTile(
                          icon: AppIcons.cellSignalHighDuotone,
                          value: course.levelLabel.isEmpty ? '—' : course.levelLabel,
                          label: 'daraja',
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ).entrance(3),
                  if (!course.isEnrolled && freeLessons > 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.brassSoft,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          IconBadge(icon: AppIcons.giftDuotone, color: AppColors.brassText, size: 38),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              '$freeLessons ta dars bepul — sotib olishdan oldin sinab ko‘ring',
                              style: const TextStyle(color: AppColors.brassText, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ).entrance(4),
                  ],
                  if (course.isEnrolled) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
                      child: Row(
                        children: [
                          ProgressRing(
                            value: course.progress,
                            size: 64,
                            stroke: 6,
                            child: Text(percent(course.progress),
                                style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700, fontSize: 14)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Glyph(AppIcons.sealCheckFill, color: AppColors.accent, size: 18),
                                    SizedBox(width: 6),
                                    Text('Kurs sizda ochiq', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w600, fontSize: 16)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${course.completedLessonsCount} / ${course.lessonsCount} dars tugatildi',
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                                ),
                                const SizedBox(height: 10),
                                ProgressLine(value: course.progress, height: 5),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).entrance(4),
                  ],
                  if (course.description != null && course.description!.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    const SectionHeader(title: 'Kurs haqida'),
                    const SizedBox(height: 10),
                    Text(course.description!, style: const TextStyle(color: AppColors.text, fontSize: 16, height: 1.5, letterSpacing: -0.2)),
                  ],
                  const SizedBox(height: 26),
                  const SectionHeader(title: 'Darslar'),
                  const SizedBox(height: 12),
                  if (course.lessons.isEmpty)
                    EmptyView(icon: AppIcons.filmSlateDuotone, title: 'Darslar tez orada qo‘shiladi'),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.builder(
                itemCount: course.lessons.length,
                itemBuilder: (context, index) => _LessonRow(
                  index: index,
                  lesson: course.lessons[index],
                  enrolled: course.isEnrolled,
                  isNext: index == next,
                  isLast: index == course.lessons.length - 1,
                  onTap: () => _openLesson(index),
                ).entrance(index.clamp(0, 10), stepMs: 45),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF9F9F9),
          border: Border(top: BorderSide(color: AppColors.separator, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: course.isEnrolled
                ? GradientButton(
                    label: course.completedLessonsCount == 0 ? 'Birinchi darsni boshlash' : 'Davom ettirish',
                    icon: AppIcons.playFill,
                    gradient: AppGradients.violet,
                    foreground: Colors.white,
                    onPressed: course.lessons.isEmpty ? null : () => _openLesson(_nextLessonIndex),
                  )
                : Row(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(formatMoney(course.price, course.currency), style: theme.textTheme.headlineSmall),
                          Text('bir martalik to‘lov', style: theme.textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GradientButton(
                          label: 'Kursni olish',
                          icon: AppIcons.lockKeyOpenBold,
                          busy: _buying,
                          onPressed: _buy,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ).animate().slideY(begin: 1, end: 0, delay: 250.ms, duration: 500.ms, curve: Curves.easeOutCubic),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.value, required this.label, required this.color});

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, color: color, size: 36),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// One step of the lesson timeline: node, connector line and card.
class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.index,
    required this.lesson,
    required this.enrolled,
    required this.isNext,
    required this.isLast,
    required this.onTap,
  });

  final int index;
  final Lesson lesson;
  final bool enrolled;
  final bool isNext;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget node;
    if (lesson.isCompleted) {
      node = Container(
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppGradients.success, boxShadow: AppShadows.glow(AppColors.success, alpha: 0.3)),
        child: Glyph(AppIcons.checkBold, color: Colors.white, size: 18),
      );
    } else if (lesson.isLocked) {
      node = Container(
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.paper, border: Border.all(color: AppColors.line, width: 1.5)),
        child: Glyph(AppIcons.lockSimpleFill, color: AppColors.haze, size: 16),
      );
    } else {
      node = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isNext ? AppGradients.brass : AppGradients.navy,
          boxShadow: AppShadows.glow(isNext ? AppColors.brass : AppColors.navy, alpha: 0.35),
        ),
        child: Glyph(AppIcons.playFill, color: Colors.white, size: 16),
      );
    }

    final meta = [
      '${index + 1}-dars',
      if (lesson.durationMinutes != null) '${lesson.durationMinutes} daq',
    ].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                const SizedBox(height: 18),
                SizedBox.square(
                  dimension: 38,
                  child: isNext
                      ? node.animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 1, end: 1.1, duration: 900.ms, curve: Curves.easeInOut)
                      : node,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: lesson.isCompleted ? AppColors.success.withValues(alpha: 0.4) : AppColors.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                onTap: onTap,
                scale: 0.98,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                  decoration: BoxDecoration(
                    color: lesson.isLocked ? AppColors.paper.withValues(alpha: 0.6) : AppColors.paper,
                    borderRadius: BorderRadius.circular(20),
                    border: isNext ? Border.all(color: AppColors.brass, width: 1.5) : null,
                    boxShadow: lesson.isLocked ? null : AppShadows.soft,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isNext)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text('KEYINGI DARS',
                                    style: TextStyle(color: AppColors.violetBright, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                              ),
                            Text(
                              lesson.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(color: lesson.isLocked ? AppColors.mist : AppColors.ink),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Glyph(AppIcons.clockDuotone, size: 14, color: AppColors.haze),
                                const SizedBox(width: 4),
                                Text(meta, style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (lesson.isPreview && !enrolled)
                        Pill(label: 'Bepul', icon: AppIcons.giftFill, background: AppColors.brassSoft, foreground: AppColors.brassText),
                      if (!lesson.isLocked) ...[
                        const SizedBox(width: 6),
                        Glyph(AppIcons.caretRightBold, color: AppColors.haze, size: 16),
                      ],
                    ],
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
