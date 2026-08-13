import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class WeeklyFeedbackScreen extends StatefulWidget {
  const WeeklyFeedbackScreen({super.key});

  @override
  State<WeeklyFeedbackScreen> createState() => _WeeklyFeedbackScreenState();
}

class _WeeklyFeedbackScreenState extends State<WeeklyFeedbackScreen> {
  final _comments = TextEditingController();
  int _rating = 5;
  bool _saving = false;

  @override
  void dispose() {
    _comments.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await Get.find<PanelState>().submitWeeklyFeedback(
        rating: _rating,
        comments: _comments.text.trim(),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      _comments.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Feedback submitted.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to submit: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        return Scaffold(
          appBar: AppBar(title: const Text('Weekly Feedback')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('How was this week\'s training?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () => setState(() => _rating = star),
                    icon: Icon(
                      star <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.internshipsFg,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              AppTextField(
                label: 'Comments',
                hint: 'Anything that could be better, or went well?',
                controller: _comments,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                  label: 'Submit Feedback', onPressed: _submit, loading: _saving),
              const SizedBox(height: 28),
              const Text('History',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              if (panel.myWeeklyFeedback.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No feedback submitted yet.',
                      style: TextStyle(color: AppColors.textGrey)),
                )
              else
                ...panel.myWeeklyFeedback.map((f) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                    'Week of ${DateFormat('d MMM yyyy').format(f.weekStart)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                              Row(
                                children: List.generate(
                                    5,
                                    (i) => Icon(
                                          i < f.rating
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          size: 16,
                                          color: AppColors.internshipsFg,
                                        )),
                              ),
                            ],
                          ),
                          if (f.comments.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(f.comments),
                          ],
                        ],
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }
}
