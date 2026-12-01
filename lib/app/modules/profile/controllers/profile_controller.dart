import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../services/achievement_service.dart';
import '../../../services/content_service.dart';
import '../../../services/learning_progress_service.dart';
import '../../../theme/app_colors.dart';
import '../../home/models/topic_model.dart';
import '../models/profile_activity_model.dart';

enum UserTier { free, atom, catalyst, quantum }

class ProfileController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  final LearningProgressService _progressService = LearningProgressService();
  final ContentService _contentService = ContentService();
  final AchievementService _achievementService = AchievementService();

  final userName = 'Xplorer'.obs;
  final userEmail = ''.obs;
  final avatarUrl = RxnString();

  final selectedAvatarAsset = 'assets/images/profile_avatar_scientist.svg'.obs;
  final selectedAvatarBg = AppColors.avatarBackgrounds[1].obs;

  static const List<({String label, String asset})> avatarOptions = [
    (label: 'Profesor', asset: 'assets/images/profile_avatar_scientist.svg'),
    (label: 'Guru Kimia', asset: 'assets/images/profile_avatar_teacher.svg'),
    (label: 'Mas Mas', asset: 'assets/images/profile_avatar_man.svg'),
    (label: 'Mbak Mbak', asset: 'assets/images/profile_avatar_woman.svg'),
    (label: 'Suhu Kimia', asset: 'assets/images/profile_avatar_grandpa.svg'),
  ];

  void updateAvatarAppearance({
    required String assetPath,
    required Color backgroundColor,
  }) {
    selectedAvatarAsset.value = assetPath;
    selectedAvatarBg.value = backgroundColor;
  }

  final usernameController = TextEditingController();
  final emailController = TextEditingController();

  final isSavingProfile = false.obs;
  final isLoadingProfile = false.obs;

  final userTier = UserTier.free.obs;

  final completedTopics = 0.obs;
  final totalBadges = 0.obs;
  final streakCount = 0.obs;
  final quizAccuracy = 0.obs;
  final selectedChartPeriod = 'week'.obs;

  final _rawProgress = <Map<String, dynamic>>[].obs;
  final activities = <ProfileActivityModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    loadUser();
    loadUserProfileFromDb();
    loadProfileProgress();
  }

  Future<void> loadUserProfileFromDb() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _supabase
          .from('user')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (doc != null) {
        final dbName = doc['name']?.toString().trim();
        if (dbName != null && dbName.isNotEmpty) {
          userName.value = dbName;
          usernameController.text = dbName;
        }

        final dbStreak = doc['current_streak'];
        if (dbStreak is int) {
          streakCount.value = dbStreak;
        } else if (dbStreak != null) {
          streakCount.value = int.tryParse(dbStreak.toString()) ?? 0;
        }

        final status = doc['status']?.toString();
        final tier = doc['subscription_tier']?.toString().toLowerCase() ?? '';

        if (status == 'premium' || tier.isNotEmpty) {
          if (tier.contains('quantum')) {
            userTier.value = UserTier.quantum;
          } else if (tier.contains('catalyst')) {
            userTier.value = UserTier.catalyst;
          } else {
            userTier.value = UserTier.atom;
          }
        } else {
          userTier.value = UserTier.free;
        }
      }
    } catch (e) {
      debugPrint('Error loading user profile from db: $e');
    }
  }

  void loadUser() {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      userName.value = 'Xplorer';
      userEmail.value = '';
      avatarUrl.value = null;

      usernameController.text = 'Xplorer';
      emailController.text = '';

      return;
    }

    userEmail.value = user.email ?? '';

    final metadata = user.userMetadata ?? {};

    final fullName = metadata['full_name']?.toString().trim();
    final name = metadata['name']?.toString().trim();

    final preferredName = fullName?.isNotEmpty == true
        ? fullName
        : name?.isNotEmpty == true
        ? name
        : null;

    if (preferredName != null) {
      userName.value = preferredName;
    } else if (user.email != null && user.email!.contains('@')) {
      userName.value = user.email!.split('@').first;
    } else {
      userName.value = 'Xplorer';
    }

    usernameController.text = userName.value;
    emailController.text = userEmail.value;

    final googleAvatar = metadata['avatar_url']?.toString().trim();
    final picture = metadata['picture']?.toString().trim();

    if (googleAvatar?.isNotEmpty == true) {
      avatarUrl.value = googleAvatar;
    } else if (picture?.isNotEmpty == true) {
      avatarUrl.value = picture;
    } else {
      avatarUrl.value = null;
    }
  }

  Future<void> loadProfileProgress() async {
    if (isLoadingProfile.value) {
      return;
    }

    try {
      isLoadingProfile.value = true;

      final progress = await _progressService.getUserProgress();
      final topics = await _contentService.getTopics();

      _rawProgress.assignAll(progress);
      _calculateQuizAccuracy(progress);
      await _calculateCompletedTopics(progress, topics);
      await _buildActivities(progress, topics);

      final achievementResult =
          await _achievementService.loadUserAchievements();
      totalBadges.value = achievementResult.unlockedCount;
    } catch (_) {
      _rawProgress.clear();
      quizAccuracy.value = 0;
      completedTopics.value = 0;
      activities.clear();
      totalBadges.value = 0;
    } finally {
      isLoadingProfile.value = false;
    }
  }

  Future<void> _calculateCompletedTopics(
    List<Map<String, dynamic>> progress,
    List<TopicModel> topics,
  ) async {
    var totalCompleted = 0;

    for (final topic in topics) {
      final topicProgress = progress.where((item) {
        return item['topic_id'] == topic.id;
      }).toList();

      final lessons = await _contentService.getLessonsByTopic(topic.id);

      final completedMaterialIds = topicProgress
          .where((item) {
            return item['activity_type'] == 'material' &&
                item['is_completed'] == true;
          })
          .map((item) {
            return item['activity_id']?.toString() ?? '';
          })
          .toSet();

      final allMaterialsCompleted =
          lessons.isNotEmpty &&
          lessons.every((lesson) {
            return completedMaterialIds.contains(lesson.id);
          });

      final quizCompleted = topicProgress.any((item) {
        return item['activity_type'] == 'quiz' &&
            item['is_completed'] == true;
      });

      final flashcardCompleted = topicProgress.any((item) {
        return item['activity_type'] == 'flashcard' &&
            item['is_completed'] == true;
      });

      if (allMaterialsCompleted && quizCompleted && flashcardCompleted) {
        totalCompleted++;
      }
    }

    completedTopics.value = totalCompleted;
  }

  void _calculateQuizAccuracy(List<Map<String, dynamic>> progress) {
    final quizScores = progress
        .where((item) => item['activity_type'] == 'quiz' && item['score'] != null)
        .map((item) => _toInt(item['score']))
        .toList();

    if (quizScores.isEmpty) {
      quizAccuracy.value = 0;
      return;
    }

    final total = quizScores.fold<int>(0, (sum, s) => sum + s);
    quizAccuracy.value = (total / quizScores.length).round().clamp(0, 100);
  }

  void setChartPeriod(String period) {
    selectedChartPeriod.value = period;
  }

  String get chartSubtitle {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    const fullMonths = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];

    switch (selectedChartPeriod.value) {
      case 'month':
        return '${fullMonths[now.month - 1]} ${now.year}';
      case 'year':
        return '${now.year}';
      case 'week':
      default:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return '${start.day} ${months[start.month - 1]} – ${end.day} ${months[end.month - 1]}';
    }
  }

  List<({String label, int value})> get chartBars {
    final now = DateTime.now();
    final completedDates = <DateTime>[];

    for (final item in _rawProgress) {
      if (item['is_completed'] != true) continue;
      final rawDate = item['completed_at'] ?? item['updated_at'];
      if (rawDate == null) continue;
      final parsed = DateTime.tryParse(rawDate.toString())?.toLocal();
      if (parsed != null) {
        completedDates.add(parsed);
      }
    }

    switch (selectedChartPeriod.value) {
      case 'month':
        final counts = [0, 0, 0, 0];
        for (final dt in completedDates) {
          if (dt.year == now.year && dt.month == now.month) {
            final weekIdx = ((dt.day - 1) ~/ 7).clamp(0, 3);
            counts[weekIdx]++;
          }
        }
        return [
          (label: 'M1', value: counts[0]),
          (label: 'M2', value: counts[1]),
          (label: 'M3', value: counts[2]),
          (label: 'M4', value: counts[3]),
        ];
      case 'year':
        const labels = ['J-F', 'M-A', 'M-J', 'J-A', 'S-O', 'N-D'];
        final counts = List<int>.filled(6, 0);
        for (final dt in completedDates) {
          if (dt.year == now.year) {
            counts[(dt.month - 1) ~/ 2]++;
          }
        }
        return List.generate(
          6,
          (i) => (label: labels[i], value: counts[i]),
        );
      case 'week':
      default:
        const dayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        final monday = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday - 1));
        final sundayEnd = monday.add(const Duration(days: 7));
        final counts = List<int>.filled(7, 0);

        for (final dt in completedDates) {
          if (!dt.isBefore(monday) && dt.isBefore(sundayEnd)) {
            counts[dt.weekday - 1]++;
          }
        }
        return List.generate(
          7,
          (i) => (label: dayLabels[i], value: counts[i]),
        );
    }
  }

  Future<void> _buildActivities(
    List<Map<String, dynamic>> progress,
    List<TopicModel> topics,
  ) async {
    final result = <ProfileActivityModel>[];

    for (final item in progress.take(5)) {
      final topicId = item['topic_id']?.toString() ?? '';

      final topic = topics.firstWhereOrNull(
        (t) => t.id == topicId,
      );

      final topicTitle = topic?.title ?? topicId;
      final activityType = item['activity_type']?.toString() ?? '';
      final activityId = item['activity_id']?.toString() ?? '';

      result.add(
        ProfileActivityModel(
          id: item['id']?.toString() ?? activityId,
          topicId: topicId,
          topicTitle: topicTitle,
          activityType: activityType,
          activityTitle: _getActivityTitle(
            topicId: topicId,
            activityType: activityType,
            activityId: activityId,
          ),
          isCompleted: item['is_completed'] == true,
          progress: _toInt(item['progress']),
          total: _toInt(item['total']),
          score: item['score'] == null ? null : _toInt(item['score']),
          lastOpenedAt: DateTime.tryParse(
            item['last_opened_at']?.toString() ?? '',
          )?.toLocal(),
        ),
      );
    }

    activities.assignAll(result);
  }

  String _getActivityTitle({
    required String topicId,
    required String activityType,
    required String activityId,
  }) {
    switch (activityType) {
      case 'material':
        return 'Materi Pembelajaran';

      case 'quiz':
        return 'Kuis Pemahaman';

      case 'flashcard':
        return 'Flashcard Hafalan';

      case 'simulation':
        return 'Simulasi Laboratorium';

      default:
        return 'Aktivitas';
    }
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> updateUsername() async {
    if (isSavingProfile.value) {
      return;
    }

    final username = usernameController.text.trim();

    if (username.isEmpty) {
      Get.snackbar(
        'profile_username_empty_title'.tr,
        'profile_username_empty_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      return;
    }

    if (username.length < 3) {
      Get.snackbar(
        'profile_username_short_title'.tr,
        'profile_username_short_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      return;
    }

    if (username == userName.value) {
      Get.snackbar(
        'profile_no_changes_title'.tr,
        'profile_no_changes_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      return;
    }

    try {
      isSavingProfile.value = true;

      final response = await _supabase.auth.updateUser(
        UserAttributes(data: {'full_name': username, 'name': username}),
      );

      if (response.user == null) {
        throw Exception();
      }

      await _supabase.from('user').upsert({
        'id': response.user!.id,
        'email': response.user!.email,
        'name': username,
        'updated_at': DateTime.now().toIso8601String(),
      });

      userName.value = username;
      usernameController.text = username;

      Get.snackbar(
        'profile_update_success_title'.tr,
        'profile_update_success_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (_) {
      Get.snackbar(
        'profile_update_failed_title'.tr,
        'profile_update_failed_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSavingProfile.value = false;
    }
  }

  String get userInitial {
    final name = userName.value.trim();

    if (name.isEmpty) {
      return 'X';
    }

    return name[0].toUpperCase();
  }

  String get roleName {
    switch (userTier.value) {
      case UserTier.atom:
        return 'Atom Xplorer';
      case UserTier.catalyst:
        return 'Catalyst Xplorer';
      case UserTier.quantum:
        return 'Quantum Xplorer';
      case UserTier.free:
        return 'Xplorer';
    }
  }

  Color get roleTextColor {
    switch (userTier.value) {
      case UserTier.quantum:
        return AppColors.darkOrange;
      case UserTier.catalyst:
        return AppColors.blue700;
      case UserTier.atom:
        return AppColors.darkTeal;
      case UserTier.free:
        return AppColors.textMedium;
    }
  }

  void setTier(UserTier tier) {
    userTier.value = tier;
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();

    super.onClose();
  }
}
