import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_detail_header.dart';

class _BankSoalItem {
  final String title;
  final String subtitle;
  final bool isTryout;

  const _BankSoalItem({
    required this.title,
    required this.subtitle,
    required this.isTryout,
  });
}

class TeacherBankSoalView extends StatefulWidget {
  const TeacherBankSoalView({super.key});

  @override
  State<TeacherBankSoalView> createState() => _TeacherBankSoalViewState();
}

class _TeacherBankSoalViewState extends State<TeacherBankSoalView> {
  int _selectedTab = 0; // 0 = Semua, 1 = Banksoal, 2 = Tryout
  String _query = '';

  static const List<String> _tabs = ['Semua', 'Banksoal', 'Tryout'];

  static const List<_BankSoalItem> _items = [
    _BankSoalItem(
      title: 'PTS Ganjil Kimia',
      subtitle: '40 soal • Kelas 12 IPA',
      isTryout: false,
    ),
    _BankSoalItem(
      title: 'Latihan Sel Volta & Elektrolisis',
      subtitle: '30 soal • Kelas 12 IPA',
      isTryout: false,
    ),
    _BankSoalItem(
      title: 'PAS Kimia Unsur & Polimer',
      subtitle: '40 soal • Kelas 12 IPA',
      isTryout: false,
    ),
    _BankSoalItem(
      title: 'Tryout UTBK Kimia Saintek #1',
      subtitle: '25 soal • Kelas 12 IPA',
      isTryout: true,
    ),
    _BankSoalItem(
      title: 'TO SNBT Stoikiometri & Orbital',
      subtitle: '25 soal • Kelas 12 IPA',
      isTryout: true,
    ),
  ];

  List<_BankSoalItem> get _filteredItems {
    final q = _query.trim().toLowerCase();
    return _items.where((item) {
      if (_selectedTab == 1 && item.isTryout) return false;
      if (_selectedTab == 2 && !item.isTryout) return false;
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final bankSoalList = filtered.where((e) => !e.isTryout).toList();
    final tryoutList = filtered.where((e) => e.isTryout).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppDetailHeader(
              title: 'Bank Soal',
              subtitle: 'Kelas 12 IPA',
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMedium,
                      size: 20,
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
                          hintText: 'Cari bank soal atau tryout',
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

            // Tab Chips: Semua | Banksoal | Tryout
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Row(
                children: [
                  for (int i = 0; i < _tabs.length; i++) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = i),
                        child: Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: _selectedTab == i
                                ? AppColors.blue500
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: _selectedTab == i
                                  ? AppColors.blue500
                                  : AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _tabs[i],
                            style: AppTypography.bodySmall.copyWith(
                              color: _selectedTab == i
                                  ? Colors.white
                                  : AppColors.textMedium,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (i < _tabs.length - 1) const SizedBox(width: 10),
                  ],
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.xxxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bankSoalList.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Banksoal',
                        showSeeAll: _selectedTab == 0,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final item in bankSoalList) ...[
                        _BankSoalRowCard(item: item),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                    if (tryoutList.isNotEmpty) ...[
                      if (bankSoalList.isNotEmpty)
                        const SizedBox(height: AppSpacing.sm),
                      _SectionHeader(
                        title: 'Tryout',
                        showSeeAll: _selectedTab == 0,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final item in tryoutList) ...[
                        _BankSoalRowCard(item: item),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxl),
                        child: Center(
                          child: Text(
                            'Paket soal tidak ditemukan.',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMedium,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool showSeeAll;

  const _SectionHeader({required this.title, required this.showSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTypography.heading2.copyWith(
            color: AppColors.textDark,
            fontSize: 17.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        if (showSeeAll)
          GestureDetector(
            onTap: () {},
            child: Text(
              'Lihat Semua',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.blue500,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}

class _BankSoalRowCard extends StatelessWidget {
  final _BankSoalItem item;

  const _BankSoalRowCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.blue50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.isTryout
                    ? Icons.assignment_outlined
                    : Icons.quiz_outlined,
                color: AppColors.blue500,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textMedium,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMedium,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
