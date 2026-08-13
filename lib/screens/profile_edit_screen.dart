import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/location_picker.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final _fullName = TextEditingController(
      text: Get.find<AppState>().currentUser?.fullName ?? '');
  late final _phone = TextEditingController(
      text: Get.find<AppState>().currentUser?.phone ?? '');
  late final _location = TextEditingController(
      text: Get.find<AppState>().currentUser?.location ?? '');

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _location.dispose();
    super.dispose();
  }

  void _save() async {
    final appState = Get.find<AppState>();
    try {
      await appState.completeProfile(
        fullName: _fullName.text.trim(),
        phone: _phone.text.trim(),
        dob: appState.currentUser?.dob ?? '',
        location: _location.text.trim(),
        resumeFileName: appState.currentUser?.resumeFileName ?? '',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to update profile: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final email = appState.currentUser?.email ?? '';
        return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Edit Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      controller: _fullName,
                    ),
                    const SizedBox(height: 16),
                    Text('Email Address',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(email,
                          style: const TextStyle(color: AppColors.textGrey)),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Phone Number',
                      hint: 'Enter your phone number',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () async {
                        final picked =
                            await pickLocation(context, initialQuery: _location.text.trim());
                        if (picked != null && picked.isNotEmpty) {
                          setState(() => _location.text = picked);
                        }
                      },
                      child: AbsorbPointer(
                        child: AppTextField(
                          label: 'Location',
                          hint: 'Select your location',
                          controller: _location,
                          suffixIcon: const Icon(Icons.location_on_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PrimaryButton(label: 'Save Changes', onPressed: _save),
          ],
        ),
      ),
    );
      },
    );
  }
}
