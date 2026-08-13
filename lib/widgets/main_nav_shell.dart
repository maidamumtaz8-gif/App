import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../providers/nav_shell_controller.dart';
import '../theme/app_theme.dart';
import '../screens/home_dashboard_screen.dart';
import '../screens/jobs_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/panel/panel_router_screen.dart';

/// Hosts the 5 bottom-nav tabs: Home, Explore(Jobs), Panel, Notifications, Profile.
class MainNavShell extends StatefulWidget {
  final int initialIndex;
  const MainNavShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  static const _screens = [
    HomeDashboardScreen(),
    JobsScreen(embedded: true),
    PanelRouterScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Registered here (rather than main.dart) so it's recreated fresh each
    // time a new MainNavShell is pushed, and disposed when it's popped.
    final nav = Get.put(NavShellController());
    nav.index = widget.initialIndex;
  }

  @override
  void dispose() {
    Get.delete<NavShellController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NavShellController>(
      builder: (nav) => GetBuilder<AppState>(
        builder: (appState) => Scaffold(
          body: SafeArea(
            child: IndexedStack(index: nav.index, children: _screens),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(nav, Icons.home_rounded, 'Home', NavShellController.home),
                    _navItem(nav, Icons.search_rounded, 'Explore', NavShellController.explore),
                    _navItem(nav, Icons.dashboard_customize_outlined, 'Panel',
                        NavShellController.panel),
                    _navItem(nav, Icons.notifications_none_rounded, 'Notifications',
                        NavShellController.notifications,
                        badge: appState.unreadNotificationCount),
                    _navItem(nav, Icons.person_outline_rounded, 'Profile', NavShellController.profile),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(NavShellController nav, IconData icon, String label, int idx,
      {int badge = 0}) {
    final selected = nav.index == idx;
    final color = selected ? AppColors.primary : AppColors.textGrey;
    return InkWell(
      onTap: () => nav.goTo(idx),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color),
              if (badge > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.rejected,
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 14, minHeight: 14),
                    child: Text(
                      '$badge',
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
