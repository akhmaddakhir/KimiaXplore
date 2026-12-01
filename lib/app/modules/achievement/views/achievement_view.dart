import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_main_header.dart';
import '../../../widgets/app_streak_chip.dart';
import '../controllers/achievement_controller.dart';
import '../widgets/achievement_badge_card.dart';
import 'achievement_detail_view.dart';

class AchievementView extends GetView<AchievementController> {
  const AchievementView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<AchievementController>()) {
      Get.put(AchievementController());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppMainHeader(
              title: 'Achievement',
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
              actions: [AppStreakChip()],
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.blue500,
                onRefresh: controller.loadAchievements,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    top: AppSpacing.sm,
                    bottom: AppSpacing.xxxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: Text(
                          'Rekor Pribadi',
                          style: AppTypography.heading2.copyWith(
                            color: AppColors.textDark,
                            fontSize: 19,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Obx(() {
                          if (controller.isLoading.value &&
                              controller.achievements.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 48),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.blue500,
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.achievements.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: AppSpacing.sm,
                              mainAxisSpacing: AppSpacing.xs,
                              mainAxisExtent: 180,
                            ),
                            itemBuilder: (context, index) {
                              final item = controller.achievements[index];
                              return AchievementBadgeCard(
                                achievement: item,
                                onTap: () => Get.to(
                                  () => AchievementDetailView(achievement: item),
                                ),
                              );
                            },
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
