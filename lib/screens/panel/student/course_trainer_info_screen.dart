import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class CourseTrainerInfoScreen extends StatelessWidget {
  const CourseTrainerInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final panel = Get.find<PanelState>();
    final course = panel.myCourse;
    final trainer = panel.myTrainer;

    return Scaffold(
      appBar: AppBar(title: const Text('Course & Trainer')),
      body: course == null
          ? const EmptyState(
              icon: Icons.school_outlined,
              title: 'No course yet',
              message:
                  'You are not assigned to a course yet. Contact your institute for a Student Code.',
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _sectionCard(
                  title: 'Course',
                  children: [
                    _row(Icons.menu_book_rounded, 'Title', course.title),
                    if (course.description.isNotEmpty)
                      _row(Icons.notes_rounded, 'Description',
                          course.description),
                  ],
                ),
                const SizedBox(height: 16),
                if (trainer != null)
                  _sectionCard(
                    title: 'Trainer',
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor:
                                AppColors.primary.withOpacity(0.1),
                            child: Text(trainer.initials,
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(trainer.fullName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                                if (trainer.specialization.isNotEmpty)
                                  Text(trainer.specialization,
                                      style: const TextStyle(
                                          color: AppColors.textGrey,
                                          fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _row(Icons.email_outlined, 'Email', trainer.email),
                      if (trainer.experienceYears.isNotEmpty)
                        _row(Icons.work_history_outlined, 'Experience',
                            '${trainer.experienceYears} yrs'),
                      if (trainer.bio.isNotEmpty)
                        _row(Icons.info_outline_rounded, 'About', trainer.bio),
                    ],
                  ),
              ],
            ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textGrey),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey)),
                Text(value, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
