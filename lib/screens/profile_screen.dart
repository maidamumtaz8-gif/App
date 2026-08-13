import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'profile_edit_screen.dart';
import 'application_status_screen.dart';
import 'certificate_verify_screen.dart';
import 'settings_screen.dart';
import 'logout_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) => _buildBody(context, appState),
    );
  }

  Widget _buildBody(BuildContext context, AppState appState) {
    if (!appState.isLoggedIn) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const EmptyState(
                icon: Icons.person_outline_rounded,
                title: 'You are browsing as a guest',
                message: 'Login or create an account to view your profile.',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                child: PrimaryButton(
                  label: 'Login / Sign Up',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final user = appState.currentUser!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text('Profile',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text(user.initials,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(user.email,
                        style: const TextStyle(
                            color: AppColors.textGrey, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ProfileEditScreen()),
                ),
                icon: const Icon(Icons.edit_outlined,
                    color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _statCard(
                  'Applications', '${appState.applicationCount}', Icons.work_outline_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard('Certificates',
                  '${appState.certificatesVerifiedCount}', Icons.verified_outlined),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _menuTile(context,
            icon: Icons.work_outline_rounded,
            title: 'My Applications',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ApplicationStatusScreen()))),
        _menuTile(context,
            icon: Icons.verified_outlined,
            title: 'Certificate Verify',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CertificateVerifyScreen()))),
        _menuTile(context,
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        const SizedBox(height: 8),
        _menuTile(
          context,
          icon: Icons.logout_rounded,
          title: 'Logout',
          iconColor: AppColors.rejected,
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const LogoutScreen())),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context,
      {required IconData icon,
      required String title,
      required VoidCallback onTap,
      Color? iconColor}) {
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
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textGrey),
      ),
    );
  }
}
