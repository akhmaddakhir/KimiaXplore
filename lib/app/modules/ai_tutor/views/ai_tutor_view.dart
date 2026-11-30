import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../models/ai_generated_study_item.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_main_header.dart';
import '../controllers/ai_tutor_controller.dart';
import '../widgets/ai_chat_bubble.dart';
import '../widgets/ai_chat_input.dart';

class AiTutorView extends GetView<AiTutorController> {
  const AiTutorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            AppMainHeader(
              title: 'ai_title'.tr,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
              actions: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: controller.openHistory,
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.textDark,
                      size: 24,
                    ),
                  ),
                ),
                Obx(
                  () => controller.isChatOpen.value
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(width: AppSpacing.sm),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: controller.isSending.value
                                  ? null
                                  : controller.openNewChat,
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(
                                  Icons.add_comment_outlined,
                                  color: AppColors.textDark,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            Expanded(
              child: Obx(
                () => controller.isChatOpen.value
                    ? _buildChatContent()
                    : _buildWelcomeContent(),
              ),
            ),
            // Maskot di atas kiri chatbox + AiChatInput yang dipertahankan
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                40,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: -42,
                    left: 14,
                    child: IgnorePointer(
                      child: SvgPicture.asset(
                        'assets/images/app_mascot.svg',
                        width: 56,
                        height: 56,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Obx(
                    () => AiChatInput(
                      enabled: !controller.isSending.value,
                      hintText: 'ai_input_hint'.tr,
                      onSend: controller.sendMessage,
                      onAttachment: controller.openAttachment,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeContent() {
    final isEn = controller.activeChatLanguage == 'EN';
    final headline = isEn
        ? 'What should we tackle next?'
        : 'Apa yang mau kita bahas?';
    final prompts = isEn
        ? ['Learn something new', 'Let\'s do some puzzles']
        : ['Pelajari materi baru', 'Ayo latihan soal kimia'];

    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(
            headline,
            style: AppTypography.heading2.copyWith(
              color: AppColors.textDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...prompts.map(
            (prompt) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => controller.sendMessage(prompt),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      prompt,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _GeneratorActionChip(
                icon: Icons.quiz_outlined,
                label: isEn ? 'Create AI Quiz' : 'Buat Kuis AI',
                onTap: () => _showStudyGeneratorSheet(AiStudyType.quiz),
              ),
              _GeneratorActionChip(
                icon: Icons.style_outlined,
                label: isEn ? 'Create AI Flashcard' : 'Buat Flashcard AI',
                onTap: () => _showStudyGeneratorSheet(AiStudyType.flashcard),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  void _showStudyGeneratorSheet(AiStudyType initialType) {
    final sourceController = TextEditingController();
    AiStudyType selectedType = initialType;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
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
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Buat Latihan dari Materi',
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.textDark,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setModalState(() => selectedType = AiStudyType.quiz),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedType == AiStudyType.quiz
                                  ? AppColors.blue50
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedType == AiStudyType.quiz
                                    ? AppColors.blue500
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Kuis (5 Soal)',
                              style: AppTypography.bodySmall.copyWith(
                                color: selectedType == AiStudyType.quiz
                                    ? AppColors.blue500
                                    : AppColors.textMedium,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(
                            () => selectedType = AiStudyType.flashcard,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedType == AiStudyType.flashcard
                                  ? AppColors.blue50
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selectedType == AiStudyType.flashcard
                                    ? AppColors.blue500
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Flashcard (5 Kartu)',
                              style: AppTypography.bodySmall.copyWith(
                                color: selectedType == AiStudyType.flashcard
                                    ? AppColors.blue500
                                    : AppColors.textMedium,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: sourceController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'Tempel catatan materi atau tulis topik kimia (misal: Hukum Hess dan Entalpi Reaksi)',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.blue500,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton.primary(
                    label: 'Buatkan Sekarang',
                    onPressed: () {
                      final text = sourceController.text.trim();
                      if (text.isEmpty) {
                        Get.snackbar(
                          'Sumber Kosong',
                          'Masukkan materi atau topik terlebih dahulu.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      Get.back<void>();
                      controller.generateStudyFromSource(
                        type: selectedType,
                        sourceText: text,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildChatContent() {
    return Obx(() {
      final isSending = controller.isSending.value;
      final itemCount = controller.messages.length + (isSending ? 1 : 0);

      return ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (isSending && index == 0) {
            final thinkingText = controller.activeChatLanguage == 'EN'
                ? 'Kimi is thinking...'
                : 'Kimi sedang berpikir...';

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AiChatBubble(
                message: thinkingText,
                isUser: false,
              ),
            );
          }

          final messageIndex = isSending ? index - 1 : index;
          final reversedIndex = controller.messages.length - 1 - messageIndex;
          final message = controller.messages[reversedIndex];

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AiChatBubble(
                  message: message.text,
                  isUser: message.isUser,
                ),
                if (!message.isUser && message.studyItemId != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.primary(
                    label: message.studyType == AiStudyType.flashcard
                        ? 'Buka Flashcard'
                        : 'Buka Kuis',
                    width: 180,
                    height: 44,
                    onPressed: () =>
                        controller.openGeneratedStudy(message.studyItemId!),
                  ),
                ],
              ],
            ),
          );
        },
      );
    });
  }
}

class _GeneratorActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GeneratorActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.blue50,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.blue100, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.blue500, size: 17),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.blue700,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
