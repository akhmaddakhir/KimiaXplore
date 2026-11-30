import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
            AppDetailHeader(title: 'ai_history_title'.tr),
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

    return Column(
      children: [
        // Search bar ala ChatGPT / Claude
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            AppSpacing.xs,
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
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _buildSessionRow(context, filtered[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSessionRow(BuildContext context, AiChatSession session) {
    final language = controller.activeChatLanguage;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          controller.loadSession(session);
          Get.back();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 9,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
              if (session.isPinned) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  Icons.push_pin_outlined,
                  size: 16,
                  color: AppColors.textMedium,
                ),
              ],
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border, width: 1),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: AppColors.textMedium,
                  ),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'pin':
                      controller.togglePinSession(session);
                      break;
                    case 'rename':
                      _showRenameSessionDialog(context, session);
                      break;
                    case 'share':
                      _shareSession(session, language);
                      break;
                    case 'delete':
                      _showDeleteSessionDialog(context, session);
                      break;
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'pin',
                    child: Row(
                      children: [
                        Icon(
                          session.isPinned
                              ? Icons.push_pin_rounded
                              : Icons.push_pin_outlined,
                          size: 18,
                          color: AppColors.textDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          session.isPinned
                              ? (language == 'EN' ? 'Unpin' : 'Lepas Pin')
                              : 'Pin',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'rename',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.drive_file_rename_outline_rounded,
                          size: 18,
                          color: AppColors.textDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Rename',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.share_outlined,
                          size: 18,
                          color: AppColors.textDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Share',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.red500,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Delete',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.red500,
                          ),
                        ),
                      ],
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

  Future<void> _shareSession(AiChatSession session, String language) async {
    final buffer = StringBuffer('${session.title}\n\n');
    for (final msg in session.messages) {
      final sender = msg.isUser ? 'User' : 'KimiaXplore AI';
      buffer.writeln('$sender: ${msg.text}');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    Get.snackbar(
      'Share',
      language == 'EN'
          ? 'Conversation copied to clipboard'
          : 'Percakapan disalin untuk dibagikan',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void _showRenameSessionDialog(BuildContext context, AiChatSession session) {
    final textController = TextEditingController(text: session.title);
    final language = controller.activeChatLanguage;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                language == 'EN' ? 'Rename Chat' : 'Ubah Nama Chat',
                style: AppTypography.title.copyWith(color: AppColors.textDark),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: textController,
                autofocus: true,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: language == 'EN'
                      ? 'Enter chat title'
                      : 'Masukkan judul chat',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
                    child: AppButton.primary(
                      label: language == 'EN' ? 'Save' : 'Simpan',
                      height: 44,
                      onPressed: () {
                        controller.renameSession(session, textController.text);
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
}
