import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/training_model.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TrainingDetailsScreen extends StatefulWidget {
  final TrainingModel training;
  const TrainingDetailsScreen({super.key, required this.training});

  @override
  State<TrainingDetailsScreen> createState() => _TrainingDetailsScreenState();
}

class _TrainingDetailsScreenState extends State<TrainingDetailsScreen> {
  bool _enrolling = false;
  String _selectedDuration = '';

  Future<void> _enroll() async {
    if (widget.training.durationOptions.length > 1 && _selectedDuration.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a duration.')));
      return;
    }
    setState(() => _enrolling = true);
    try {
      await Get.find<AppState>()
          .enrollInTraining(widget.training, selectedDuration: _selectedDuration);
      if (!mounted) return;
      setState(() => _enrolling = false);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.offer),
              SizedBox(width: 10),
              Text('Enrolled'),
            ],
          ),
          content: Text(
              'You have been enrolled in ${widget.training.title}. You can track it from your dashboard.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _enrolling = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not enroll: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final training = widget.training;
    return GetBuilder<AppState>(
      builder: (appState) {
        final enrolled = appState.isEnrolledIn(training.id);
        return Scaffold(
          appBar: AppBar(leading: const BackButton()),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.trainingFg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.school_rounded,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(training.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(training.provider,
                            style: const TextStyle(color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                  StatusPill(label: training.level, color: AppColors.trainingFg),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _statColumn(
                          Icons.timelapse_rounded,
                          'Duration',
                          training.durationOptions.isEmpty
                              ? '-'
                              : training.durationOptions.join(' / ')),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statColumn(
                          Icons.laptop_mac_rounded, 'Mode', training.mode),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statColumn(
                          Icons.payments_outlined, 'Price', training.price),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('About this Training',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(training.description,
                  style: const TextStyle(color: AppColors.textGrey, height: 1.5)),
              const SizedBox(height: 20),
              const Text('Curriculum',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...training.curriculum.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.trainingBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('${e.key + 1}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.trainingFg)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(e.value,
                                style: const TextStyle(
                                    color: AppColors.textGrey, height: 1.4)),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 20),
              if (!enrolled && training.durationOptions.isNotEmpty) ...[
                DurationChoiceField(
                  options: training.durationOptions,
                  onChanged: (v) => setState(() => _selectedDuration = v),
                ),
                const SizedBox(height: 16),
              ],
              PrimaryButton(
                label: enrolled ? 'Already Enrolled' : 'Enroll Now',
                onPressed: enrolled ? null : _enroll,
                loading: _enrolling,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.trainingFg, size: 20),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
        const SizedBox(height: 2),
        Text(value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}
