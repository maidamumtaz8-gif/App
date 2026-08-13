import 'package:flutter/material.dart';
import '../models/job_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'apply_job_screen.dart';

class JobDetailsScreen extends StatelessWidget {
  final JobModel job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final expired = job.isExpired;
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
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.business_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(job.company,
                        style: const TextStyle(color: AppColors.textGrey)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                            job.isRemote
                                ? Icons.wifi_rounded
                                : Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.textGrey),
                        const SizedBox(width: 2),
                        Text(job.isRemote ? 'Remote' : job.location,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                      ],
                    ),
                  ],
                ),
              ),
              StatusPill(label: job.employmentType, color: AppColors.jobsFg),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (expired) const StatusPill(label: 'Deadline passed', color: AppColors.rejected),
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
                  child: _statColumn(
                      Icons.timelapse_rounded, 'Experience', job.experience),
                ),
                Container(width: 1, height: 40, color: AppColors.border),
                Expanded(
                  child: _statColumn(Icons.access_time_rounded, 'Posted',
                      timeAgo(job.postedDate)),
                ),
                Container(width: 1, height: 40, color: AppColors.border),
                Expanded(
                  child: _statColumn(
                      Icons.event_busy_rounded,
                      'Deadline',
                      '${job.applicationDeadline.day}/${job.applicationDeadline.month}/${job.applicationDeadline.year}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Job Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(job.description,
              style: const TextStyle(color: AppColors.textGrey, height: 1.5)),
          const SizedBox(height: 20),
          const Text('Skills Required',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...job.skillsRequired.map(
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
            label: expired ? 'Applications Closed' : 'Apply Now',
            onPressed: expired
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ApplyJobScreen(job: job)),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _statColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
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
