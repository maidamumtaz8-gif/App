import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/internship_model.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'apply_internship_screen.dart';

class InternshipDetailsScreen extends StatelessWidget {
  final InternshipModel internship;
  const InternshipDetailsScreen({super.key, required this.internship});

  @override
  Widget build(BuildContext context) {
    final expired = internship.isExpired;
    return GetBuilder<AppState>(
      builder: (appState) {
        final applied = appState.hasAppliedToInternship(internship.id);
        return Scaffold(
          appBar: AppBar(leading: const BackButton()),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.internshipsFg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.work_outline_rounded,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(internship.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(internship.company,
                            style: const TextStyle(color: AppColors.textGrey)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                                internship.isRemote
                                    ? Icons.wifi_rounded
                                    : Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.textGrey),
                            const SizedBox(width: 2),
                            Text(internship.isRemote ? 'Remote' : internship.location,
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textGrey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  StatusPill(label: internship.internshipType, color: AppColors.internshipsFg),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill(label: internship.employmentType, color: AppColors.jobsFg),
                  if (expired)
                    const StatusPill(label: 'Deadline passed', color: AppColors.rejected),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _statColumn(Icons.timelapse_rounded, 'Duration',
                          internship.durationOptions.isEmpty
                              ? '-'
                              : internship.durationOptions.join(' / ')),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statColumn(Icons.access_time_rounded, 'Posted',
                          timeAgo(internship.postedDate)),
                    ),
                    Container(width: 1, height: 40, color: AppColors.border),
                    Expanded(
                      child: _statColumn(
                          Icons.event_busy_rounded,
                          'Deadline',
                          '${internship.applicationDeadline.day}/${internship.applicationDeadline.month}/${internship.applicationDeadline.year}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Internship Description',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(internship.description,
                  style: const TextStyle(color: AppColors.textGrey, height: 1.5)),
              const SizedBox(height: 20),
              const Text('Requirements',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...internship.requirements.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.circle,
                            size: 6, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(r,
                            style: const TextStyle(
                                color: AppColors.textGrey, height: 1.4)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: expired
                    ? 'Applications Closed'
                    : applied
                        ? 'Already Applied'
                        : 'Apply Now',
                onPressed: (expired || applied)
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  ApplyInternshipScreen(internship: internship)),
                        ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.internshipsFg, size: 20),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
        const SizedBox(height: 2),
        Text(value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}
