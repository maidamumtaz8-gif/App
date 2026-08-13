import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/main_nav_shell.dart';
import '../widgets/location_picker.dart';
import '../utils/file_upload.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  late final _fullName = TextEditingController(
      text: Get.find<AppState>().currentUser?.fullName ?? '');
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _location = TextEditingController();
  String _resumeFileName = '';
  String? _resumeUrl;
  bool _uploading = false;
  bool _saving = false;

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _dob.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickResume() async {
    setState(() => _uploading = true);
    try {
      final picked = await pickFile(extensions: const ['pdf', 'doc', 'docx']);
      if (picked == null) {
        setState(() => _uploading = false);
        return;
      }
      final url = await Get.find<AppState>().uploadFile(
        bucket: 'resumes',
        fileName: picked.name,
        bytes: picked.bytes,
      );
      if (!mounted) return;
      setState(() {
        _resumeFileName = picked.name;
        _resumeUrl = url;
        _uploading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${picked.name} uploaded.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  void _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dob.text = '${picked.day}/${picked.month}/${picked.year}';
      setState(() {});
    }
  }

  void _pickLocation() async {
    final picked = await pickLocation(context, initialQuery: _location.text.trim());
    if (picked != null && picked.isNotEmpty) {
      _location.text = picked;
      setState(() {});
    }
  }

  void _saveAndContinue() async {
    if (_fullName.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter your full name.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await Get.find<AppState>().completeProfile(
            fullName: _fullName.text.trim(),
            phone: _phone.text.trim(),
            dob: _dob.text.trim(),
            location: _location.text.trim(),
            resumeFileName: _resumeFileName,
            resumeUrl: _resumeUrl,
          );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavShell()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save profile: $e')));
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
              Row(
                children: List.generate(4, (i) {
                  final active = i == 0;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? AppColors.primary : AppColors.border,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              const Text('Complete Your Profile',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Help us know you better',
                  style: TextStyle(color: AppColors.textGrey)),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE5E7EB),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person,
                                size: 46, color: AppColors.textGrey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppTextField(
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          controller: _fullName,
                        ),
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
                        onTap: _pickDob,
                        child: AbsorbPointer(
                          child: AppTextField(
                            label: 'Date of Birth',
                            hint: 'Select your date of birth',
                            controller: _dob,
                            suffixIcon: const Icon(Icons.calendar_today_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _pickLocation,
                        child: AbsorbPointer(
                          child: AppTextField(
                            label: 'Location',
                            hint: 'Select your location',
                            controller: _location,
                            suffixIcon: const Icon(Icons.location_on_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Upload Resume (Optional)',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark)),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _uploading ? null : _pickResume,
                            icon: _uploading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.upload_file_rounded),
                            label: Text(
                                _uploading ? 'Uploading...' : 'Upload File'),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (_resumeFileName.isNotEmpty)
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: AppColors.offer, size: 16),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(_resumeFileName,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: AppColors.textGrey)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      PrimaryButton(
                          label: 'Save & Continue',
                          onPressed: _saveAndContinue,
                          loading: _saving),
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
}
