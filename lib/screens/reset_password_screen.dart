import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/main_nav_shell.dart';

/// Shown right after the user opens a "reset password" link from their
/// email — Supabase hands the app a valid recovery session at that point,
/// so this screen just needs to collect + save a new password, no old
/// password required. Navigated to directly from the
/// [AuthChangeEvent.passwordRecovery] listener in AppState, replacing the
/// whole stack so the user can't accidentally back out to a half-signed-in
/// screen.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (_newPassword.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }
    if (_newPassword.text != _confirmPassword.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    setState(() => _saving = true);
    try {
      await Get.find<AppState>().changePassword(_newPassword.text);
      if (!mounted) return;
      Get.snackbar('Password updated', 'You can now use your new password.');
      Get.offAll(() => const MainNavShell());
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Failed to update password: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.lock_reset_rounded,
                  size: 44, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text('Set a new password',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'You opened this from a password reset link. Choose a new password below to finish.',
                style: TextStyle(color: AppColors.textGrey, height: 1.4),
              ),
              const SizedBox(height: 28),
              AppTextField(
                label: 'New Password',
                hint: 'Enter new password',
                controller: _newPassword,
                obscureText: true,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Confirm Password',
                hint: 'Re-enter new password',
                controller: _confirmPassword,
                obscureText: true,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: const TextStyle(color: AppColors.rejected)),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Update Password',
                onPressed: _submit,
                loading: _saving,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
