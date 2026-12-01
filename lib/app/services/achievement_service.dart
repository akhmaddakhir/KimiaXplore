import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../modules/achievement/models/achievement_model.dart';
import '../theme/app_colors.dart';
import 'learning_progress_service.dart';

class AchievementFetchResult {
  final List<AchievementModel> achievements;
  final List<PersonalRecordModel> personalRecords;
  final int unlockedCount;

  const AchievementFetchResult({
    required this.achievements,
    required this.personalRecords,
    required this.unlockedCount,
  });
}

class _BadgeSpec {
  final String key;
  final String title;
  final String description;
  final String lockedDescription;
  final String imageAsset;
  final Color accentColor;
  final Color softColor;
  final List<int> milestones;

  const _BadgeSpec({
    required this.key,
    required this.title,
    required this.description,
    required this.lockedDescription,
    required this.imageAsset,
    required this.accentColor,
    required this.softColor,
    required this.milestones,
  });
}

class AchievementService {
  final SupabaseClient _client = Supabase.instance.client;
  final LearningProgressService _progressService = LearningProgressService();

  static const List<_BadgeSpec> _defaultSpecs = [
    _BadgeSpec(
      key: 'api_semangat',
      title: 'Api Semangat',
      description:
          'Kamu meraih pencapaian Api Semangat karena berhasil menjaga streak belajarmu terus menyala!',
      lockedDescription:
          'Mulai belajar setiap hari untuk menyalakan streak dan membuka Api Semangat!',
      imageAsset: 'assets/images/badge_api_semangat.svg',
      accentColor: AppColors.red500,
      softColor: AppColors.red50,
      milestones: [1, 3, 7, 14, 30, 60, 100],
    ),
    _BadgeSpec(
      key: 'burung_pagi',
      title: 'Burung Pagi',
      description:
          'Kamu meraih pencapaian Burung Pagi karena rutin belajar kimia sebelum jam 8 pagi!',
      lockedDescription:
          'Selesaikan aktivitas belajar sebelum pukul 08:00 pagi untuk membuka Burung Pagi!',
      imageAsset: 'assets/images/badge_burung_pagi.svg',
      accentColor: AppColors.red500,
      softColor: AppColors.red50,
      milestones: [1, 3, 5, 10, 15, 25, 40, 60, 80, 100],
    ),
    _BadgeSpec(
      key: 'hattrick_sempurna',
      title: 'Hattrick Sempurna',
      description:
          'Kamu meraih pencapaian Hattrick Sempurna karena berhasil meraih nilai 100 di kuis!',
      lockedDescription:
          'Raih skor 100% pada kuis kimia untuk membuka pencapaian Hattrick Sempurna!',
      imageAsset: 'assets/images/badge_hattrick_sempurna.svg',
      accentColor: AppColors.green500,
      softColor: AppColors.green50,
      milestones: [1, 3, 5, 10, 20],
    ),
    _BadgeSpec(
      key: 'ingatan_baja',
      title: 'Ingatan Baja',
      description:
          'Kamu meraih pencapaian Ingatan Baja karena berhasil menghafal berbagai kartu flashcard!',
      lockedDescription:
          'Selesaikan latihan flashcard untuk membuka pencapaian Ingatan Baja!',
      imageAsset: 'assets/images/badge_ingatan_baja.svg',
      accentColor: AppColors.teal,
      softColor: AppColors.blue50,
      milestones: [1, 3, 5, 10, 15, 25, 40, 60, 80, 100],
    ),
    _BadgeSpec(
      key: 'jago_kuis',
      title: 'Jago Kuis',
      description:
          'Kamu meraih pencapaian Jago Kuis karena berhasil menyelesaikan berbagai kuis kimia!',
      lockedDescription:
          'Selesaikan kuis kimia pertamamu untuk membuka pencapaian Jago Kuis!',
      imageAsset: 'assets/images/badge_jago_kuis.svg',
      accentColor: AppColors.green500,
      softColor: AppColors.green50,
      milestones: [1, 3, 5, 10, 15, 25, 40, 60, 80, 100],
    ),
    _BadgeSpec(
      key: 'otot_otak',
      title: 'Otot Otak',
      description:
          'Kamu meraih pencapaian Otot Otak karena rajin menyelesaikan latihan dan materi kimia!',
      lockedDescription:
          'Selesaikan materi atau latihan soal untuk membuka pencapaian Otot Otak!',
      imageAsset: 'assets/images/badge_otot_otak.svg',
      accentColor: AppColors.yellow700,
      softColor: AppColors.yellow50,
      milestones: [1, 5, 10, 20, 35, 50, 75, 100, 150, 200],
    ),
    _BadgeSpec(
      key: 'penakluk_bab',
      title: 'Penakluk Bab',
      description:
          'Kamu meraih pencapaian Penakluk Bab karena berhasil menguasai materi dalam bab!',
      lockedDescription:
          'Selesaikan materi dan kuis dalam suatu bab untuk membuka Penakluk Bab!',
      imageAsset: 'assets/images/badge_penakluk_bab.svg',
      accentColor: AppColors.blue500,
      softColor: AppColors.blue50,
      milestones: [1, 2, 3, 4, 5, 6],
    ),
    _BadgeSpec(
      key: 'penjaga_malam',
      title: 'Penjaga Malam',
      description:
          'Kamu meraih pencapaian Penjaga Malam karena tetap semangat belajar kimia lewat jam 10 malam!',
      lockedDescription:
          'Selesaikan aktivitas belajar lewat pukul 22:00 malam untuk membuka Penjaga Malam!',
      imageAsset: 'assets/images/badge_penjaga_malam.svg',
      accentColor: AppColors.red500,
      softColor: AppColors.red50,
      milestones: [1, 3, 5, 10, 15, 25, 40, 60, 80, 100],
    ),
    _BadgeSpec(
      key: 'si_peracik',
      title: 'Si Peracik',
      description:
          'Kamu meraih pencapaian Si Peracik karena berhasil mencoba simulasi eksperimen di laboratorium virtual!',
      lockedDescription:
          'Coba simulasi eksperimen di laboratorium virtual untuk membuka pencapaian Si Peracik!',
      imageAsset: 'assets/images/badge_si_peracik.svg',
      accentColor: AppColors.orange,
      softColor: AppColors.yellow50,
      milestones: [1, 2, 3, 5, 10],
    ),
  ];

  Future<AchievementFetchResult> loadUserAchievements() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return _buildFallbackResult();
    }

    try {
      final results = await Future.wait([
        _progressService.getUserProgress(),
        _fetchUserStreak(user.id),
        _fetchRemoteAchievementCatalog(),
        _fetchRemoteUserAchievements(user.id),
      ]);

      final progressRows = results[0] as List<Map<String, dynamic>>;
      final streakData = results[1] as ({int current, int longest, String? date});
      final remoteCatalog = results[2] as List<Map<String, dynamic>>;
      final remoteUserRows = results[3] as List<Map<String, dynamic>>;

      final metrics = _computeMetrics(progressRows, streakData);
      final userRowByAchievementId = <String, Map<String, dynamic>>{};
      for (final row in remoteUserRows) {
        final aid = row['achievement_id']?.toString();
        if (aid != null && aid.isNotEmpty) {
          userRowByAchievementId[aid] = row;
        }
      }

      final remoteByTitle = <String, Map<String, dynamic>>{};
      for (final row in remoteCatalog) {
        final t = (row['title']?.toString() ?? '').trim().toLowerCase();
        if (t.isNotEmpty) {
          remoteByTitle[t] = row;
        }
      }

      final badgeModels = <AchievementModel>[];
      final upserts = <Map<String, dynamic>>[];

      for (final spec in _defaultSpecs) {
        final remoteDef = remoteByTitle[spec.title.toLowerCase()];
        final remoteId = remoteDef?['id']?.toString();
        final totalTiers = (remoteDef?['total_tiers'] as num?)?.toInt() ??
            spec.milestones.length;
        final rawProgress = metrics.progressByKey[spec.key] ?? 0;

        final calculatedTier = _tierForProgress(
          rawProgress,
          spec.milestones,
          maxTiers: totalTiers,
        );

        final remoteUserRow =
            remoteId != null ? userRowByAchievementId[remoteId] : null;
        final remoteTier = (remoteUserRow?['current_tier'] as num?)?.toInt() ?? 0;
        final finalTier =
            calculatedTier > remoteTier ? calculatedTier : remoteTier;
        final unlocked = finalTier > 0;

        String? unlockedDate;
        final rawEarned = remoteUserRow?['earned_at']?.toString();
        if (rawEarned != null && rawEarned.isNotEmpty) {
          unlockedDate = _formatShortDate(DateTime.tryParse(rawEarned));
        } else if (unlocked) {
          unlockedDate = _formatShortDate(metrics.latestActivityAt);
        }

        if (remoteId != null &&
            (remoteUserRow == null ||
                finalTier != remoteTier ||
                rawProgress !=
                    ((remoteUserRow['current_progress'] as num?)?.toInt() ??
                        0))) {
          upserts.add({
            'user_id': user.id,
            'achievement_id': remoteId,
            'current_tier': finalTier,
            'current_progress': rawProgress,
            'earned_at': unlocked
                ? (rawEarned ?? DateTime.now().toIso8601String())
                : null,
            'updated_at': DateTime.now().toIso8601String(),
          });
        }

        badgeModels.add(
          AchievementModel(
            id: remoteId ?? spec.key,
            title: remoteDef?['title']?.toString() ?? spec.title,
            description: unlocked
                ? (remoteDef?['description']?.toString() ?? spec.description)
                : spec.lockedDescription,
            unlockedDate: unlockedDate,
            currentTier: finalTier,
            totalTiers: totalTiers,
            imageAsset: (remoteDef?['achievement_image']?.toString().isNotEmpty ==
                    true)
                ? remoteDef!['achievement_image'].toString()
                : spec.imageAsset,
            isUnlocked: unlocked,
            accentColor: spec.accentColor,
            softColor: spec.softColor,
          ),
        );
      }

      // Include any extra custom achievements created in admin that aren't in _defaultSpecs
      for (final row in remoteCatalog) {
        final t = (row['title']?.toString() ?? '').trim().toLowerCase();
        final alreadyHandled =
            _defaultSpecs.any((s) => s.title.toLowerCase() == t);
        if (alreadyHandled) continue;

        final id = row['id']?.toString() ?? '';
        final uRow = userRowByAchievementId[id];
        final tier = (uRow?['current_tier'] as num?)?.toInt() ?? 0;
        final totalTiers = (row['total_tiers'] as num?)?.toInt() ?? 1;
        final rawEarned = uRow?['earned_at']?.toString();

        badgeModels.add(
          AchievementModel(
            id: id,
            title: row['title']?.toString() ?? 'Pencapaian',
            description: row['description']?.toString() ?? '',
            unlockedDate:
                rawEarned != null ? _formatShortDate(DateTime.tryParse(rawEarned)) : null,
            currentTier: tier,
            totalTiers: totalTiers,
            imageAsset: row['achievement_image']?.toString(),
            isUnlocked: tier > 0,
            accentColor: AppColors.blue500,
            softColor: AppColors.blue50,
          ),
        );
      }

      if (upserts.isNotEmpty) {
        try {
          await _client
              .from('user_achievements')
              .upsert(upserts, onConflict: 'user_id,achievement_id');
        } catch (e) {
          debugPrint('Sync user_achievements skipped: $e');
        }
      }

      final unlockedCount = badgeModels.where((b) => b.isUnlocked).length;
      final records = _buildPersonalRecords(metrics, streakData);

      return AchievementFetchResult(
        achievements: badgeModels,
        personalRecords: records,
        unlockedCount: unlockedCount,
      );
    } catch (e) {
      debugPrint('Error loading achievements: $e');
      return _buildFallbackResult();
    }
  }

  Future<({int current, int longest, String? date})> _fetchUserStreak(
    String userId,
  ) async {
    try {
      final row = await _client
          .from('user')
          .select('current_streak, longest_streak, last_activity_date')
          .eq('id', userId)
          .maybeSingle();
      if (row == null) return (current: 0, longest: 0, date: null);
      return (
        current: (row['current_streak'] as num?)?.toInt() ?? 0,
        longest: (row['longest_streak'] as num?)?.toInt() ?? 0,
        date: row['last_activity_date']?.toString(),
      );
    } catch (_) {
      return (current: 0, longest: 0, date: null);
    }
  }

  Future<List<Map<String, dynamic>>> _fetchRemoteAchievementCatalog() async {
    try {
      final rows = await _client
          .from('achievements')
          .select(
            'id, title, description, achievement_image, category, total_tiers, criteria, status',
          )
          .eq('status', 'aktif');
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetchRemoteUserAchievements(
    String userId,
  ) async {
    try {
      final rows = await _client
          .from('user_achievements')
          .select(
            'id, achievement_id, current_tier, current_progress, earned_at, updated_at',
          )
          .eq('user_id', userId);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      return [];
    }
  }

  _ComputedMetrics _computeMetrics(
    List<Map<String, dynamic>> progressRows,
    ({int current, int longest, String? date}) streakData,
  ) {
    int completedCount = 0;
    int quizCompleted = 0;
    int perfectQuizzes = 0;
    int highestQuizScore = 0;
    int flashcardCompleted = 0;
    int simulationCompleted = 0;
    int morningCount = 0;
    int nightCount = 0;
    final completedChapters = <String>{};
    DateTime? latestAt;
    DateTime? bestQuizAt;
    DateTime? latestModuleAt;

    for (final row in progressRows) {
      if (row['is_completed'] != true) continue;
      completedCount++;

      final type = (row['activity_type']?.toString() ?? '').toLowerCase();
      final score = (row['score'] as num?)?.toInt() ?? 0;
      final chapterKey =
          (row['chapter_id'] ?? row['topic_id'])?.toString() ?? '';
      final rawDate = row['completed_at'] ?? row['updated_at'];
      final dt = rawDate != null
          ? DateTime.tryParse(rawDate.toString())?.toLocal()
          : null;

      if (dt != null) {
        if (latestAt == null || dt.isAfter(latestAt)) {
          latestAt = dt;
        }
        if (dt.hour < 8) morningCount++;
        if (dt.hour >= 22) nightCount++;
      }

      if (type == 'quiz') {
        quizCompleted++;
        if (score >= 100) perfectQuizzes++;
        if (score >= highestQuizScore) {
          highestQuizScore = score;
          bestQuizAt = dt ?? bestQuizAt;
        }
      } else if (type == 'flashcard') {
        flashcardCompleted++;
      } else if (type == 'simulation') {
        simulationCompleted++;
      } else if (type == 'material') {
        if (chapterKey.isNotEmpty) {
          completedChapters.add(chapterKey);
        }
        if (dt != null && (latestModuleAt == null || dt.isAfter(latestModuleAt))) {
          latestModuleAt = dt;
        }
      }
    }

    final bestStreak = streakData.longest > streakData.current
        ? streakData.longest
        : streakData.current;

    return _ComputedMetrics(
      progressByKey: {
        'api_semangat': bestStreak,
        'burung_pagi': morningCount,
        'hattrick_sempurna': perfectQuizzes,
        'ingatan_baja': flashcardCompleted,
        'jago_kuis': quizCompleted,
        'otot_otak': completedCount,
        'penakluk_bab': completedChapters.length,
        'penjaga_malam': nightCount,
        'si_peracik': simulationCompleted,
      },
      highestQuizScore: highestQuizScore,
      completedModules: completedCount,
      latestActivityAt: latestAt,
      bestQuizAt: bestQuizAt,
      latestModuleAt: latestModuleAt,
    );
  }

  int _tierForProgress(
    int value,
    List<int> milestones, {
    required int maxTiers,
  }) {
    if (value <= 0) return 0;
    int tier = 0;
    for (final m in milestones) {
      if (value >= m) {
        tier++;
      } else {
        break;
      }
    }
    return tier > maxTiers ? maxTiers : tier;
  }

  List<PersonalRecordModel> _buildPersonalRecords(
    _ComputedMetrics metrics,
    ({int current, int longest, String? date}) streakData,
  ) {
    final bestStreak = streakData.longest > streakData.current
        ? streakData.longest
        : streakData.current;
    final streakDate = streakData.date != null
        ? (_formatShortDate(DateTime.tryParse(streakData.date!)) ?? '-')
        : '-';

    return [
      PersonalRecordModel(
        id: 'streak_record',
        title: 'Rekor Streak',
        date: streakDate,
        valueLabel: '$bestStreak Hari',
        accentColor: AppColors.orange,
        softColor: AppColors.yellow50,
      ),
      PersonalRecordModel(
        id: 'quiz_record',
        title: 'Skor Kuis Tertinggi',
        date: _formatShortDate(metrics.bestQuizAt) ?? '-',
        valueLabel: '${metrics.highestQuizScore}%',
        accentColor: AppColors.blue500,
        softColor: AppColors.blue50,
      ),
      PersonalRecordModel(
        id: 'lesson_record',
        title: 'Aktivitas Selesai',
        date: _formatShortDate(metrics.latestModuleAt) ?? '-',
        valueLabel: '${metrics.completedModules} Aktivitas',
        accentColor: AppColors.green500,
        softColor: AppColors.green50,
      ),
    ];
  }

  AchievementFetchResult _buildFallbackResult() {
    final models = _defaultSpecs
        .map(
          (spec) => AchievementModel(
            id: spec.key,
            title: spec.title,
            description: spec.lockedDescription,
            currentTier: 0,
            totalTiers: spec.milestones.length,
            imageAsset: spec.imageAsset,
            isUnlocked: false,
            accentColor: spec.accentColor,
            softColor: spec.softColor,
          ),
        )
        .toList();

    return AchievementFetchResult(
      achievements: models,
      personalRecords: const [
        PersonalRecordModel(
          id: 'streak_record',
          title: 'Rekor Streak',
          date: '-',
          valueLabel: '0 Hari',
          accentColor: AppColors.orange,
          softColor: AppColors.yellow50,
        ),
        PersonalRecordModel(
          id: 'quiz_record',
          title: 'Skor Kuis Tertinggi',
          date: '-',
          valueLabel: '0%',
          accentColor: AppColors.blue500,
          softColor: AppColors.blue50,
        ),
        PersonalRecordModel(
          id: 'lesson_record',
          title: 'Aktivitas Selesai',
          date: '-',
          valueLabel: '0 Aktivitas',
          accentColor: AppColors.green500,
          softColor: AppColors.green50,
        ),
      ],
      unlockedCount: 0,
    );
  }

  String? _formatShortDate(DateTime? dt) {
    if (dt == null) return null;
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN',
      'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

class _ComputedMetrics {
  final Map<String, int> progressByKey;
  final int highestQuizScore;
  final int completedModules;
  final DateTime? latestActivityAt;
  final DateTime? bestQuizAt;
  final DateTime? latestModuleAt;

  const _ComputedMetrics({
    required this.progressByKey,
    required this.highestQuizScore,
    required this.completedModules,
    required this.latestActivityAt,
    required this.bestQuizAt,
    required this.latestModuleAt,
  });
}
