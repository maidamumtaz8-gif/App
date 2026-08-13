import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class TrainerReportsScreen extends StatefulWidget {
  const TrainerReportsScreen({super.key});

  @override
  State<TrainerReportsScreen> createState() => _TrainerReportsScreenState();
}

class _TrainerReportsScreenState extends State<TrainerReportsScreen> {
  bool _pendingOnly = false;

  Future<void> _review(String reportId, String currentComment) async {
    final controller = TextEditingController(text: currentComment);
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Review Report'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration:
              const InputDecoration(hintText: 'Add a comment for the student'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (comment == null) return;
    try {
      await Get.find<PanelState>()
          .reviewWeeklyReport(reportId: reportId, comment: comment);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Report reviewed.')));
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
        final reports =
            _pendingOnly ? panel.pendingReports : panel.studentReports;
        return Scaffold(
          appBar: AppBar(title: const Text('Student Reports')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: !_pendingOnly,
                      onSelected: (_) => setState(() => _pendingOnly = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text('Pending (${panel.pendingReports.length})'),
                      selected: _pendingOnly,
                      onSelected: (_) => setState(() => _pendingOnly = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: reports.isEmpty
                    ? const EmptyState(
                        icon: Icons.fact_check_outlined,
                        title: 'No reports',
                        message: 'Nothing to show here yet.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: reports.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final r = reports[i];
                          final student = panel.studentById(r.studentId);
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
                                          student?.fullName ?? 'Student',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    StatusPill(
                                      label: r.isPending ? 'Pending' : 'Reviewed',
                                      color: r.isPending
                                          ? AppColors.interview
                                          : AppColors.offer,
                                    ),
                                  ],
                                ),
                                Text(
                                    'Week of ${DateFormat('d MMM yyyy').format(r.weekStart)}',
                                    style: const TextStyle(
                                        color: AppColors.textGrey, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text(
                                    'Practical ${r.practicalPercent.toStringAsFixed(0)}% · Theory ${r.theoryPercent.toStringAsFixed(0)}%'),
                                const SizedBox(height: 6),
                                Text(r.summary),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () =>
                                        _review(r.id, r.trainerComment),
                                    child: Text(
                                        r.isPending ? 'Review' : 'Edit Comment'),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
