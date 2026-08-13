import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/course_model.dart';
import '../../../models/daily_topic_model.dart';
import '../../../providers/panel_state.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common_widgets.dart';

class DailyTopicPostScreen extends StatefulWidget {
  const DailyTopicPostScreen({super.key});

  @override
  State<DailyTopicPostScreen> createState() => _DailyTopicPostScreenState();
}

class _DailyTopicPostScreenState extends State<DailyTopicPostScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  CourseModel? _selectedCourse;

  bool _posting = false;
  bool _loadingTopics = false;

  List<DailyTopicModel> _topicsForCourse = [];

  String? _loadedCourseId;
  String? _loadingCourseId;

  String? _topicsError;

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  // ================================================================
  // LOAD TOPICS
  // ================================================================

  Future<void> _loadTopics(String courseId) async {
    // Prevent duplicate requests for the same course.
    if (_loadingCourseId == courseId) {
      return;
    }

    if (!mounted) return;

    setState(() {
      _loadingTopics = true;
      _loadingCourseId = courseId;
      _topicsError = null;
      _topicsForCourse = [];
    });

    try {
      final rows = await _supabase
          .from('daily_topics')
          .select()
          .eq('course_id', courseId)
          .order('topic_date', ascending: false);

      final topics = (rows as List)
          .map(
            (row) => DailyTopicModel.fromMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _topicsForCourse = topics;
        _loadedCourseId = courseId;
        _topicsError = null;
      });
    } catch (e) {
      debugPrint('Daily topics load error: $e');

      if (!mounted) return;

      setState(() {
        _topicsForCourse = [];
        _topicsError = e.toString();
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _loadingTopics = false;
        _loadingCourseId = null;
      });
    }
  }

  // ================================================================
  // SELECT COURSE
  // ================================================================

  void _selectInitialCourse(List<CourseModel> courses) {
    if (courses.isEmpty) {
      if (_selectedCourse != null) {
        setState(() {
          _selectedCourse = null;
          _topicsForCourse = [];
          _loadedCourseId = null;
        });
      }
      return;
    }

    // Keep currently selected course if it still exists.
    if (_selectedCourse != null) {
      final stillExists = courses.any(
        (course) => course.id == _selectedCourse!.id,
      );

      if (stillExists) {
        return;
      }
    }

    // PanelState orders courses by created_at DESC,
    // so the first course is the latest course.
    final latestCourse = courses.first;

    setState(() {
      _selectedCourse = latestCourse;
      _topicsForCourse = [];
      _loadedCourseId = null;
    });

    _loadTopics(latestCourse.id);
  }

  void _changeCourse(CourseModel? course) {
    if (course == null) return;

    if (_selectedCourse?.id == course.id) {
      return;
    }

    setState(() {
      _selectedCourse = course;
      _topicsForCourse = [];
      _loadedCourseId = null;
      _topicsError = null;
    });

    _loadTopics(course.id);
  }

  // ================================================================
  // POST TOPIC
  // ================================================================

  Future<void> _post() async {
    final course = _selectedCourse;

    if (course == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a course.'),
        ),
      );
      return;
    }

    final title = _title.text.trim();
    final description = _description.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a topic title.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      _posting = true;
    });

    try {
      await Get.find<PanelState>().postDailyTopic(
        courseId: course.id,
        title: title,
        description: description,
      );

      _title.clear();
      _description.clear();

      // Reload topics for the currently selected course.
      await _loadTopics(course.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Topic posted successfully.'),
        ),
      );
    } catch (e) {
      debugPrint('Post topic error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to post topic: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _posting = false;
        });
      }
    }
  }

  // ================================================================
  // REFRESH
  // ================================================================

  Future<void> _refreshTopics() async {
    final course = _selectedCourse;

    if (course == null) return;

    await _loadTopics(course.id);
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PanelState>(
      builder: (panel) {
        final courses = panel.myCourses;

        // IMPORTANT:
        // Do NOT call _loadTopics() directly inside build().
        //
        // We schedule the initial course selection after build.
        if (courses.isNotEmpty &&
            (_selectedCourse == null ||
                !courses.any(
                  (c) => c.id == _selectedCourse!.id,
                ))) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _selectInitialCourse(courses);
            }
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Topics'),
            actions: [
              if (_selectedCourse != null)
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: _loadingTopics
                      ? null
                      : _refreshTopics,
                  icon: _loadingTopics
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.refresh),
                ),
            ],
          ),
          body: courses.isEmpty
              ? const EmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'No courses yet',
                  message:
                      'You haven\'t been assigned to a course yet. Ask your admin to assign you a student.',
                )
              : RefreshIndicator(
                  onRefresh: _refreshTopics,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      // ======================================================
                      // COURSE
                      // ======================================================

                      DropdownButtonFormField<CourseModel>(
                        value: _selectedCourse,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Course',
                        ),
                        items: courses.map(
                          (course) {
                            return DropdownMenuItem<CourseModel>(
                              value: course,
                              child: Text(
                                course.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          },
                        ).toList(),
                        onChanged: _changeCourse,
                      ),

                      const SizedBox(height: 16),

                      // ======================================================
                      // TOPIC TITLE
                      // ======================================================

                      AppTextField(
                        label: 'Topic Title',
                        hint: 'e.g. Clutch & Gear Control',
                        controller: _title,
                      ),

                      const SizedBox(height: 16),

                      // ======================================================
                      // DESCRIPTION
                      // ======================================================

                      AppTextField(
                        label: 'Description',
                        hint: 'What was covered today?',
                        controller: _description,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 16),

                      // ======================================================
                      // POST BUTTON
                      // ======================================================

                      PrimaryButton(
                        label: 'Post Topic',
                        onPressed: _posting ? null : _post,
                        loading: _posting,
                      ),

                      const SizedBox(height: 28),

                      // ======================================================
                      // RECENT TOPICS HEADER
                      // ======================================================

                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Recent Topics',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (_loadingTopics)
                            const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // ======================================================
                      // TOPICS ERROR
                      // ======================================================

                      if (_topicsError != null)
                        _buildTopicsError(),

                      // ======================================================
                      // LOADING
                      // ======================================================

                      if (_loadingTopics && _topicsForCourse.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )

                      // ======================================================
                      // NO TOPICS
                      // ======================================================

                      else if (!_loadingTopics &&
                          _topicsForCourse.isEmpty &&
                          _topicsError == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'No topics posted yet for this course.',
                            style: TextStyle(
                              color: AppColors.textGrey,
                            ),
                          ),
                        )

                      // ======================================================
                      // TOPICS
                      // ======================================================

                      else
                        ..._topicsForCourse.map(
                          (topic) => _buildTopicCard(topic),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  // ================================================================
  // TOPIC CARD
  // ================================================================

  Widget _buildTopicCard(DailyTopicModel topic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topic.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (topic.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    topic.description,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          StatusPill(
            label: DateFormat('d MMM').format(topic.topicDate),
            color: AppColors.trainingFg,
            bgColor: AppColors.trainingBg,
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ERROR
  // ================================================================

  Widget _buildTopicsError() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                'Could not load topics',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Please try refreshing the topics.',
            style: TextStyle(
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _loadingTopics ? null : _refreshTopics,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}