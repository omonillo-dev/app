import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'app_icons.dart';
import 'common.dart';
import 'fx.dart';

/// Rounded-square course thumbnail: the course image, or a blue book mark.
class CourseThumb extends StatelessWidget {
  const CourseThumb({super.key, required this.course, this.size = 42});

  final Course course;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: SizedBox.square(dimension: size, child: NetImage(course.imageUrl)),
    );
  }
}

/// A course the student is taking: thumbnail, title, lessons done and a thin
/// progress bar.
class LearningCard extends StatelessWidget {
  const LearningCard({super.key, required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CourseThumb(course: course, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.text, fontSize: 16.5, fontWeight: FontWeight.w600, letterSpacing: -0.35, height: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  '${course.completedLessonsCount} / ${course.lessonsCount} dars · ${percent(course.progress)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
                ),
                const SizedBox(height: 9),
                GradientProgress(value: course.progress, height: 5),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Glyph(AppIcons.caretRightBold, size: 14, color: AppColors.textFaint),
        ],
      ),
    );
  }
}

/// Card for the two-column catalogue grid: image on top, title and meta below.
class CourseGridCard extends StatelessWidget {
  const CourseGridCard({super.key, required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 108, width: double.infinity, child: NetImage(course.imageUrl)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w600, height: 1.22, letterSpacing: -0.3),
                    ),
                    const Spacer(),
                    if (course.isEnrolled)
                      GradientProgress(value: course.progress, height: 4)
                    else
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${course.lessonsCount} dars',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                          ),
                          Text(
                            formatMoney(course.price, course.currency),
                            style: const TextStyle(color: AppColors.accent, fontSize: 13.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wide image card for horizontal carousels.
class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course, required this.onTap, this.width = 250});

  final Course course;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tag = course.language?.name ?? course.profession?.name;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 140,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(course.imageUrl),
                  if (tag != null)
                    Positioned(left: 12, top: 12, right: 60, child: Align(alignment: Alignment.centerLeft, child: GlassPill(label: tag))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.text, fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.25),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${course.lessonsCount} dars · ${course.levelLabel}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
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

/// Row tile for course lists: image, title, path and progress or price.
class CourseTile extends StatelessWidget {
  const CourseTile({super.key, required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 72, height: 72, child: NetImage(course.imageUrl)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (course.pathLabel.isNotEmpty)
                  Text(
                    course.pathLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                const SizedBox(height: 3),
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w600, height: 1.25),
                ),
                const SizedBox(height: 10),
                if (course.isEnrolled)
                  Row(
                    children: [
                      Expanded(child: GradientProgress(value: course.progress, height: 5)),
                      const SizedBox(width: 10),
                      Text(percent(course.progress), style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  )
                else
                  Row(
                    children: [
                      Glyph(AppIcons.videoCameraDuotone, size: 15, color: AppColors.textMuted),
                      const SizedBox(width: 5),
                      Text('${course.lessonsCount} dars', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                      const Spacer(),
                      Text(
                        formatMoney(course.price, course.currency),
                        style: const TextStyle(color: AppColors.accent, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
