import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../controllers/profile_controller.dart';

class ProfileQuizAccuracyCard extends GetView<ProfileController> {
  const ProfileQuizAccuracyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Akurasi Kuis',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMedium,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Get.snackbar(
                    'Akurasi Kuis',
                    'Rata-rata persentase jawaban benar dari kuis yang sudah diselesaikan.',
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(16),
                  );
                },
                child: const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.textMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: Obx(() {
              final accuracy = controller.quizAccuracy.value.clamp(0, 100);
              return SizedBox(
                width: 92,
                height: 92,
                child: CustomPaint(
                  painter: _QuizAccuracyRingPainter(
                    progress: accuracy / 100,
                    activeColor: AppColors.teal,
                    trackColor: AppColors.border.withValues(alpha: 0.7),
                  ),
                  child: Center(
                    child: Text(
                      '$accuracy%',
                      style: AppTypography.heading1.copyWith(
                        color: AppColors.textDark,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _QuizAccuracyRingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  const _QuizAccuracyRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _QuizAccuracyRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class ProfileUnitChartCard extends GetView<ProfileController> {
  const ProfileUnitChartCard({super.key});

  static const List<({String key, String label})> _periods = [
    (key: 'week', label: 'Minggu'),
    (key: 'month', label: 'Bulan'),
    (key: 'year', label: 'Tahun'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Obx(() {
        final selected = controller.selectedChartPeriod.value;
        final bars = controller.chartBars;
        final maxVal = bars.fold<int>(
          10,
          (prev, b) => math.max(prev, b.value),
        );
        final yMax = ((maxVal + 1) ~/ 2) * 2;
        final ticks = List.generate(6, (i) => ((yMax / 5) * (5 - i)).round());

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unit Selesai',
                        style: AppTypography.heading2.copyWith(
                          color: AppColors.textDark,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        controller.chartSubtitle,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMedium,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: _periods.map((p) {
                      final active = selected == p.key;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => controller.setChartPeriod(p.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.blue500
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            p.label,
                            style: AppTypography.caption.copyWith(
                              color: active
                                  ? AppColors.surface
                                  : AppColors.textMedium,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Y-axis labels
                  SizedBox(
                    width: 24,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: ticks
                            .map(
                              (t) => Text(
                                '$t',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.textMedium,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Grid lines + Bars + X-axis labels
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(
                                  6,
                                  (_) => Container(
                                    height: 1,
                                    color: AppColors.border.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: bars.map((bar) {
                                    final ratio = yMax > 0
                                        ? (bar.value / yMax).clamp(0.0, 1.0)
                                        : 0.0;
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: bars.length > 8 ? 3 : 6,
                                        ),
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            final h = bar.value == 0
                                                ? 3.0
                                                : math.max(
                                                    6.0,
                                                    constraints.maxHeight *
                                                        ratio,
                                                  );
                                            return Align(
                                              alignment: Alignment.bottomCenter,
                                              child: Container(
                                                height: h,
                                                decoration: BoxDecoration(
                                                  color: AppColors.blue500,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 16,
                          child: Row(
                            children: bars.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final bar = entry.value;
                              final showLabel =
                                  selected == 'week' ? idx.isEven : true;
                              return Expanded(
                                child: Text(
                                  showLabel ? bar.label : '',
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.visible,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textMedium,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
