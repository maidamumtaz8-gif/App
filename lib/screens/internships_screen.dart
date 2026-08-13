import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../models/internship_model.dart';
import '../widgets/common_widgets.dart';
import 'internship_details_screen.dart';
import 'jobs_screen.dart' show WithLoginButton;

class InternshipsScreen extends StatefulWidget {
  final bool embedded;
  const InternshipsScreen({super.key, this.embedded = false});

  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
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
                    'Please login or create an account to browse and apply for internships.',
              ).withLoginButton(context)
            : _list(context, appState);

        if (widget.embedded) return SafeArea(child: body);
        return Scaffold(
          appBar: AppBar(leading: const BackButton(), title: const Text('Internships')),
          body: body,
        );
      },
    );
  }

  Widget _list(BuildContext context, AppState appState) {
    final internships = appState.internships.where((i) {
      final matchesQuery = _query.isEmpty ||
          i.title.toLowerCase().contains(_query.toLowerCase());
      return matchesQuery;
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Internships',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search internships...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: !appState.listingsLoaded
                ? const Center(child: CircularProgressIndicator())
                : internships.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No internships found',
                        message: 'Try a different search term.',
                      )
                    : ListView.separated(
                        itemCount: internships.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        padding: const EdgeInsets.only(bottom: 20),
                        itemBuilder: (context, i) => _InternshipCard(
                          internship: internships[i],
                          applied: appState.hasAppliedToInternship(internships[i].id),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _InternshipCard extends StatelessWidget {
  final InternshipModel internship;
  final bool applied;
  const _InternshipCard({required this.internship, required this.applied});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => InternshipDetailsScreen(internship: internship)),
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
                color: AppColors.internshipsFg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.work_outline_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(internship.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(internship.company,
                      style: const TextStyle(
                          color: AppColors.textGrey, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                          internship.isRemote
                              ? Icons.wifi_rounded
                              : Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textGrey),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                            internship.isRemote ? 'Remote' : internship.location,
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
                Text(
                    internship.durationOptions.isEmpty
                        ? ''
                        : internship.durationOptions.join(' / '),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(height: 8),
                if (applied)
                  const StatusPill(label: 'Applied', color: AppColors.offer)
                else
                  const StatusPill(label: 'Unpaid', color: AppColors.internshipsFg),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
