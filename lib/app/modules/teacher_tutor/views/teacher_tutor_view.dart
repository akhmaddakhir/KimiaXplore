import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_detail_header.dart';
import '../controllers/teacher_tutor_controller.dart';
import '../models/teacher_lesson_model.dart';
import 'teacher_bank_soal_view.dart';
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
      body: SafeArea(
        child: Column(
          children: [
                const AppDetailHeader(title: 'Guru Tutor'),
                // Search bar full width + Card Bank Soal ala UnitBanner di Home
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xs,
                    AppSpacing.xl,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.textMedium,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: controller.updateSearch,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textDark,
                                  fontSize: 13.5,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Cari materi belajar',
                                  hintStyle: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textHint,
                                    fontSize: 13.5,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppButton.primary(
                          label: 'Bank Soal',
                          width: 152,
                          height: 44,
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: () => Get.to(
                            () => const TeacherBankSoalView(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten utama: Rekomendasi Materi + Daftar Bab
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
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
                            'Rekomendasi Materi',
                            style: AppTypography.heading2.copyWith(
                              color: AppColors.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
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
                          child: Text(
                            'Daftar Bab',
                            style: AppTypography.heading2.copyWith(
                              color: AppColors.textDark,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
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
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textDark.withValues(alpha: 0.78),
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
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.textDark.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lesson.teacherName.split(',').first,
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
              child: Icon(module.icon, color: AppColors.blue500, size: 28),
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
