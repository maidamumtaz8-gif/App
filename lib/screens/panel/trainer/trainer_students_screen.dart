import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';
import 'student_detail_screen.dart';

class TrainerStudentsScreen extends StatelessWidget {
  const TrainerStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final students = panel.myStudents;
        return Scaffold(
          appBar: AppBar(title: const Text('My Students')),
          body: students.isEmpty
              ? const EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No students yet',
                  message:
                      'Generate a Student Code from My Courses and share it to get your first student.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final s = students[i];
                    final courseId = panel.courseIdForStudent(s.id);
                    final course =
                        courseId != null ? panel.courseById(courseId) : null;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => StudentDetailScreen(student: s)),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              child: Text(s.initials,
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.fullName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text(course?.title ?? s.email,
                                      style: const TextStyle(
                                          color: AppColors.textGrey,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                color: AppColors.textGrey),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
