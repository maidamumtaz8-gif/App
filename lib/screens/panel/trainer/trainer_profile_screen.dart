import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../providers/app_state.dart';
import '../../../widgets/common_widgets.dart';

class TrainerProfileScreen extends StatefulWidget {
  const TrainerProfileScreen({super.key});

  @override
  State<TrainerProfileScreen> createState() => _TrainerProfileScreenState();
}

class _TrainerProfileScreenState extends State<TrainerProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _specialization;
  late final TextEditingController _experience;
  late final TextEditingController _bio;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<AppState>().currentUser;
    _name = TextEditingController(text: user?.fullName ?? '');
    _specialization = TextEditingController(text: user?.specialization ?? '');
    _experience = TextEditingController(text: user?.experienceYears ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _specialization.dispose();
    _experience.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final appState = Get.find<AppState>();
    final user = appState.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.from('profiles').update({
        'full_name': _name.text.trim(),
        'specialization': _specialization.text.trim(),
        'experience_years': _experience.text.trim(),
        'bio': _bio.text.trim(),
      }).eq('id', user.id);
      user.fullName = _name.text.trim();
      user.specialization = _specialization.text.trim();
      user.experienceYears = _experience.text.trim();
      user.bio = _bio.text.trim();
      appState.update();
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trainer Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(
              label: 'Full Name', hint: 'Your name', controller: _name),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Specialization',
            hint: 'e.g. Two-Wheeler Riding, Traffic Safety',
            controller: _specialization,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Experience (years)',
            hint: 'e.g. 5',
            controller: _experience,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'About / Bio',
            hint: 'A short introduction shown to your students',
            controller: _bio,
            maxLines: 4,
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Save Profile', onPressed: _save, loading: _saving),
        ],
      ),
    );
  }
}
