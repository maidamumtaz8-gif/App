import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/internship_model.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../utils/file_upload.dart';

class ApplyInternshipScreen extends StatefulWidget {
  final InternshipModel internship;
  const ApplyInternshipScreen({super.key, required this.internship});

  @override
  State<ApplyInternshipScreen> createState() => _ApplyInternshipScreenState();
}

class _ApplyInternshipScreenState extends State<ApplyInternshipScreen> {
  final _coverLetter = TextEditingController();
  String _resumeFileName = '';
  String? _resumeUrl;
  String _selectedDuration = '';
  bool _uploading = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AppState>().currentUser;
    if (user != null && user.resumeFileName.isNotEmpty) {
      _resumeFileName = user.resumeFileName;
      _resumeUrl = user.resumeUrl;
    }
  }

  @override
  void dispose() {
    _coverLetter.dispose();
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  void _submit() async {
    if (_resumeFileName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload your resume.')));
      return;
    }
    if (widget.internship.durationOptions.length > 1 && _selectedDuration.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a duration.')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await Get.find<AppState>().applyToInternship(
            internship: widget.internship,
            selectedDuration: _selectedDuration,
            resumeFileName: _resumeFileName,
            resumeUrl: _resumeUrl,
            coverLetter: _coverLetter.text.trim(),
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.offer),
              SizedBox(width: 10),
              Text('Application Sent'),
            ],
          ),
          content: Text(
              'Your application for ${widget.internship.title} has been submitted successfully.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close apply screen
                Navigator.pop(context); // close details screen
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to submit application: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Apply for',
                style: TextStyle(fontSize: 15, color: AppColors.textGrey)),
            Text(widget.internship.title,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(widget.internship.company,
                style: const TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.internship.durationOptions.isNotEmpty) ...[
                      DurationChoiceField(
                        options: widget.internship.durationOptions,
                        onChanged: (v) => _selectedDuration = v,
                      ),
                      const SizedBox(height: 20),
                    ],
                    const Text('Upload Resume *',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _uploading ? null : _pickResume,
                          icon: _uploading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.upload_file_rounded),
                          label: Text(_uploading ? 'Uploading...' : 'Choose File'),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _resumeFileName.isEmpty
                                ? 'No file chosen'
                                : _resumeFileName,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(color: AppColors.textGrey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Cover Letter (Optional)',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _coverLetter,
                      maxLines: 6,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        hintText: 'Tell us why you want this internship...',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PrimaryButton(
              label: 'Submit Application',
              onPressed: _submit,
              loading: _submitting,
            ),
          ],
        ),
      ),
    );
  }
}
