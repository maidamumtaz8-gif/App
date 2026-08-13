import 'package:flutter/material.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';
import 'package:get/get.dart';

/// Read-only: courses are created and assigned by the Admin Panel. A
/// trainer sees a course here once the admin has assigned them a student
/// on it — there's no self-service course creation or student-code
/// generation any more (student invite codes are admin-only too).
class TrainerCoursesScreen extends StatelessWidget {
  const TrainerCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        return Scaffold(
          appBar: AppBar(title: const Text('My Courses')),
          body: panel.myCourses.isEmpty
              ? const EmptyState(
                  icon: Icons.class_outlined,
                  title: 'No courses yet',
                  message:
                      'Your admin hasn\'t assigned you to a course yet. Once '
                      'they assign you a student, it\'ll show up here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  itemCount: panel.myCourses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final c = panel.myCourses[i];
                    final studentCount = panel.myEnrollments
                        .where((e) => e.courseId == c.id)
                        .length;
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
                          Text(c.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          if (c.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(c.description,
                                style:
                                    const TextStyle(color: AppColors.textGrey)),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.people_outline,
                                  size: 16, color: AppColors.textGrey),
                              const SizedBox(width: 6),
                              Text('$studentCount student(s) assigned',
                                  style: const TextStyle(
                                      color: AppColors.textGrey, fontSize: 13)),
                            ],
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
