import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'application_status_screen.dart';
import 'certificate_verify_screen.dart';
import 'trainings_screen.dart';
import 'internships_screen.dart';
import 'profile_edit_screen.dart';
import 'settings_screen.dart';
import 'logout_screen.dart';

class UserDashboardScreen extends StatelessWidget {
  const UserDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final user = appState.currentUser;

        return _buildBody(context, appState, user);
      },
    );
  }

  Widget _buildBody(BuildContext context, AppState appState, UserModel? user) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user?.fullName.split(' ').first ?? 'Guest'} 👋',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Let's achieve your goals today!",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      'assets/images/logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.35,
          children: [
            DashboardTile(
              icon: Icons.menu_book_rounded,
              title: 'My Courses',
              subtitle: '${appState.coursesEnrolledCount} Enrolled',
              fg: AppColors.trainingFg,
              bg: AppColors.trainingBg,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const TrainingsScreen(embedded: false)),
              ),
            ),
            DashboardTile(
              icon: Icons.work_outline_rounded,
              title: 'Job Applications',
              subtitle: '${appState.applicationCount} Applied',
              fg: AppColors.jobsFg,
              bg: AppColors.jobsBg,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ApplicationStatusScreen()),
              ),
            ),
            DashboardTile(
              icon: Icons.badge_outlined,
              title: 'Internships',
              subtitle: '${appState.internshipsOngoingCount} Ongoing',
              fg: AppColors.internshipsFg,
              bg: AppColors.internshipsBg,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const InternshipsScreen(embedded: false)),
              ),
            ),
            DashboardTile(
              icon: Icons.verified_outlined,
              title: 'Certificates',
              subtitle: '${appState.certificatesVerifiedCount} Verified',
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
        const SizedBox(height: 24),
        _menuTile(
          context,
          icon: Icons.person_outline_rounded,
          title: 'Profile',
          subtitle: 'View and edit your profile',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
        ),
        _menuTile(
          context,
          icon: Icons.settings_outlined,
          title: 'Settings',
          subtitle: 'Account, notifications & more',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
        const SizedBox(height: 12),
        _menuTile(
          context,
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Sign out of your account',
          iconColor: AppColors.rejected,
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const LogoutScreen())),
        ),
      ],
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor ?? AppColors.primary),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: AppColors.textGrey),
      ),
    );
  }
}
