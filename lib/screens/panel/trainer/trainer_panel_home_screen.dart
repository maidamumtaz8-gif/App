import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/app_state.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';
import 'trainer_profile_screen.dart';
import 'trainer_courses_screen.dart';
import 'trainer_students_screen.dart';
import 'daily_topic_post_screen.dart';
import 'trainer_reports_screen.dart';
import 'trainer_queries_screen.dart';

class TrainerPanelHomeScreen extends StatefulWidget {
  const TrainerPanelHomeScreen({super.key});

  @override
  State<TrainerPanelHomeScreen> createState() => _TrainerPanelHomeScreenState();
}

class _TrainerPanelHomeScreenState extends State<TrainerPanelHomeScreen> {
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

        final needsProfile =
            user != null && user.specialization.isEmpty && user.bio.isEmpty;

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
                            'Hi, ${user?.fullName.split(' ').first ?? 'Trainer'} 👋',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${panel.myCourses.length} course(s) · ${panel.myStudents.length} student(s)',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TrainerProfileScreen()),
                      ),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Text(
                          user?.initials ?? 'T',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (needsProfile) ...[
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const TrainerProfileScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1D6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.internshipsFg.withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.badge_outlined,
                            color: AppColors.internshipsFg),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                              'Complete your trainer profile so students can see it.',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        Icon(Icons.chevron_right_rounded,
                            color: AppColors.internshipsFg),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Pending Reports',
                      value: '${panel.pendingReports.length}',
                      icon: Icons.pending_actions_outlined,
                      color: AppColors.internshipsFg,
                      bg: AppColors.internshipsBg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Open Queries',
                      value:
                          '${panel.studentQueries.where((q) => !q.isAnswered).length}',
                      icon: Icons.help_outline_rounded,
                      color: AppColors.certificateFg,
                      bg: AppColors.certificateBg,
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
                    icon: Icons.class_outlined,
                    title: 'My Courses',
                    subtitle: '${panel.myCourses.length} course(s)',
                    fg: AppColors.jobsFg,
                    bg: AppColors.jobsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerCoursesScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.groups_outlined,
                    title: 'My Students',
                    subtitle: '${panel.myStudents.length} assigned',
                    fg: AppColors.trainingFg,
                    bg: AppColors.trainingBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerStudentsScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.menu_book_rounded,
                    title: 'Daily Topic',
                    subtitle: 'Post today\'s topic',
                    fg: AppColors.internshipsFg,
                    bg: AppColors.internshipsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DailyTopicPostScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.fact_check_outlined,
                    title: 'Student Reports',
                    subtitle: '${panel.pendingReports.length} pending',
                    fg: AppColors.certificateFg,
                    bg: AppColors.certificateBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerReportsScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Student Queries',
                    subtitle:
                        '${panel.studentQueries.where((q) => !q.isAnswered).length} open',
                    fg: AppColors.jobsFg,
                    bg: AppColors.jobsBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerQueriesScreen()),
                    ),
                  ),
                  DashboardTile(
                    icon: Icons.badge_outlined,
                    title: 'My Profile',
                    subtitle: 'Edit trainer profile',
                    fg: AppColors.trainingFg,
                    bg: AppColors.trainingBg,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TrainerProfileScreen()),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
