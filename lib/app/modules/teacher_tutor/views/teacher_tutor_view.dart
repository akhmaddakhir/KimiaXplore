import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../controllers/teacher_tutor_controller.dart';
import '../models/teacher_lesson_model.dart';
import 'teacher_chapter_view.dart';
import 'teacher_video_detail_view.dart';

class TeacherTutorView extends GetView<TeacherTutorController> {
  const TeacherTutorView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TeacherTutorController>()) {
      Get.put(TeacherTutorController());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // 1. Header biru atas ala Pusat Latihan
          Container(
            width: double.infinity,
            color: AppColors.blue500,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (Navigator.canPop(context)) ...[
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Get.back<void>(),
                            child: const Padding(
                              padding: EdgeInsets.only(right: 10),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ),
                        ],
                        Text(
                          'Guru Tutor',
                          style: AppTypography.heading1.copyWith(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              Get.snackbar(
                                'Try Out',
                                'Fitur Try Out akan segera tersedia!',
                                snackPosition: SnackPosition.BOTTOM,
                                margin: const EdgeInsets.all(16),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Try Out',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.blue500,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppColors.blue500,
                                    size: 15,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Obx(() {
                      if (!controller.showLastWatchedBanner.value) {
                        return const SizedBox.shrink();
                      }
                      final lesson = controller.lastWatchedLesson;
                      final progress = controller.isWatched(lesson.id)
                          ? 0.65
                          : 0.35;
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: _ContinueLearningBanner(
                          lesson: lesson,
                          progress: progress,
                          onTap: () => Get.to(
                            () => TeacherVideoDetailView(lesson: lesson),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // 2. Konten utama: Rekomendasi Materi + Daftar Bab
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.xxxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Rekomendasi Materi
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: Text(
                            'Rekomendasi Video',
                            style: AppTypography.heading2.copyWith(
                              color: AppColors.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            )
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          height: 156,
                          child: Obx(() {
                            final recs = controller.recommendedLessons;
                            if (recs.isEmpty) {
                              return Center(
                                child: Text(
                                  'Materi tidak ditemukan',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textMedium,
                                  ),
                                ),
                              );
                            }
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xl,
                              ),
                              itemCount: recs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppSpacing.md),
                              itemBuilder: (context, index) {
                                final lesson = recs[index];
                                return _RecommendedVideoCard(
                                  lesson: lesson,
                                  onTap: () => Get.to(
                                    () => TeacherVideoDetailView(lesson: lesson),
                                  ),
                                );
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // 2. Daftar Bab
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daftar Bab',
                                style: AppTypography.heading2.copyWith(
                                  color: AppColors.textDark,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {},
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Lihat semua',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: AppColors.textDark,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textDark,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: Obx(() {
                            final mods = controller.filteredModules;
                            return Column(
                              children: [
                                for (int i = 0; i < mods.length; i++) ...[
                                  _ChapterProgressCard(
                                    module: mods[i],
                                    watchedCount: mods[i].lessons
                                        .where((l) => controller.isWatched(l.id))
                                        .length,
                                    onTap: () => Get.to(
                                      () => TeacherChapterView(module: mods[i]),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                ],
                              ],
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
        ),
    );
  }
}

class _RecommendedVideoCard extends StatelessWidget {
  final TeacherLessonModel lesson;
  final VoidCallback onTap;

  const _RecommendedVideoCard({required this.lesson, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 170,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 98,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.blue50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Center(
                    child: SvgPicture.asset(
                      lesson.teacherAvatar,
                      width: 68,
                      height: 68,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textDark.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lesson.duration,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              lesson.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              lesson.teacherName.split(',').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textMedium,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterProgressCard extends StatelessWidget {
  final TeacherChapterModule module;
  final int watchedCount;
  final VoidCallback onTap;

  const _ChapterProgressCard({
    required this.module,
    required this.watchedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final total = module.lessons.length;
    final progress = total > 0 ? watchedCount / total : 0.0;
    final percent = (progress * 100).round();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.blue50,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                            backgroundColor: AppColors.border.withValues(
                              alpha: 0.55,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.blue500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$percent%',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMedium,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMedium,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueLearningBanner extends StatelessWidget {
  const _ContinueLearningBanner({
    required this.lesson,
    required this.progress,
    required this.onTap,
  });

  final TeacherLessonModel lesson;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.blue700.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: AppColors.blue50,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(6),
              child: ClipOval(
                child: SvgPicture.asset(
                  lesson.teacherAvatar,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Terakhir ditonton',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMedium,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lesson.title,
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 7,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.blue50,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: clampedProgress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.blue500,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.play_circle_fill_rounded,
              color: AppColors.blue500,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}
