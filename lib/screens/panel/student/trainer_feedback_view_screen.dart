import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class TrainerFeedbackViewScreen extends StatelessWidget {
  const TrainerFeedbackViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final items = panel.feedbackFromTrainer;
        return Scaffold(
          appBar: AppBar(title: const Text('Trainer Feedback')),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.reviews_outlined,
                  title: 'No feedback yet',
                  message:
                      'Your trainer hasn\'t left a weekly evaluation yet.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final f = items[i];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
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
                                          i < f.performanceRating
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          size: 16,
                                          color: AppColors.internshipsFg,
                                        )),
                              ),
                            ],
                          ),
                          if (f.comments.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(f.comments, style: const TextStyle(height: 1.4)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
