import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../login_screen.dart';
import 'student/student_panel_home_screen.dart';
import 'trainer/trainer_panel_home_screen.dart';

/// Hosts the 3rd bottom-nav tab. Shows the Student Panel or Trainer Panel
/// depending on the signed-in user's role — set once, at signup, from their
/// Student Code / Trainer Code.
class PanelRouterScreen extends StatelessWidget {
  const PanelRouterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        if (!appState.isLoggedIn) {
          return const _SignedOutPrompt();
        }
        final role = appState.currentUser?.role;
        if (role == 'student') return const StudentPanelHomeScreen();
        if (role == 'trainer') return const TrainerPanelHomeScreen();
        // Logged in but role hasn't been set yet (shouldn't normally
        // happen since role is required at signup) — safe fallback.
        return const EmptyState(
          icon: Icons.hourglass_empty_rounded,
          title: 'Setting things up',
          message:
              'We could not find your Student/Trainer role yet. Try logging out and back in.',
        );
      },
    );
  }
}

class _SignedOutPrompt extends StatelessWidget {
  const _SignedOutPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.dashboard_customize_outlined,
                  size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 18),
            const Text('Student & Trainer Panel',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 6),
            const Text(
              'Log in to see your daily topics, attendance, reports and feedback.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey, height: 1.4),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 160,
              child: PrimaryButton(
                label: 'Login',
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
}
