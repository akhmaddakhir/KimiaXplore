import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_detail_header.dart';
import '../models/teacher_lesson_model.dart';

class TeacherVideoDetailView extends StatefulWidget {
  final TeacherLessonModel lesson;
  final int initialTab;

  const TeacherVideoDetailView({
    super.key,
    required this.lesson,
    this.initialTab = 0,
  });

  @override
  State<TeacherVideoDetailView> createState() => _TeacherVideoDetailViewState();
}

class _TeacherVideoDetailViewState extends State<TeacherVideoDetailView> {
  double _currentSeconds = 0;
  late int _activeTab; // 0 = Chapter, 1 = Rangkuman

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab.clamp(0, 1);
  }

  void _jumpToSeconds(int seconds) {
    setState(() {
      _currentSeconds = seconds.toDouble().clamp(
        0,
        widget.lesson.durationSeconds.toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppDetailHeader(
              title: lesson.isPracticeVideo ? 'Pembahasan Soal' : 'Video Konsep',
            ),
            // Kotak placeholder video 16:9
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF18222D),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.textDark,
                      fontSize: 18,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SvgPicture.asset(
                        lesson.teacherAvatar,
                        width: 20,
                        height: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${lesson.teacherName} • ${lesson.teacherRole}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMedium,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  if (lesson.summaryPoints.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      lesson.summaryPoints.first,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMedium,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              color: AppColors.surface,
              child: Row(
                children: [
                  _DetailTab(
                    label: 'Chapter',
                    selected: _activeTab == 0,
                    onTap: () => setState(() => _activeTab = 0),
                  ),
                  _DetailTab(
                    label: 'Rangkuman',
                    selected: _activeTab == 1,
                    onTap: () => setState(() => _activeTab = 1),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: _buildTabContent(lesson),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent(TeacherLessonModel lesson) {
    if (_activeTab == 0) {
      return Column(
        children: [
          for (int i = 0; i < lesson.chapters.length; i++) ...[
            Builder(
              builder: (context) {
                final ch = lesson.chapters[i];
                final nextSeconds = i + 1 < lesson.chapters.length
                    ? lesson.chapters[i + 1].seconds
                    : lesson.durationSeconds + 1;
                final isActive =
                    _currentSeconds >= ch.seconds &&
                    _currentSeconds < nextSeconds;

                return GestureDetector(
                  onTap: () => _jumpToSeconds(ch.seconds),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.blue50 : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isActive ? AppColors.blue500 : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.blue500
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ch.timestamp,
                            style: AppTypography.caption.copyWith(
                              color: isActive
                                  ? Colors.white
                                  : AppColors.textDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            ch.title,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.play_arrow_rounded,
                          color: isActive
                              ? AppColors.blue500
                              : AppColors.textMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      );
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.blue50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.blue100, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RUMUS KUNCI',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.blue700,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.formulaHighlight,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final point in lesson.summaryPoints) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.blue500,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    point,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDark,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      );
  }
}

class _DetailTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DetailTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.blue500 : AppColors.border,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: selected ? AppColors.blue500 : AppColors.textMedium,
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }
}
