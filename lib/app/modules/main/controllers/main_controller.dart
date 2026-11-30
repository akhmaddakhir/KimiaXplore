import 'package:get/get.dart';

import '../../profile/controllers/profile_controller.dart';

class MainController extends GetxController {
  final selectedIndex = 0.obs;
  final activeMorePage = RxnInt();
  final isMoreMenuOpen = false.obs;

  void changeTab(int index) {
    if (index < 0 || index > 4) {
      return;
    }

    if (index == 4) {
      isMoreMenuOpen.value = !isMoreMenuOpen.value;
      return;
    }

    isMoreMenuOpen.value = false;
    activeMorePage.value = null;
    if (selectedIndex.value != index) {
      selectedIndex.value = index;
    }
  }

  void openMorePage(int pageIndex) {
    isMoreMenuOpen.value = false;
    activeMorePage.value = pageIndex;
    if (pageIndex == 0) {
      refreshProfile();
    }
  }

  void closeMorePage() {
    activeMorePage.value = null;
  }

  void closeMoreMenu() {
    if (isMoreMenuOpen.value) {
      isMoreMenuOpen.value = false;
    }
  }

  void refreshProfile() {
    if (!Get.isRegistered<ProfileController>()) {
      return;
    }

    final profileController = Get.find<ProfileController>();
    profileController.loadUser();
    profileController.loadProfileProgress();
  }
}
