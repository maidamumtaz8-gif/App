import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/app_state.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';
import 'course_trainer_info_screen.dart';
import 'daily_topics_screen.dart';
import 'attendance_screen.dart';
import 'weekly_report_screen.dart';
import 'progress_history_screen.dart';
import 'weekly_feedback_screen.dart';
import 'trainer_feedback_view_screen.dart';
import 'queries_screen.dart';

class StudentPanelHomeScreen extends StatefulWidget {
  const StudentPanelHomeScreen({super.key});

  @override
  State<StudentPanelHomeScreen> createState() => _StudentPanelHomeScreenState();
}

class _StudentPanelHomeScreenState extends State<StudentPanelHomeScreen> {
  @override
  void initState() {
    super.initState();
    final panel = Get.find<PanelState>();
    if (!panel.loaded) panel.loadForCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final appState = Get.find<AppState>();
        final user = appState.currentUser;

        if (panel.isLoading && !panel.loaded) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: panel.loadForCurrentUser,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, ${user?.fullName.split(' ').first ?? 'Student'} 👋',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            panel.myCourse != null
                                ? panel.myCourse!.title
                                : 'No course assigned yet',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Text(
                        user?.initials ?? 'S',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              if (panel.hasPendingReportReminder) ...[
                const SizedBox(height: 16),
                _ReminderBanner(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const WeeklyReportScreen()),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Attendance',
                      value: '${panel.attendancePercent.toStringAsFixed(0)}%',
                      icon: Icons.event_available_outlined,
                      color: AppColors.trainingFg,
                      bg: AppColors.trainingBg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Reports',
                      value: '${panel.myWeeklyReports.length}',
                      icon: Icons.description_outlined,
                      color: AppColors.jobsFg,
                      bg: AppColors.jobsBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('My Panel',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.35,
                children: [
                  DashboardTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Course & Trainer',
                    subtitle: panel.myTrainer?.fullName ?? 'View details',
                    fg: AppColors.jobsFg,
                    bg: AppColors.jobsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CourseTrainerInfoScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.menu_book_rounded,
                    title: 'Daily Topics',
                    subtitle: '${panel.dailyTopics.length} posted',
                    fg: AppColors.trainingFg,
                    bg: AppColors.trainingBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DailyTopicsScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.event_available_outlined,
                    title: 'Attendance',
                    subtitle:
                        '${panel.attendancePercent.toStringAsFixed(0)}% present',
                    fg: AppColors.internshipsFg,
                    bg: AppColors.internshipsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AttendanceScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.fact_check_outlined,
                    title: 'Weekly Report',
                    subtitle: panel.thisWeeksReport != null
                        ? 'Submitted this week'
                        : 'Submit this week\'s',
                    fg: AppColors.certificateFg,
                    bg: AppColors.certificateBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const WeeklyReportScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.trending_up_rounded,
                    title: 'Progress History',
                    subtitle: 'Practical / Theory %',
                    fg: AppColors.trainingFg,
                    bg: AppColors.trainingBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProgressHistoryScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.rate_review_outlined,
                    title: 'Weekly Feedback',
                    subtitle: 'Rate your training',
                    fg: AppColors.jobsFg,
                    bg: AppColors.jobsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const WeeklyFeedbackScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.reviews_outlined,
                    title: 'Trainer Feedback',
                    subtitle: '${panel.feedbackFromTrainer.length} received',
                    fg: AppColors.internshipsFg,
                    bg: AppColors.internshipsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerFeedbackViewScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Queries',
                    subtitle:
                        '${panel.myQueries.where((q) => !q.isAnswered).length} open',
                    fg: AppColors.certificateFg,
                    bg: AppColors.certificateBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QueriesScreen()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _ReminderBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1D6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.internshipsFg.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.notifications_active_outlined,
                color: AppColors.internshipsFg),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Your weekly report is still pending — tap to submit it.',
                style: TextStyle(
                    color: AppColors.textDark, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.internshipsFg),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11, color: AppColors.textGrey)),
            ],
          ),
        ],
      ),
    );
  }
}
