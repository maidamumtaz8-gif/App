import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../providers/nav_shell_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'jobs_screen.dart';
import 'trainings_screen.dart';
import 'internships_screen.dart';
import 'certificate_verify_screen.dart';
import 'login_screen.dart';
import 'user_dashboard_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) => _buildBody(context, appState),
    );
  }

  Widget _buildBody(BuildContext context, AppState appState) {
    if (appState.isLoggedIn) {
      return const UserDashboardScreen();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text('Hello, Guest 👋',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            IconButton(
              onPressed: () =>
                  Get.find<NavShellController>().goTo(NavShellController.notifications),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFDCE7FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Build Your Career',
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark)),
              const Text('With Net Rider',
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark)),
              const SizedBox(height: 8),
              const Text(
                'Explore trainings, jobs, internships and verify your certificates.',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: 140,
                child: PrimaryButton(
                  label: 'Get Started',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Explore',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.35,
          children: [
            DashboardTile(
              icon: Icons.school_outlined,
              title: 'Training',
              subtitle: 'Upgrade your skills',
              fg: AppColors.trainingFg,
              bg: AppColors.trainingBg,
              onTap: () => _requireLoginThen(
                context,
                appState,
                (ctx) => Navigator.push(
                  ctx,
                  MaterialPageRoute(
                      builder: (_) => const TrainingsScreen(embedded: false)),
                ),
              ),
            ),
            DashboardTile(
              icon: Icons.work_outline_rounded,
              title: 'Jobs',
              subtitle: 'Find your dream job',
              fg: AppColors.jobsFg,
              bg: AppColors.jobsBg,
              onTap: () => _requireLoginThen(
                context,
                appState,
                (ctx) => Navigator.push(
                  ctx,
                  MaterialPageRoute(
                      builder: (_) => const JobsScreen(embedded: false)),
                ),
              ),
            ),
            DashboardTile(
              icon: Icons.badge_outlined,
              title: 'Internships',
              subtitle: 'Gain real experience',
              fg: AppColors.internshipsFg,
              bg: AppColors.internshipsBg,
              onTap: () => _requireLoginThen(
                context,
                appState,
                (ctx) => Navigator.push(
                  ctx,
                  MaterialPageRoute(
                      builder: (_) => const InternshipsScreen(embedded: false)),
                ),
              ),
            ),
            DashboardTile(
              icon: Icons.verified_outlined,
              title: 'Certificate Verify',
              subtitle: 'Verify authenticity',
              fg: AppColors.certificateFg,
              bg: AppColors.certificateBg,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CertificateVerifyScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Jobs is the only feature that requires login, per product flow:
/// tapping Jobs while a guest routes through Login/Sign Up first.
void _requireLoginThen(
  BuildContext context,
  AppState appState,
  void Function(BuildContext) action,
) async {
  if (appState.isLoggedIn) {
    action(context);
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
  );
  if (context.mounted && appState.isLoggedIn) {
    action(context);
  }
}
