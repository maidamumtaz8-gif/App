import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class TrainerQueriesScreen extends StatefulWidget {
  const TrainerQueriesScreen({super.key});

  @override
  State<TrainerQueriesScreen> createState() => _TrainerQueriesScreenState();
}

class _TrainerQueriesScreenState extends State<TrainerQueriesScreen> {
  Future<void> _reply(String queryId, String existing) async {
    final controller = TextEditingController(text: existing);
    final reply = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reply to Student'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Type your reply'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Send')),
        ],
      ),
    );
    if (reply == null || reply.isEmpty) return;
    try {
      await Get.find<PanelState>().replyToQuery(queryId: queryId, reply: reply);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reply sent.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final queries = panel.studentQueries;
        return Scaffold(
          appBar: AppBar(title: const Text('Student Queries')),
          body: queries.isEmpty
              ? const EmptyState(
                  icon: Icons.help_outline_rounded,
                  title: 'No queries',
                  message: 'Your students haven\'t raised any queries yet.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: queries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final q = queries[i];
                    final student = panel.studentById(q.studentId);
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
                                    '${student?.fullName ?? 'Student'} · ${q.subject}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                              StatusPill(
                                label: q.isAnswered ? 'Answered' : 'Open',
                                color: q.isAnswered
                                    ? AppColors.offer
                                    : AppColors.interview,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(q.message,
                              style: const TextStyle(color: AppColors.textGrey)),
                          if (q.isAnswered) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.scaffold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('You: ${q.reply}',
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic)),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _reply(q.id, q.reply),
                              child: Text(q.isAnswered ? 'Edit Reply' : 'Reply'),
                            ),
                          ),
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
