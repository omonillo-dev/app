import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Minutes learned on each of the last seven days. Bars grow in one by one.
class WeekChart extends StatelessWidget {
  const WeekChart({super.key, required this.days, this.height = 160});

  final List<DayActivity> days;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = days.fold<int>(0, (max, day) => day.minutes > max ? day.minutes : max);
    final today = DateUtils.dateOnly(DateTime.now());

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: _Bar(
                day: days[i],
                index: i,
                isToday: DateUtils.isSameDay(days[i].date, today),
                factor: maxMinutes == 0 ? 0.05 : (days[i].minutes / maxMinutes).clamp(0.05, 1.0),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.day, required this.index, required this.isToday, required this.factor});

  final DayActivity day;
  final int index;
  final bool isToday;
  final double factor;

  @override
  Widget build(BuildContext context) {
    final active = day.minutes > 0;
    final gradient = isToday
        ? AppGradients.brass
        : active
            ? const LinearGradient(colors: [AppColors.indigo, AppColors.navy], begin: Alignment.topCenter, end: Alignment.bottomCenter)
            : null;

    return Semantics(
      label: '${weekdayShort[day.date.weekday - 1]}: ${day.minutes} daqiqa',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 700 + index * 90),
        curve: Curves.easeOutBack,
        builder: (context, t, _) => Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Opacity(
              opacity: t.clamp(0, 1),
              child: Text(
                active ? '${day.minutes}' : '',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isToday ? AppColors.brassDeep : AppColors.mist),
              ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: FractionallySizedBox(
                heightFactor: (factor * t).clamp(0.02, 1.0),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: gradient == null ? AppColors.tint : null,
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isToday && active ? AppShadows.glow(AppColors.brass, alpha: 0.35) : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: isToday ? AppColors.violet : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                weekdayShort[day.date.weekday - 1],
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                  color: isToday ? Colors.white : AppColors.mist,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
