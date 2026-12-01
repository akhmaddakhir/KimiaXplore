import 'package:get/get.dart';

import '../../../services/achievement_service.dart';
import '../models/achievement_model.dart';

class AchievementController extends GetxController {
  final AchievementService _achievementService = AchievementService();

  final isLoading = false.obs;
  final personalRecords = <PersonalRecordModel>[].obs;
  final achievements = <AchievementModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAchievements();
  }

  Future<void> loadAchievements() async {
    isLoading.value = true;
    try {
      final result = await _achievementService.loadUserAchievements();
      achievements.assignAll(result.achievements);
      personalRecords.assignAll(result.personalRecords);
    } finally {
      isLoading.value = false;
    }
  }
}
