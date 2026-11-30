import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_detail_header.dart';
import '../controllers/teacher_tutor_controller.dart';
import '../models/teacher_lesson_model.dart';
import 'teacher_video_detail_view.dart';

class TeacherChapterView extends StatelessWidget {
  final TeacherChapterModule module;

  const TeacherChapterView({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TeacherTutorController>();
    final lessons = module.lessons;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppDetailHeader(
              title: module.title,
              subtitle: '${module.babLabel} • ${module.teacherName}',
            ),

          // Daftar isi bab dengan garis timeline di kiri & selang-seling Video + Kuis
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              itemCount: lessons.length * 2,
              itemBuilder: (context, index) {
                final lessonIndex = index ~/ 2;
                final isQuizRow = index.isOdd;
                final lesson = lessons[lessonIndex];
                final isFirst = index == 0;
                final isLast = index == (lessons.length * 2) - 1;

                return Obx(() {
                  final watched = controller.isWatched(lesson.id);
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Kolom timeline vertikal di kiri
                        SizedBox(
                          width: 28,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: isFirst ? 36 : 0,
                                bottom: isLast ? 36 : 0,
                                child: Container(
                                  width: 3,
                                  color: AppColors.blue100,
                                ),
                              ),
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: watched
                                      ? AppColors.blue500
                                      : AppColors.blue300,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.background,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        // Card Video atau Card Kuis
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: isQuizRow
                                ? _TimelineQuizCard(
                                    quizNumber: lessonIndex + 1,
                                    lesson: lesson,
                                    isUnlocked: watched,
                                    onTap: () {},
                                  )
                                : _TimelineVideoCard(
                                    lesson: lesson,
                                    isWatched: watched,
                                    onTap: () => Get.to(
                                      () => TeacherVideoDetailView(
                                        lesson: lesson,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                });
              },
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _TimelineVideoCard extends StatelessWidget {
  final TeacherLessonModel lesson;
  final bool isWatched;
  final VoidCallback onTap;

  const _TimelineVideoCard({
    required this.lesson,
    required this.isWatched,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail Video dengan ikon play & durasi di kanan bawah
            Container(
              width: 110,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.blue50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textDark.withValues(alpha: 0.45),
                  width: 1.2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Center(
                    child: SvgPicture.asset(
                      lesson.teacherAvatar,
                      width: 48,
                      height: 48,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.blue500,
                        size: 20,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textDark.withValues(alpha: 0.85),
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
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lesson.teacherName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMedium,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              isWatched
                  ? Icons.check_circle_rounded
                  : Icons.play_circle_outline_rounded,
              color: isWatched ? AppColors.green500 : AppColors.blue500,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineQuizCard extends StatelessWidget {
  final int quizNumber;
  final TeacherLessonModel lesson;
  final bool isUnlocked;
  final VoidCallback onTap;

  const _TimelineQuizCard({
    required this.quizNumber,
    required this.lesson,
    required this.isUnlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isUnlocked ? AppColors.yellow100 : AppColors.yellow50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.lightOrange.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                isUnlocked ? Icons.quiz_rounded : Icons.lock_rounded,
                color: AppColors.textDark,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Kuis $quizNumber ${lesson.category}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.blue500,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
