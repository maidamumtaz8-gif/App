import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class ProgressHistoryScreen extends StatelessWidget {
  const ProgressHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final reports = panel.myWeeklyReports;
        final avgPractical = reports.isEmpty
            ? 0.0
            : reports.map((r) => r.practicalPercent).reduce((a, b) => a + b) /
                reports.length;
        final avgTheory = reports.isEmpty
            ? 0.0
            : reports.map((r) => r.theoryPercent).reduce((a, b) => a + b) /
                reports.length;

        return Scaffold(
          appBar: AppBar(title: const Text('Progress History')),
          body: reports.isEmpty
              ? const EmptyState(
                  icon: Icons.trending_up_rounded,
                  title: 'No progress yet',
                  message:
                      'Submit your first weekly report to start tracking your progress.',
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _avgCard('Avg. Practical',
                              avgPractical, AppColors.jobsFg, AppColors.jobsBg),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _avgCard('Avg. Theory', avgTheory,
                              AppColors.trainingFg, AppColors.trainingBg),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_available_outlined,
                              color: AppColors.internshipsFg),
                          const SizedBox(width: 10),
                          Text(
                              'Attendance: ${panel.attendancePercent.toStringAsFixed(0)}%',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Weekly Timeline',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...reports.map((r) => Container(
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
                              Text(
                                  'Week of ${DateFormat('d MMM yyyy').format(r.weekStart)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              _bar('Practical', r.practicalPercent,
                                  AppColors.jobsFg),
                              const SizedBox(height: 6),
                              _bar('Theory', r.theoryPercent,
                                  AppColors.trainingFg),
                            ],
                          ),
                        )),
                  ],
                ),
        );
      },
    );
  }

  Widget _avgCard(String label, double value, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${value.toStringAsFixed(0)}%',
              style: TextStyle(
                  color: fg, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: fg, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _bar(String label, double percent, Color color) {
    return Row(
      children: [
        SizedBox(
            width: 62,
            child: Text(label, style: const TextStyle(fontSize: 12))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${percent.toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
