import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/app_state.dart';
import '../models/application_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key});

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  ApplicationStatus? _selected; // null = "Applied" tab shows all... see below

  static const _tabs = [
    ('Applied', null),
    ('Interview', ApplicationStatus.interview),
    ('Offer', ApplicationStatus.offer),
    ('Rejected', ApplicationStatus.rejected),
  ];

  int _tabIndex = 0;

  Color _statusColor(ApplicationStatus s) {
    switch (s) {
      case ApplicationStatus.applied:
        return AppColors.applied;
      case ApplicationStatus.interview:
        return AppColors.interview;
      case ApplicationStatus.offer:
        return AppColors.offer;
      case ApplicationStatus.rejected:
        return AppColors.rejected;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppState>(
      builder: (appState) {
        // "Applied" tab (index 0) shows every application ever submitted.
        // Other tabs filter by their specific status.
        final filtered = _tabIndex == 0
            ? appState.applications
            : appState.applicationsWithStatus(_tabs[_tabIndex].$2);

        return _buildBody(context, appState, filtered);
      },
    );
  }

  Widget _buildBody(
      BuildContext context, AppState appState, List<ApplicationModel> filtered) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('My Applications'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final selected = i == _tabIndex;
                  final count = i == 0
                      ? appState.applicationCount
                      : appState.applicationsWithStatus(_tabs[i].$2).length;
                  return ChoiceChip(
                    label: Text('${_tabs[i].$1} ($count)'),
                    selected: selected,
                    onSelected: (_) => setState(() => _tabIndex = i),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                          color:
                              selected ? AppColors.primary : AppColors.border),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: appState.applicationCount == 0
                ? const EmptyState(
                    icon: Icons.work_outline_rounded,
                    title: 'No applications yet',
                    message:
                        'Jobs you apply to will show up here so you can track their status.',
                  )
                : filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.filter_list_off_rounded,
                        title: 'Nothing in ${_tabs[_tabIndex].$1}',
                        message:
                            'You have no applications with this status yet.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final app = filtered[i];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.business_rounded,
                                      color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(app.job.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(app.job.company,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textGrey)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Applied on ${app.appliedDate.day}/${app.appliedDate.month}/${app.appliedDate.year}',
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textGrey),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusPill(
                                  label: app.status.label,
                                  color: _statusColor(app.status),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
