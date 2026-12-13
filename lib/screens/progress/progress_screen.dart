import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../../widgets/week_chart.dart';
import '../courses/course_detail_screen.dart';
import '../../widgets/app_icons.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = SessionScope.of(context, listen: false).api;

    return SafeArea(
      bottom: false,
      child: AsyncLoader<Dashboard>(
        load: () async => Dashboard.fromJson((await api.get('/dashboard') as Json)['data'] as Json),
        builder: (context, data, reload) {
          final theme = Theme.of(context);
          final stats = data.stats;
          final overall = stats.totalLessons == 0 ? 0.0 : stats.completedLessons / stats.totalLessons;

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              children: [
                const ScreenTitle(title: 'Natijalar', subtitle: 'Sizning o‘sishingiz'),
                const SizedBox(height: 18),
                _StreakCard(days: stats.streakDays, overall: overall).entrance(0),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _Metric(label: 'Tugatilgan darslar', value: '${stats.completedLessons}', icon: AppIcons.checkCircleDuotone, color: AppColors.success),
                    _Metric(label: 'O‘qish vaqti', value: formatMinutes(stats.learningMinutes), icon: AppIcons.clockCountdownDuotone, color: AppColors.indigo),
                    _Metric(label: 'Mening kurslarim', value: '${stats.enrolledCourses}', icon: AppIcons.booksDuotone, color: AppColors.brassDeep),
                    _Metric(label: 'Umumiy progress', value: percent(overall), icon: AppIcons.trendUpDuotone, color: AppColors.navy),
                  ].animate(interval: 70.ms, delay: 120.ms).fadeIn(duration: 400.ms).scaleXY(begin: 0.92, end: 1, curve: Curves.easeOutBack),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.soft),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(icon: AppIcons.chartBarDuotone, color: AppColors.indigo, size: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Oxirgi 7 kun', style: theme.textTheme.titleMedium),
                                Text('Tugatilgan darslar, daqiqada', style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(gradient: AppGradients.brass, borderRadius: BorderRadius.circular(12)),
                            child: Text(formatMinutes(stats.weekMinutes),
                                style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 13)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      WeekChart(days: data.week),
                    ],
                  ),
                ).entrance(3),
                const SizedBox(height: 28),
                SectionHeader(title: 'Kurslar bo‘yicha', icon: AppIcons.graduationCapDuotone),
                const SizedBox(height: 12),
                if (data.enrolled.isEmpty)
                  Card(
                    child: EmptyView(
                      icon: AppIcons.chartLineUpDuotone,
                      title: 'Progress kurs olgandan keyin ko‘rinadi',
                      message: 'Har bir tugatilgan dars shu yerda hisoblanadi.',
                    ),
                  )
                else
                  for (var i = 0; i < data.enrolled.length; i++) ...[
                    _CourseProgress(course: data.enrolled[i]).entrance(4 + i),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CourseProgress extends StatelessWidget {
  const _CourseProgress({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = course.progress >= 1;
    return Pressable(
      onTap: () => openCourse(context, course.slug),
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(22), boxShadow: AppShadows.soft),
        child: Row(
          children: [
            ProgressRing(
              value: course.progress,
              size: 56,
              stroke: 5.5,
              gradient: done ? const SweepGradient(colors: [Color(0xFF3CCB8E), AppColors.success, Color(0xFF3CCB8E)]) : AppGradients.ring,
              child: done
                  ? Glyph(AppIcons.trophyFill, color: AppColors.brass, size: 22)
                  : Text(percent(course.progress), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  ProgressLine(value: course.progress, height: 6),
                  const SizedBox(height: 6),
                  Text('${course.completedLessonsCount} / ${course.lessonsCount} dars', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Glyph(AppIcons.caretRightBold, size: 16, color: AppColors.haze),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.days, required this.overall});

  final int days;
  final double overall;

  @override
  Widget build(BuildContext context) {
    final message = days == 0
        ? 'Bugun bitta dars tugating — seriya shundan boshlanadi.'
        : days < 7
            ? 'Yaxshi boshlanish! Har kuni ozgina — eng ishonchli yo‘l.'
            : 'Ajoyib intizom. Shu ritmni saqlang!';

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: AuroraBackground(
        stars: 24,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [const Color(0xFFF59E3B).withValues(alpha: 0.35), Colors.transparent]),
                ),
                child: Center(child: FlickerFlame(size: 44, active: days > 0)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CountUp(value: days, style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, height: 1)),
                        const SizedBox(width: 6),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 4),
                          child: Text('kun', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text('ketma-ket o‘qish seriyasi', style: TextStyle(color: AppColors.brassBright, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(message, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.4, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon, required this.color});

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(22), boxShadow: AppShadows.soft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconBadge(icon: icon, color: color, size: 38),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: Theme.of(context).textTheme.titleLarge),
              ),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
