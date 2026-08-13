import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'logout_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _togglingNotifications = false;

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _togglingNotifications = true);
    try {
      await Get.find<AppState>().updateNotificationsEnabled(value);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not update setting: $e')));
    } finally {
      if (mounted) setState(() => _togglingNotifications = false);
    }
  }

  void _openChangePassword() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ChangePasswordSheet(),
    );
  }

  void _openRedeemCode() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _RedeemCodeSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final user = appState.currentUser;
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('Settings'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              _sectionLabel('Account'),
              _tileCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined,
                          color: AppColors.primary),
                      title: const Text('Email'),
                      subtitle: Text(user?.email ?? ''),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded,
                          color: AppColors.primary),
                      title: const Text('Change Password'),
                      trailing: const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textGrey),
                      onTap: _openChangePassword,
                    ),
                    if (user != null && user.role == null) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.vpn_key_outlined,
                            color: AppColors.primary),
                        title: const Text('Add Student/Trainer Code'),
                        subtitle: const Text(
                            'Have a code now? Unlock your Student or Trainer panel.'),
                        trailing: const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textGrey),
                        onTap: _openRedeemCode,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _sectionLabel('Notifications'),
              _tileCard(
                child: SwitchListTile(
                  value: user?.notificationsEnabled ?? true,
                  onChanged: _togglingNotifications ? null : _toggleNotifications,
                  activeColor: AppColors.primary,
                  title: const Text('Push & In-App Notifications'),
                  subtitle: const Text(
                      'Job updates, verification results, enrollments'),
                ),
              ),
              const SizedBox(height: 20),
              _sectionLabel('About'),
              _tileCard(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.info_outline_rounded,
                          color: AppColors.primary),
                      title: Text('App Version'),
                      subtitle: Text('1.0.0'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined,
                          color: AppColors.primary),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textGrey),
                      onTap: () => _showTextSheet(
                        context,
                        'Privacy Policy',
                        'We collect only the information you provide (profile details, resume, certificates) to operate Net Rider — matching you to jobs, internships and trainings, and verifying certificates. We do not sell your data. You can request deletion of your account by contacting support.',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined,
                          color: AppColors.primary),
                      title: const Text('Terms of Service'),
                      trailing: const Icon(Icons.chevron_right_rounded,
                          color: AppColors.textGrey),
                      onTap: () => _showTextSheet(
                        context,
                        'Terms of Service',
                        'By using Net Rider you agree to provide accurate information when applying to jobs, internships or trainings, and when submitting certificates for verification. Misuse of the certificate verification feature to submit fraudulent documents may result in account suspension.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _tileCard(
                child: ListTile(
                  leading: const Icon(Icons.logout_rounded,
                      color: AppColors.rejected),
                  title: const Text('Logout',
                      style: TextStyle(
                          color: AppColors.rejected,
                          fontWeight: FontWeight.w600)),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LogoutScreen())),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTextSheet(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(body,
                style: const TextStyle(color: AppColors.textGrey, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.textDark)),
      );

  Widget _tileCard({required Widget child}) => Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_newPassword.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password must be at least 6 characters.')));
      return;
    }
    if (_newPassword.text != _confirmPassword.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Passwords do not match.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await Get.find<AppState>().changePassword(_newPassword.text);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to update password: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Change Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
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
            const SizedBox(height: 20),
            PrimaryButton(
                label: 'Update Password', onPressed: _submit, loading: _saving),
          ],
          ),
        ),
      ),
    );
  }
}

class _RedeemCodeSheet extends StatefulWidget {
  const _RedeemCodeSheet();

  @override
  State<_RedeemCodeSheet> createState() => _RedeemCodeSheetState();
}

class _RedeemCodeSheetState extends State<_RedeemCodeSheet> {
  final _code = TextEditingController();
  String _role = 'student';
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() async {
    final code = _code.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your code.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await Get.find<AppState>()
          .redeemInviteCode(role: _role, code: code);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Code redeemed — welcome aboard!')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _roleChip(String value, String label, IconData icon) {
    final selected = _role == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18,
                  color: selected ? Colors.white : AppColors.textGrey),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: selected ? Colors.white : AppColors.textGrey,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Student/Trainer Code',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text(
                'Enter the code you were given to unlock your panel.',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  _roleChip('student', 'Student', Icons.school_outlined),
                  _roleChip('trainer', 'Trainer', Icons.badge_outlined),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: _role == 'student' ? 'Student Code' : 'Trainer Code',
              hint: 'Enter the code you were given',
              controller: _code,
              prefixIcon: const Icon(Icons.vpn_key_outlined),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Redeem Code', onPressed: _submit, loading: _saving),
          ],
          ),
        ),
      ),
    );
  }
}
