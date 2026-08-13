import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class DailyTopicsScreen extends StatelessWidget {
  const DailyTopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final topics = panel.dailyTopics;
        return Scaffold(
          appBar: AppBar(title: const Text('Daily Topics')),
          body: topics.isEmpty
              ? const EmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'No topics yet',
                  message:
                      'Your trainer hasn\'t posted a daily topic yet. Check back after your next session.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: topics.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final t = topics[i];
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
                                child: Text(t.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                              ),
                              StatusPill(
                                label:
                                    DateFormat('d MMM').format(t.topicDate),
                                color: AppColors.trainingFg,
                                bgColor: AppColors.trainingBg,
                              ),
                            ],
                          ),
                          if (t.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(t.description,
                                style: const TextStyle(
                                    color: AppColors.textGrey, height: 1.4)),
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
