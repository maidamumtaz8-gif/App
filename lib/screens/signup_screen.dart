import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'complete_profile_screen.dart';
import 'email_confirmation_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _code = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _agree = false;
  bool _loading = false;
  bool _googleLoading = false;

  /// 'student' or 'trainer' — picked via the segmented control below.
  String _role = 'student';

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _code.dispose();
    super.dispose();
  }

  void _signUp() async {
    final email = _email.text.trim();
    if (_fullName.text.trim().isEmpty || email.isEmpty || _password.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please fill all fields.')));
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter a valid email address.')));
      return;
    }
    if (_password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password must be at least 6 characters.')));
      return;
    }
    if (_password.text != _confirmPassword.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Passwords do not match.')));
      return;
    }
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please agree to the Terms & Conditions.')));
      return;
    }
    String code = '';
    if (_role != 'guest') {
      code = _code.text.trim();
      if (code.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Please enter your ${_role == 'student' ? 'Student' : 'Trainer'} Code.')));
        return;
      }
    }
    setState(() => _loading = true);
    try {
      final activeNow = await Get.find<AppState>().signUp(
            fullName: _fullName.text.trim(),
            email: email,
            password: _password.text,
            role: _role,
            code: code,
          );
      if (!mounted) return;
      setState(() => _loading = false);
      if (activeNow) {
        // Email confirmation is disabled on this Supabase project — there's
        // a real session immediately.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CompleteProfileScreen()),
        );
      } else {
        // Confirmation email sent, no session yet — don't pretend the user
        // is logged in (that used to cause every next request to silently
        // fail Row Level Security).
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => EmailConfirmationScreen(email: email)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e.toString().toLowerCase();
      final alreadyExists = msg.contains('already registered') ||
          msg.contains('already been registered') ||
          msg.contains('user already exists');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(alreadyExists
            ? 'That email is already registered. Try "Continue with Google" '
                'if you signed up that way, or log in with your password. '
                'If you signed up with Google and want a password too, use '
                '"Forgot password" on the login screen to set one.'
            : 'Sign up failed: $e'),
      ));
    }
  }

  void _google() async {
    setState(() => _googleLoading = true);
    try {
      await Get.find<AppState>().signInWithGoogle();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Google sign-in failed: $e')));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: 4),
              const Text('Create Account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Join Net Rider today',
                  style: TextStyle(color: AppColors.textGrey)),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('I am a',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            _roleOption('student', 'Student', Icons.school_outlined),
                            _roleOption(
                                'trainer', 'Trainer', Icons.badge_outlined),
                            _roleOption(
                                'guest', 'Guest', Icons.visibility_outlined),
                          ],
                        ),
                      ),
                      if (_role == 'guest') ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Browsing as a guest — no Student/Trainer code needed. '
                            'You can add one later from Settings if you get one.',
                            style: TextStyle(
                                color: AppColors.textGrey, fontSize: 12.5),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Full Name',
                        hint: 'Enter your full name',
                        controller: _fullName,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Email Address',
                        hint: 'Enter your email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Password',
                        hint: 'Create a password (min. 6 characters)',
                        controller: _password,
                        obscureText: _obscure1,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure1
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined),
                          onPressed: () =>
                              setState(() => _obscure1 = !_obscure1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'Confirm Password',
                        hint: 'Confirm your password',
                        controller: _confirmPassword,
                        obscureText: _obscure2,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure2
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined),
                          onPressed: () =>
                              setState(() => _obscure2 = !_obscure2),
                        ),
                      ),
                      if (_role != 'guest') ...[
                        const SizedBox(height: 16),
                        AppTextField(
                          label: _role == 'student'
                              ? 'Student Code'
                              : 'Trainer Code',
                          hint: _role == 'student'
                              ? 'Enter the code your trainer shared'
                              : 'Enter your trainer invitation code',
                          controller: _code,
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Checkbox(
                            value: _agree,
                            onChanged: (v) =>
                                setState(() => _agree = v ?? false),
                            activeColor: AppColors.primary,
                          ),
                          const Expanded(
                            child: Text('I agree to the Terms & Conditions',
                                style: TextStyle(fontSize: 13)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                          label: 'Sign Up',
                          onPressed: _signUp,
                          loading: _loading),
                      const SizedBox(height: 20),
                      Row(
                        children: const [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text('or continue with',
                                style: TextStyle(
                                    color: AppColors.textGrey, fontSize: 12)),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _socialButton('Google', Icons.g_mobiledata_rounded,
                          _google, _googleLoading),
                      const SizedBox(height: 20),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account? '),
                            GestureDetector(
                              onTap: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen()),
                              ),
                              child: const Text('Login',
                                  style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleOption(String value, String label, IconData icon) {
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

  Widget _socialButton(
      String label, IconData icon, VoidCallback onPressed, bool loading) {
    return OutlinedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox(
              width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(icon, size: 20, color: AppColors.textDark),
      label: Text(label, style: const TextStyle(color: AppColors.textDark)),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}