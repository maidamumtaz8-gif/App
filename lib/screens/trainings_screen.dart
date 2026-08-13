import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../models/training_model.dart';
import '../widgets/common_widgets.dart';
import 'training_details_screen.dart';
import 'jobs_screen.dart' show WithLoginButton;

/// [embedded] = true  -> could be hosted inside a tab in the future.
/// [embedded] = false -> pushed as a standalone page (from Home/Dashboard tile).
class TrainingsScreen extends StatefulWidget {
  final bool embedded;
  const TrainingsScreen({super.key, this.embedded = false});

  @override
  State<TrainingsScreen> createState() => _TrainingsScreenState();
}

class _TrainingsScreenState extends State<TrainingsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        final body = !appState.isLoggedIn
            ? EmptyState(
                icon: Icons.lock_outline_rounded,
                title: 'Login required',
                message:
                    'Please login or create an account to browse and enroll in trainings.',
              ).withLoginButton(context)
            : _list(context, appState);

        if (widget.embedded) return SafeArea(child: body);
        return Scaffold(
          appBar: AppBar(leading: const BackButton(), title: const Text('Training')),
          body: body,
        );
      },
    );
  }

  Widget _list(BuildContext context, AppState appState) {
    final trainings = appState.trainings.where((t) {
      final matchesQuery = _query.isEmpty ||
          t.title.toLowerCase().contains(_query.toLowerCase());
      return matchesQuery;
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Training & Courses',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search trainings...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: !appState.listingsLoaded
                ? const Center(child: CircularProgressIndicator())
                : trainings.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No trainings found',
                        message: 'Try a different search term.',
                      )
                    : ListView.separated(
                        itemCount: trainings.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        padding: const EdgeInsets.only(bottom: 20),
                        itemBuilder: (context, i) => _TrainingCard(
                          training: trainings[i],
                          enrolled: appState.isEnrolledIn(trainings[i].id),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _TrainingCard extends StatelessWidget {
  final TrainingModel training;
  final bool enrolled;
  const _TrainingCard({required this.training, required this.enrolled});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TrainingDetailsScreen(training: training)),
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
                color: AppColors.trainingFg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.school_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(training.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(training.provider,
                      style: const TextStyle(
                          color: AppColors.textGrey, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.timelapse_rounded,
                          size: 14, color: AppColors.textGrey),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                            training.durationOptions.isEmpty
                                ? ''
                                : training.durationOptions.join(' / '),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textGrey)),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.laptop_mac_rounded,
                          size: 14, color: AppColors.textGrey),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(training.mode,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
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
                Text(training.price,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 8),
                if (enrolled)
                  const StatusPill(label: 'Enrolled', color: AppColors.offer),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
