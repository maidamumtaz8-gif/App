import 'package:get/get.dart';

/// Controls which tab MainNavShell is showing. Kept separate from AppState
/// so that any screen nested inside the shell (e.g. the notification bell
/// on the guest home dashboard) can jump to another tab — such as
/// Notifications — via `Get.find<NavShellController>().goTo(2)` without
/// needing a BuildContext that has a Navigator above the shell.
class NavShellController extends GetxController {
  int index = 0;

  static const int home = 0;
  static const int explore = 1;
  static const int panel = 2;
  static const int notifications = 3;
  static const int profile = 4;

  void goTo(int i) {
    if (index == i) return;
    index = i;
    update();
  }
}
