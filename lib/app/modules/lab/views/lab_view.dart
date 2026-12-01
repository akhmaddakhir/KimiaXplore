import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../models/ai_generated_study_item.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_main_header.dart';
import '../../main/controllers/main_controller.dart';
import '../controllers/lab_controller.dart';

class LabView extends GetView<LabController> {
  const LabView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<LabController>()) {
      Get.put(LabController());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // 1. AppBar ala Home tanpa isi di bagian kanan
          const SafeArea(
            bottom: false,
            child: AppMainHeader(title: 'Latihan'),
          ),

          // 2. Daftar Latihan Keahlian & Simulasi Lab
          Expanded(
            child: RefreshIndicator(
              color: AppColors.blue500,
              onRefresh: () async {
                await Future.wait([
                  controller.loadSimulations(),
                  controller.loadAiStudyHistory(),
                ]);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xxxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card CTA utama (bersih & selaras dengan Home)
                    Obx(() {
                      final firstSim = controller.simulations.isNotEmpty
                          ? controller.simulations.first
                          : null;
                      final cardTitle = firstSim?.title ?? 'Tabel Periodik';

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.blue50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.blue100,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                            border: Border.all(
                                              color: AppColors.blue100,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            'Latihan Harian',
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.blue700,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          cardTitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.heading2
                                              .copyWith(
                                                color: AppColors.textDark,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.bolt_rounded,
                                              color: AppColors.blue500,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '5 menit',
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                    color: AppColors.textMedium,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                SvgPicture.asset(
                                  'assets/images/app_mascot.svg',
                                  width: 76,
                                  height: 76,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                            AppButton.primary(
                              label: 'Mulai Latihan',
                              height: 46,
                              onPressed: () {
                                if (firstSim != null) {
                                  controller.onSimulationSelected(firstSim);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'LATIHAN KEAHLIAN',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMedium,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Kesalahan',
                      iconAsset: 'assets/icons/practice_mistakes_icon.svg',
                      onTap: () => Get.toNamed(AppRoutes.quiz),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Flashcard',
                      iconAsset: 'assets/icons/practice_flashcard_icon.svg',
                      onTap: () => Get.toNamed(AppRoutes.flashcard),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    Text(
                      'KOLEKSI',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMedium,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Cerita',
                      iconAsset: 'assets/icons/practice_story_icon.svg',
                      onTap: () => _showCeritaPickerSheet(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Kuis Kilat',
                      iconAsset: 'assets/icons/practice_quickquiz_icon.svg',
                      onTap: () => Get.toNamed(AppRoutes.quiz),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    Row(
                      children: [
                        Text(
                          'BUATAN AI',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMedium,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            if (Get.isRegistered<MainController>()) {
                              Get.find<MainController>().changeTab(2);
                            } else {
                              Get.back<void>();
                            }
                          },
                          child: Text(
                            'Buat di AI Tutor',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.blue500,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(() {
                      final items = controller.aiStudyHistory;
                      if (items.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Belum ada kuis atau flashcard dari AI Tutor. Buat lewat tab AI Tutor untuk menyimpannya di sini.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMedium,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: [
                          for (final item in items) ...[
                            _PracticeSkillCard(
                              title: item.title,
                              iconAsset: item.type == AiStudyType.quiz
                                  ? 'assets/icons/practice_aiquiz_icon.svg'
                                  : 'assets/icons/practice_flashcard_icon.svg',
                              onTap: () => controller.openAiStudyItem(item),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCeritaPickerSheet(BuildContext context) {
    const stories = [
      (
        title: 'Petualangan Atom & Elektron',
        subtitle: 'Mengenal partikel penyusun materi lewat kisah laboratorium',
        topicId: 'atom-dan-molekul',
      ),
      (
        title: 'Misteri Ikatan Kimia',
        subtitle: 'Bagaimana atom saling berbagi dan melepas elektron',
        topicId: 'ikatan-kimia',
      ),
      (
        title: 'Reaksi di Dapur & Alam',
        subtitle: 'Asam, basa, dan reaksi kimia dalam kehidupan sehari-hari',
        topicId: 'asam-basa',
      ),
    ];

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Pilih Cerita Kimia',
                style: AppTypography.heading2.copyWith(
                  color: AppColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final story in stories) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Get.back<void>();
                      Get.toNamed(AppRoutes.material, arguments: story.topicId);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/practice_story_icon.svg',
                            width: 38,
                            height: 38,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.title,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textDark,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  story.subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textMedium,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeSkillCard extends StatelessWidget {
  final String title;
  final String iconAsset;
  final VoidCallback onTap;

  const _PracticeSkillCard({
    required this.title,
    required this.iconAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 70,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 22,
                  right: 100,
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: -14,
              child: SvgPicture.asset(
                iconAsset,
                width: 70,
                height: 70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
