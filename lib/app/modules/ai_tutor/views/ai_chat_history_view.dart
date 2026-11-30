import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_detail_header.dart';
import '../controllers/ai_tutor_controller.dart';
import '../models/ai_chat_session.dart';

class AiChatHistoryView extends StatefulWidget {
  const AiChatHistoryView({super.key});

  @override
  State<AiChatHistoryView> createState() => _AiChatHistoryViewState();
}

class _AiChatHistoryViewState extends State<AiChatHistoryView> {
  final AiTutorController controller = Get.find<AiTutorController>();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Obx(
              () => AppDetailHeader(
                title: 'ai_history_title'.tr,
                actions: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit_square,
                      color: AppColors.textDark,
                      size: 22,
                    ),
                    tooltip: 'ai_history_new_chat'.tr,
                    onPressed: () {
                      controller.openNewChat();
                      Get.back();
                    },
                  ),
                  if (controller.sessions.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.textMedium,
                        size: 23,
                      ),
                      tooltip: 'ai_history_clear_all'.tr,
                      onPressed: () => _showClearAllDialog(context),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingHistory.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.blue500,
                    ),
                  );
                }

                if (controller.sessions.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildChatGptStyleList(context);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppColors.textMedium,
                size: 26,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'ai_history_empty_title'.tr,
              textAlign: TextAlign.center,
              style: AppTypography.heading2.copyWith(
                color: AppColors.textDark,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'ai_history_empty_desc'.tr,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.primary(
              label: 'ai_history_new_chat'.tr,
              width: 200,
              height: 46,
              onPressed: () {
                controller.openNewChat();
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatGptStyleList(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? controller.sessions.toList()
        : controller.sessions
              .where(
                (s) =>
                    s.title.toLowerCase().contains(q) ||
                    s.lastMessageSnippet.toLowerCase().contains(q),
              )
              .toList();

    final language = controller.activeChatLanguage;
    final groups = _groupSessionsByDate(filtered, language);

    return Column(
      children: [
        // Search bar ala ChatGPT / Claude
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.textMedium,
                  size: 19,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: (val) => setState(() => _query = val),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDark,
                      fontSize: 13.5,
                    ),
                    decoration: InputDecoration(
                      hintText: language == 'EN'
                          ? 'Search chats'
                          : 'Cari riwayat chat',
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
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    language == 'EN'
                        ? 'No matching chats'
                        : 'Chat tidak ditemukan',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMedium,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  itemCount: groups.length,
                  itemBuilder: (context, groupIndex) {
                    final group = groups[groupIndex];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.sm,
                            AppSpacing.md,
                            AppSpacing.sm,
                            AppSpacing.xs,
                          ),
                          child: Text(
                            group.label,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        for (final session in group.items)
                          _buildSessionRow(
                            context,
                            session,
                            controller.currentSessionId.value == session.id,
                          ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSessionRow(
    BuildContext context,
    AiChatSession session,
    bool isCurrentActive,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          controller.loadSession(session);
          Get.back();
        },
        onLongPress: () => _showDeleteSessionDialog(context, session),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: isCurrentActive
                ? AppColors.blue50
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: isCurrentActive
                        ? AppColors.blue700
                        : AppColors.textDark,
                    fontWeight: isCurrentActive
                        ? FontWeight.w800
                        : FontWeight.w600,
                    fontSize: 14.5,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showDeleteSessionDialog(context, session),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_SessionGroup> _groupSessionsByDate(
    List<AiChatSession> sessions,
    String language,
  ) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final weekStart = todayStart.subtract(const Duration(days: 7));

    final today = <AiChatSession>[];
    final yesterday = <AiChatSession>[];
    final last7Days = <AiChatSession>[];
    final older = <AiChatSession>[];

    for (final s in sessions) {
      if (!s.updatedAt.isBefore(todayStart)) {
        today.add(s);
      } else if (!s.updatedAt.isBefore(yesterdayStart)) {
        yesterday.add(s);
      } else if (!s.updatedAt.isBefore(weekStart)) {
        last7Days.add(s);
      } else {
        older.add(s);
      }
    }

    return [
      if (today.isNotEmpty)
        _SessionGroup(
          label: language == 'EN' ? 'Today' : 'Hari ini',
          items: today,
        ),
      if (yesterday.isNotEmpty)
        _SessionGroup(
          label: language == 'EN' ? 'Yesterday' : 'Kemarin',
          items: yesterday,
        ),
      if (last7Days.isNotEmpty)
        _SessionGroup(
          label: language == 'EN' ? 'Previous 7 days' : '7 hari terakhir',
          items: last7Days,
        ),
      if (older.isNotEmpty)
        _SessionGroup(
          label: language == 'EN' ? 'Older' : 'Lebih lama',
          items: older,
        ),
    ];
  }

  void _showDeleteSessionDialog(BuildContext context, AiChatSession session) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ai_history_delete_title'.tr,
                style: AppTypography.title.copyWith(
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                session.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: AppButton.outline(
                      label: 'ai_history_cancel'.tr,
                      height: 44,
                      onPressed: () => Get.back(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: 'ai_history_delete_confirm'.tr,
                      height: 44,
                      gradientColors: const [
                        AppColors.red500,
                        AppColors.red500,
                      ],
                      shadowColor: AppColors.red700,
                      onPressed: () {
                        controller.deleteSession(session.id);
                        Get.back();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ai_history_clear_all'.tr,
                style: AppTypography.title.copyWith(
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'ai_history_clear_all_desc'.tr,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: AppButton.outline(
                      label: 'ai_history_cancel'.tr,
                      height: 44,
                      onPressed: () => Get.back(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: 'ai_history_delete_confirm'.tr,
                      height: 44,
                      gradientColors: const [
                        AppColors.red500,
                        AppColors.red500,
                      ],
                      shadowColor: AppColors.red700,
                      onPressed: () {
                        controller.clearAllHistory();
                        Get.back();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionGroup {
  final String label;
  final List<AiChatSession> items;

  const _SessionGroup({required this.label, required this.items});
}
