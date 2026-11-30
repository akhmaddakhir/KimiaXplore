import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../models/ai_generated_study_item.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../controllers/lab_controller.dart';
import '../models/simulation_model.dart';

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
          // 1. Header biru atas ala Duolingo Latihan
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
                    // Row judul "Latihan" + maskot di kanan
                    Stack(
                      clipBehavior: Clip.none,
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
                              'Latihan',
                              style: AppTypography.heading1.copyWith(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(width: 76, height: 48),
                          ],
                        ),
                        Positioned(
                          right: 4,
                          bottom: -14,
                          child: SvgPicture.asset(
                            'assets/images/app_mascot.svg',
                            width: 76,
                            height: 76,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Card CTA utama di dalam header biru
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.blue700.withValues(alpha: 0.15),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Asah pemahaman kimiamu',
                            style: AppTypography.heading2.copyWith(
                              color: AppColors.textDark,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppButton.primary(
                            label: 'MULAI +20 XP',
                            height: 46,
                            onPressed: () {
                              if (controller.simulations.isNotEmpty) {
                                controller.onSimulationSelected(
                                  controller.simulations.first,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.xxxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                      badgeCount: '12',
                      icon: Icons.replay_rounded,
                      badgeColor: AppColors.orange,
                      onTap: () => Get.toNamed(AppRoutes.quiz),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Flashcard',
                      badgeCount: '30+',
                      icon: Icons.style_rounded,
                      badgeColor: AppColors.blue500,
                      onTap: () => Get.toNamed(AppRoutes.flashcard),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Kuis Kilat',
                      icon: Icons.bolt_rounded,
                      badgeColor: AppColors.teal,
                      onTap: () => Get.toNamed(AppRoutes.quiz),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PracticeSkillCard(
                      title: 'Reaksi Kimia',
                      icon: Icons.science_rounded,
                      badgeColor: AppColors.green500,
                      onTap: () {
                        if (controller.simulations.isNotEmpty) {
                          controller.onSimulationSelected(
                            controller.simulations.first,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    Row(
                      children: [
                        Text(
                          'RIWAYAT BUATAN AI',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMedium,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Get.back<void>(),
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
                              badgeCount: '${item.itemCount}',
                              icon: item.type == AiStudyType.quiz
                                  ? Icons.quiz_rounded
                                  : Icons.style_rounded,
                              badgeColor: item.type == AiStudyType.quiz
                                  ? AppColors.blue500
                                  : AppColors.teal,
                              onTap: () => controller.openAiStudyItem(item),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        ],
                      );
                    }),
                    const SizedBox(height: AppSpacing.xl),

                    Text(
                      'SIMULASI LAB',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMedium,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Obx(() {
                      if (controller.isLoading.value &&
                          controller.simulations.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.blue500,
                            ),
                          ),
                        );
                      }

                      if (controller.simulations.isEmpty) {
                        return Text(
                          'Belum ada simulasi tersedia.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMedium,
                          ),
                        );
                      }

                      return Column(
                        children: [
                          for (final SimulationModel sim
                              in controller.simulations) ...[
                            _PracticeSkillCard(
                              title: sim.localizedTitle,
                              icon: Icons.biotech_rounded,
                              badgeColor: sim.isAvailable
                                  ? AppColors.blue500
                                  : AppColors.textHint,
                              onTap: () => controller.onSimulationSelected(sim),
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
}

class _PracticeSkillCard extends StatelessWidget {
  final String title;
  final String? badgeCount;
  final IconData icon;
  final Color badgeColor;
  final VoidCallback onTap;

  const _PracticeSkillCard({
    required this.title,
    this.badgeCount,
    required this.icon,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading2.copyWith(
                  color: AppColors.textDark,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: Colors.white, size: 25),
                ),
                if (badgeCount != null && badgeCount!.isNotEmpty)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.red500,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: AppColors.surface,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        badgeCount!,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamily,
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
