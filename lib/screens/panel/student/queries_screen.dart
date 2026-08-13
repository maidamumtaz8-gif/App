import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class QueriesScreen extends StatefulWidget {
  const QueriesScreen({super.key});

  @override
  State<QueriesScreen> createState() => _QueriesScreenState();
}

class _QueriesScreenState extends State<QueriesScreen> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_subject.text.trim().isEmpty || _message.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in subject and message.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await Get.find<PanelState>().submitQuery(
        subject: _subject.text.trim(),
        message: _message.text.trim(),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      _subject.clear();
      _message.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Query submitted.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to submit: $e')));
    }
  }

  void _showNewQuerySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20),
        child: StatefulBuilder(
          builder: (context, setSheetState) => SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Raise a Query',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Subject', hint: 'Short title', controller: _subject),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Message',
                hint: 'Describe your problem or question',
                controller: _message,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Send to Trainer',
                loading: _saving,
                onPressed: () async {
                  await _submit();
                  if (mounted) Navigator.pop(context);
                },
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final queries = panel.myQueries;
        return Scaffold(
          appBar: AppBar(title: const Text('Queries')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showNewQuerySheet,
            backgroundColor: const Color.fromARGB(255, 235, 236, 239),
            icon: const Icon(Icons.add),
            label: const Text('New Query'),
          ),
          body: queries.isEmpty
              ? const EmptyState(
                  icon: Icons.help_outline_rounded,
                  title: 'No queries yet',
                  message:
                      'Raise a query if you have a problem or question for your trainer.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                  itemCount: queries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final q = queries[i];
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(q.subject,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                              StatusPill(
                                label: q.isAnswered ? 'Answered' : 'Open',
                                color: q.isAnswered
                                    ? AppColors.offer
                                    : AppColors.interview,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(q.message,
                              style: const TextStyle(color: AppColors.textGrey)),
                          if (q.isAnswered) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.scaffold,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('Trainer: ${q.reply}',
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic)),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
