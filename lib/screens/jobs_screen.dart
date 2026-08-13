import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../models/job_model.dart';
import '../widgets/common_widgets.dart';
import 'job_details_screen.dart';
import 'login_screen.dart';

/// [embedded] = true  -> used as the "Explore" tab inside MainNavShell.
/// [embedded] = false -> pushed as a standalone page (e.g. from Home tile).
class JobsScreen extends StatefulWidget {
  final bool embedded;
  const JobsScreen({super.key, required this.embedded});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final body = !appState.isLoggedIn
            ? _loginGate(context)
            : _jobsList(context);

        if (widget.embedded) {
          return SafeArea(child: body);
        }
        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('Jobs'),
          ),
          body: body,
        );
      },
    );
  }

  Widget _loginGate(BuildContext context) {
    return EmptyState(
      icon: Icons.lock_outline_rounded,
      title: 'Login required',
      message: 'Please login or create an account to browse and apply for jobs.',
    ).withLoginButton(context);
  }

  Widget _jobsList(BuildContext context) {
    final appState = Get.find<AppState>();
    final jobs = appState.jobs.where((job) {
      final matchesQuery = _query.isEmpty ||
          job.title.toLowerCase().contains(_query.toLowerCase());
      return matchesQuery;
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jobs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search jobs...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: !appState.listingsLoaded
                ? const Center(child: CircularProgressIndicator())
                : jobs.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No jobs found',
                        message: 'Try a different search term.',
                      )
                    : ListView.separated(
                        itemCount: jobs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        padding: const EdgeInsets.only(bottom: 20),
                        itemBuilder: (context, i) => _JobCard(job: jobs[i]),
                      ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final JobModel job;
  const _JobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.business_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                          job.isRemote
                              ? Icons.wifi_rounded
                              : Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textGrey),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(job.isRemote ? 'Remote' : job.location,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(timeAgo(job.postedDate),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(height: 8),
                StatusPill(label: job.employmentType, color: AppColors.jobsFg),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension WithLoginButton on EmptyState {
  Widget withLoginButton(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            this,
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: PrimaryButton(
                label: 'Login / Sign Up',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
