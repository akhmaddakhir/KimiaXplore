import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/app_bottom_navbar.dart';

import '../../achievement/views/achievement_view.dart';
import '../../ai_tutor/views/ai_tutor_view.dart';
import '../../home/views/home_view.dart';
import '../../lab/views/lab_view.dart';
import '../../profile/views/profile_view.dart';
import '../../shop/views/shop_view.dart';
import '../../teacher_tutor/views/teacher_tutor_view.dart';

import '../controllers/main_controller.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView>
    with SingleTickerProviderStateMixin {
  final MainController controller = Get.find<MainController>();

  late final AnimationController _menuAnimController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Worker? _moreMenuWorker;

  static const List<Widget> _pages = [
    HomeView(),
    AchievementView(),
    AiTutorView(),
    ShopView(),
  ];

  static const List<Widget> _morePages = [
    ProfileView(),
    TeacherTutorView(),
    LabView(),
  ];

  @override
  void initState() {
    super.initState();
    _menuAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _menuAnimController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _menuAnimController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    if (controller.isMoreMenuOpen.value) {
      _menuAnimController.value = 1.0;
    }

    _moreMenuWorker = ever<bool>(controller.isMoreMenuOpen, (isOpen) {
      if (isOpen) {
        _menuAnimController.forward();
      } else {
        _menuAnimController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _moreMenuWorker?.dispose();
    _menuAnimController.dispose();
    super.dispose();
  }

  void _openProfile() => controller.openMorePage(0);

  void _openTeacherTutor() => controller.openMorePage(1);

  void _openPracticeCenter() => controller.openMorePage(2);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeTab = controller.selectedIndex.value.clamp(
        0,
        _pages.length - 1,
      );
      final activeMorePage = controller.activeMorePage.value;
      final isMoreOpen = controller.isMoreMenuOpen.value;

      return PopScope(
        canPop: !isMoreOpen && activeMorePage == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (isMoreOpen) {
            controller.closeMoreMenu();
          } else if (activeMorePage != null) {
            controller.closeMorePage();
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              IndexedStack(
                index: activeTab,
                children: _pages,
              ),
              if (activeMorePage != null &&
                  activeMorePage >= 0 &&
                  activeMorePage < _morePages.length)
                Positioned.fill(
                  child: _morePages[activeMorePage],
                ),
              // Scrim & dropdown More Menu dengan animasi naik/turun halus
              AnimatedBuilder(
                animation: _menuAnimController,
                builder: (context, child) {
                  if (_menuAnimController.isDismissed && !isMoreOpen) {
                    return const SizedBox.shrink();
                  }
                  return IgnorePointer(
                    ignoring: !isMoreOpen,
                    child: child,
                  );
                },
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: GestureDetector(
                          onTap: controller.closeMoreMenu,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            color: AppColors.textDark.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ClipRect(
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              border: Border(
                                top: BorderSide(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _MoreOptionTile(
                                  icon: ClipOval(
                                    child: SvgPicture.asset(
                                      'assets/images/guest_avatar.svg',
                                      width: 32,
                                      height: 32,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  label: 'Profile',
                                  onTap: _openProfile,
                                ),
                                const Divider(
                                  color: AppColors.border,
                                  height: 1,
                                  thickness: 1.5,
                                ),
                                _MoreOptionTile(
                                  icon: SvgPicture.asset(
                                    'assets/icons/teachertutor_icon.svg',
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.contain,
                                  ),
                                  label: 'Guru Tutor',
                                  onTap: _openTeacherTutor,
                                ),
                                const Divider(
                                  color: AppColors.border,
                                  height: 1,
                                  thickness: 1.5,
                                ),
                                _MoreOptionTile(
                                  icon: SvgPicture.asset(
                                    'assets/icons/practice_icon.svg',
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.contain,
                                  ),
                                  label: 'Pusat Latihan',
                                  onTap: _openPracticeCenter,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: AppBottomNavbar(
            selectedIndex: activeMorePage != null ? -1 : activeTab,
            isMoreOpen: isMoreOpen,
            onTabSelected: controller.changeTab,
          ),
        ),
      );
    });
  }
}

class _MoreOptionTile extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _MoreOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: 16,
          ),
          child: Row(
            children: [
              SizedBox(width: 48, height: 48, child: Center(child: icon)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.title.copyWith(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
