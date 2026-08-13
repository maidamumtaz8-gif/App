import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/attendance_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class StudentDetailScreen extends StatefulWidget {
  final UserModel student;
  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  bool _markingAttendance = false;
  bool _savingFeedback = false;
  final _feedbackComments = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _feedbackComments.dispose();
    super.dispose();
  }

  Future<void> _mark(AttendanceStatus status, String courseId) async {
    setState(() => _markingAttendance = true);
    try {
      await Get.find<PanelState>().markAttendance(
        studentId: widget.student.id,
        courseId: courseId,
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Marked ${widget.student.fullName} as ${status.name} for today.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _markingAttendance = false);
    }
  }

  Future<void> _submitFeedback(String courseId) async {
    setState(() => _savingFeedback = true);
    try {
      await Get.find<PanelState>().giveFeedback(
        studentId: widget.student.id,
        courseId: courseId,
        performanceRating: _rating,
        comments: _feedbackComments.text.trim(),
      );
      if (!mounted) return;
      _feedbackComments.clear();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Weekly evaluation saved.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _savingFeedback = false);
    }
  }

  Future<void> _reviewReport(String reportId, String currentComment) async {
    final controller = TextEditingController(text: currentComment);
    final comment = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Review Report'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Add a comment for the student'),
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
        final courseId = panel.courseIdForStudent(widget.student.id);
        final course = courseId != null ? panel.courseById(courseId) : null;
        final reports = panel.studentReports
            .where((r) => r.studentId == widget.student.id)
            .toList();

        return Scaffold(
          appBar: AppBar(title: Text(widget.student.fullName)),
          body: courseId == null
              ? const EmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'No course assignment',
                  message: 'This student isn\'t enrolled in a course.',
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _card(
                      title: 'Course',
                      child: Text(course?.title ?? '—'),
                    ),
                    const SizedBox(height: 16),
                    _card(
                      title: 'Mark Today\'s Attendance',
                      child: Row(
                        children: [
                          Expanded(
                            child: _attendanceButton(
                                'Present', AppColors.offer,
                                () => _mark(AttendanceStatus.present, courseId)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _attendanceButton(
                                'Absent', AppColors.rejected,
                                () => _mark(AttendanceStatus.absent, courseId)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _attendanceButton(
                                'Leave', AppColors.interview,
                                () => _mark(AttendanceStatus.leave, courseId)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _card(
                      title: 'Weekly Evaluation & Feedback',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Performance Rating',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Row(
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              return IconButton(
                                onPressed: () => setState(() => _rating = star),
                                icon: Icon(
                                  star <= _rating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: AppColors.internshipsFg,
                                ),
                              );
                            }),
                          ),
                          AppTextField(
                            label: 'Feedback',
                            hint: 'How is this student progressing?',
                            controller: _feedbackComments,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          PrimaryButton(
                            label: 'Save Evaluation',
                            loading: _savingFeedback,
                            onPressed: () => _submitFeedback(courseId),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Weekly Reports',
                        style:
                            TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    if (reports.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('No reports submitted yet.',
                            style: TextStyle(color: AppColors.textGrey)),
                      )
                    else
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
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                          'Week of ${DateFormat('d MMM yyyy').format(r.weekStart)}',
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
                                const SizedBox(height: 6),
                                Text(
                                    'Practical ${r.practicalPercent.toStringAsFixed(0)}% · Theory ${r.theoryPercent.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                        color: AppColors.textGrey, fontSize: 13)),
                                const SizedBox(height: 6),
                                Text(r.summary),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => _reviewReport(
                                        r.id, r.trainerComment),
                                    child: Text(
                                        r.isPending ? 'Review' : 'Edit Comment'),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
        );
      },
    );
  }

  Widget _card({required String title, required Widget child}) {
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
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _attendanceButton(String label, Color color, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: _markingAttendance ? null : onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
