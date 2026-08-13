import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/attendance_model.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final records = panel.myAttendance;
        return Scaffold(
          appBar: AppBar(title: const Text('Attendance')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat('Present',
                          records
                              .where((a) => a.status == AttendanceStatus.present)
                              .length
                              .toString()),
                      _stat('Absent',
                          records
                              .where((a) => a.status == AttendanceStatus.absent)
                              .length
                              .toString()),
                      _stat('Leave',
                          records
                              .where((a) => a.status == AttendanceStatus.leave)
                              .length
                              .toString()),
                      _stat('Overall',
                          '${panel.attendancePercent.toStringAsFixed(0)}%'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: records.isEmpty
                    ? const EmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'No attendance yet',
                        message:
                            'Your trainer hasn\'t marked any attendance for you yet.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: records.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final a = records[i];
                          final config = _statusConfig(a.status);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Icon(config.$2, color: config.$1, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                      DateFormat('EEEE, d MMM yyyy')
                                          .format(a.date)),
                                ),
                                StatusPill(label: config.$3, color: config.$1),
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

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }

  (Color, IconData, String) _statusConfig(AttendanceStatus s) {
    switch (s) {
      case AttendanceStatus.present:
        return (AppColors.offer, Icons.check_circle_outline_rounded, 'Present');
      case AttendanceStatus.absent:
        return (AppColors.rejected, Icons.cancel_outlined, 'Absent');
      case AttendanceStatus.leave:
        return (AppColors.interview, Icons.event_busy_outlined, 'Leave');
    }
  }
}
