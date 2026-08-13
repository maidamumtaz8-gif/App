import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  final _summary = TextEditingController();

  // Values are percentages from 0 to 100.
  double _practical = 50;
  double _theory = 50;

  bool _saving = false;

  @override
  void dispose() {
    _summary.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final panel = Get.find<PanelState>();

    if (panel.myCourse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You\'re not enrolled in a course yet — ask your trainer to enroll you before submitting a report.',
          ),
        ),
      );
      return;
    }

    if (_summary.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please add a short summary of this week\'s work.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await panel.submitWeeklyReport(
        practicalPercent: _practical,
        theoryPercent: _theory,
        summary: _summary.text.trim(),
      );

      if (!mounted) return;

      setState(() => _saving = false);
      _summary.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weekly report submitted.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final already = panel.thisWeeksReport;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Weekly Report'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (already == null) ...[
                const Text(
                  'This Week',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                // ----------------------------------------------------------
                // PRACTICAL PERCENTAGE
                // ----------------------------------------------------------
                Text(
                  'Practical %: ${_practical.round()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Slider(
                  value: _practical,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_practical.round()}%',
                  activeColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() {
                      _practical = value;
                    });
                  },
                ),

                // ----------------------------------------------------------
                // THEORY PERCENTAGE
                // ----------------------------------------------------------
                Text(
                  'Theory %: ${_theory.round()}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Slider(
                  value: _theory,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_theory.round()}%',
                  activeColor: AppColors.primary,
                  onChanged: (value) {
                    setState(() {
                      _theory = value;
                    });
                  },
                ),

                const SizedBox(height: 8),

                // ----------------------------------------------------------
                // SUMMARY
                // ----------------------------------------------------------
                AppTextField(
                  label: 'Summary',
                  hint: 'What did you work on this week?',
                  controller: _summary,
                  maxLines: 4,
                ),

                const SizedBox(height: 16),

                // ----------------------------------------------------------
                // SUBMIT
                // ----------------------------------------------------------
                PrimaryButton(
                  label: 'Submit Report',
                  onPressed: _submit,
                  loading: _saving,
                ),

                const SizedBox(height: 28),
              ] else ...[
                // ----------------------------------------------------------
                // ALREADY SUBMITTED
                // ----------------------------------------------------------
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F6E8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.offer,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You\'ve already submitted this week\'s report.',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],

              // ------------------------------------------------------------
              // HISTORY
              // ------------------------------------------------------------
              const Text(
                'History',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 12),

              if (panel.myWeeklyReports.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No reports submitted yet.',
                    style: TextStyle(
                      color: AppColors.textGrey,
                    ),
                  ),
                )
              else
                ...panel.myWeeklyReports.map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --------------------------------------------------
                        // REPORT HEADER
                        // --------------------------------------------------
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Week of ${DateFormat('d MMM yyyy').format(r.weekStart)}',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            StatusPill(
                              label: r.isPending
                                  ? 'Pending'
                                  : 'Reviewed',
                              color: r.isPending
                                  ? AppColors.interview
                                  : AppColors.offer,
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // --------------------------------------------------
                        // PERCENTAGES
                        // --------------------------------------------------
                        Text(
                          'Practical ${r.practicalPercent.toStringAsFixed(0)}% · '
                          'Theory ${r.theoryPercent.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 6),

                        // --------------------------------------------------
                        // SUMMARY
                        // --------------------------------------------------
                        Text(r.summary),

                        // --------------------------------------------------
                        // TRAINER COMMENT
                        // --------------------------------------------------
                        if (r.trainerComment.isNotEmpty) ...[
                          const SizedBox(height: 10),

                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.scaffold,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Trainer: ${r.trainerComment}',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}