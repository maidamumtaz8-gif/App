import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course_model.dart';
import '../models/enrollment_model.dart';
import '../models/daily_topic_model.dart';
import '../models/attendance_model.dart';
import '../models/weekly_report_model.dart';
import '../models/student_feedback_model.dart';
import '../models/trainer_feedback_model.dart';
import '../models/query_model.dart';
import '../models/user_model.dart';
import 'app_state.dart';

/// Returns the Monday of the week containing [d], as a date-only DateTime.
DateTime startOfWeek(DateTime d) {
  final date = DateTime(d.year, d.month, d.day);
  return date.subtract(Duration(days: date.weekday - 1));
}

/// Student + Trainer panel state.
///
/// IMPORTANT:
/// A student may have multiple course_enrollments.
/// For the student panel, the LATEST enrollment is used as the
/// student's current course.
class PanelState extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ================================================================
  // STUDENT SIDE
  // ================================================================

  /// The student's latest/current course.
  CourseModel? myCourse;

  /// Trainer attached to the student's latest/current enrollment.
  UserModel? myTrainer;

  final List<DailyTopicModel> dailyTopics = [];
  final List<AttendanceModel> myAttendance = [];
  final List<WeeklyReportModel> myWeeklyReports = [];
  final List<StudentFeedbackModel> myWeeklyFeedback = [];
  final List<TrainerFeedbackModel> feedbackFromTrainer = [];
  final List<QueryModel> myQueries = [];

  // ================================================================
  // TRAINER SIDE
  // ================================================================

  /// Courses this trainer is assigned to teach.
  final List<CourseModel> myCourses = [];

  /// Students assigned to this trainer.
  final List<UserModel> myStudents = [];

  /// All enrollments belonging to this trainer.
  final List<EnrollmentModel> myEnrollments = [];

  /// Reports across all students.
  final List<WeeklyReportModel> studentReports = [];

  /// Queries across all students.
  final List<QueryModel> studentQueries = [];

  /// Feedback given by trainer.
  final List<TrainerFeedbackModel> feedbackGiven = [];

  bool isLoading = false;
  bool loaded = false;

  // ================================================================
  // GENERAL
  // ================================================================

  /// Call after the current user is known.
  Future<void> loadForCurrentUser() async {
    final appState = Get.find<AppState>();
    final user = appState.currentUser;

    if (user == null || user.role == null) {
      return;
    }

    isLoading = true;
    update();

    try {
      if (user.isStudent) {
        await _loadStudentData(user.id);
      } else if (user.isTrainer) {
        await _loadTrainerData(user.id);
      }

      loaded = true;
    } finally {
      isLoading = false;
      update();
    }
  }

  void clear() {
    myCourse = null;
    myTrainer = null;

    dailyTopics.clear();
    myAttendance.clear();
    myWeeklyReports.clear();
    myWeeklyFeedback.clear();
    feedbackFromTrainer.clear();
    myQueries.clear();

    myCourses.clear();
    myStudents.clear();
    myEnrollments.clear();
    studentReports.clear();
    studentQueries.clear();
    feedbackGiven.clear();

    loaded = false;

    update();
  }

  // ================================================================
  // STUDENT SIDE
  // ================================================================

  Future<void> _loadStudentData(String studentId) async {
    // --------------------------------------------------------------
    // IMPORTANT:
    // A student can have multiple enrollments.
    //
    // DO NOT use maybeSingle() here.
    //
    // Instead:
    // 1. Get all enrollments.
    // 2. Sort newest first.
    // 3. Use the latest enrollment.
    // --------------------------------------------------------------

    final enrollmentRows = await _supabase
        .from('course_enrollments')
        .select()
        .eq('student_id', studentId)
        .order('assigned_at', ascending: false);

    final enrollmentList = enrollmentRows as List;

    if (enrollmentList.isEmpty) {
      myCourse = null;
      myTrainer = null;

      dailyTopics.clear();
      myAttendance.clear();
      myWeeklyReports.clear();
      myWeeklyFeedback.clear();
      feedbackFromTrainer.clear();
      myQueries.clear();

      return;
    }

    // --------------------------------------------------------------
    // LATEST COURSE / LATEST ENROLLMENT
    // --------------------------------------------------------------

    final latestEnrollmentRow = enrollmentList.first;

    final enrollment =
        EnrollmentModel.fromMap(latestEnrollmentRow);

    // --------------------------------------------------------------
    // LOAD LATEST COURSE
    // --------------------------------------------------------------

    final courseRow = await _supabase
        .from('trainings')
        .select()
        .eq('id', enrollment.courseId)
        .maybeSingle();

    myCourse =
        courseRow != null ? CourseModel.fromMap(courseRow) : null;

    // --------------------------------------------------------------
    // LOAD TRAINER FOR LATEST ENROLLMENT
    // --------------------------------------------------------------

    myTrainer = null;

    if (enrollment.trainerId != null &&
        (enrollment.trainerId as String).isNotEmpty) {
      final trainerRow = await _supabase
          .from('profiles')
          .select()
          .eq('id', enrollment.trainerId as String)
          .maybeSingle();

      if (trainerRow != null) {
        myTrainer = UserModel.fromMap(trainerRow);
      }
    }

    // --------------------------------------------------------------
    // DAILY TOPICS
    // ONLY FOR LATEST COURSE
    // --------------------------------------------------------------

    final topicRows = await _supabase
        .from('daily_topics')
        .select()
        .eq('course_id', enrollment.courseId)
        .order('topic_date', ascending: false);

    dailyTopics
      ..clear()
      ..addAll(
        (topicRows as List)
            .map((r) => DailyTopicModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // ATTENDANCE
    //
    // Only attendance for the latest course.
    // --------------------------------------------------------------

    final attRows = await _supabase
        .from('attendance_records')
        .select()
        .eq('student_id', studentId)
        .eq('course_id', enrollment.courseId)
        .order('session_date', ascending: false);

    myAttendance
      ..clear()
      ..addAll(
        (attRows as List)
            .map((r) => AttendanceModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // WEEKLY REPORTS
    //
    // Only reports for latest course.
    // --------------------------------------------------------------

    final reportRows = await _supabase
        .from('training_reports')
        .select()
        .eq('student_id', studentId)
        .eq('course_id', enrollment.courseId)
        .order('week_start', ascending: false);

    myWeeklyReports
      ..clear()
      ..addAll(
        (reportRows as List)
            .map((r) => WeeklyReportModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // STUDENT WEEKLY FEEDBACK
    //
    // Only feedback for latest course.
    // --------------------------------------------------------------

    final fbRows = await _supabase
        .from('student_weekly_feedback')
        .select()
        .eq('student_id', studentId)
        .eq('course_id', enrollment.courseId)
        .order('week_start', ascending: false);

    myWeeklyFeedback
      ..clear()
      ..addAll(
        (fbRows as List)
            .map((r) => StudentFeedbackModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // TRAINER FEEDBACK
    //
    // Only feedback for latest course.
    // --------------------------------------------------------------

    final trainerFbRows = await _supabase
        .from('trainer_evaluations')
        .select()
        .eq('student_id', studentId)
        .eq('course_id', enrollment.courseId)
        .order('week_start', ascending: false);

    feedbackFromTrainer
      ..clear()
      ..addAll(
        (trainerFbRows as List)
            .map((r) => TrainerFeedbackModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // STUDENT QUERIES
    //
    // Only queries for latest course.
    // --------------------------------------------------------------

    final queryRows = await _supabase
        .from('student_queries')
        .select()
        .eq('student_id', studentId)
        .eq('course_id', enrollment.courseId)
        .order('created_at', ascending: false);

    myQueries
      ..clear()
      ..addAll(
        (queryRows as List)
            .map((r) => QueryModel.fromMap(r)),
      );
  }

  // ================================================================
  // CURRENT WEEK REPORT
  // ================================================================

  WeeklyReportModel? get thisWeeksReport {
    final ws = startOfWeek(DateTime.now());

    for (final r in myWeeklyReports) {
      if (r.weekStart.year == ws.year &&
          r.weekStart.month == ws.month &&
          r.weekStart.day == ws.day) {
        return r;
      }
    }

    return null;
  }

  // ================================================================
  // PENDING REPORT REMINDER
  // ================================================================

  bool get hasPendingReportReminder {
    if (myCourse == null) {
      return false;
    }

    final now = DateTime.now();

    return now.weekday >= DateTime.thursday &&
        thisWeeksReport == null;
  }

  // ================================================================
  // ATTENDANCE %
  // ================================================================

  double get attendancePercent {
    if (myAttendance.isEmpty) {
      return 0;
    }

    final present = myAttendance
        .where(
          (a) => a.status == AttendanceStatus.present,
        )
        .length;

    return (present / myAttendance.length) * 100;
  }

  // ================================================================
  // SUBMIT WEEKLY REPORT
  // ================================================================

  Future<void> submitWeeklyReport({
    required double practicalPercent,
    required double theoryPercent,
    required String summary,
  }) async {
    final appState = Get.find<AppState>();

    final studentId = appState.currentUser?.id;

    if (studentId == null || myCourse == null) {
      return;
    }

    final ws = startOfWeek(DateTime.now());
    final trainerId = myTrainer?.id;

    final report = WeeklyReportModel(
      id: '',
      studentId: studentId,
      courseId: myCourse!.id,
      trainerId: trainerId ?? '',
      weekStart: ws,
      practicalPercent: practicalPercent,
      theoryPercent: theoryPercent,
      summary: summary,
      status: 'pending',
      trainerComment: '',
      submittedAt: DateTime.now(),
    );

    final insertMap = report.toInsertMap(
      studentId: studentId,
      courseId: myCourse!.id,
      trainerId: trainerId ?? '',
    );

    if (trainerId == null) {
      insertMap.remove('trainer_id');
    }

    insertMap['report_type'] = 'weekly';
    insertMap['report_date'] = insertMap['week_start'];
    insertMap['title'] = 'Weekly Report';
    insertMap['content'] = summary;

    insertMap['progress_score'] =
        ((practicalPercent + theoryPercent) / 2).round();

    final inserted = await _supabase
        .from('training_reports')
        .upsert(
          insertMap,
          onConflict: 'student_id,course_id,week_start',
        )
        .select()
        .single();

    myWeeklyReports
      ..removeWhere(
        (r) =>
            r.weekStart.year == ws.year &&
            r.weekStart.month == ws.month &&
            r.weekStart.day == ws.day,
      )
      ..insert(
        0,
        WeeklyReportModel.fromMap(inserted),
      );

    update();
  }

  // ================================================================
  // SUBMIT WEEKLY FEEDBACK
  // ================================================================

  Future<void> submitWeeklyFeedback({
    required int rating,
    required String comments,
  }) async {
    final appState = Get.find<AppState>();

    final studentId = appState.currentUser?.id;

    if (studentId == null ||
        myCourse == null ||
        myTrainer == null) {
      return;
    }

    final ws = startOfWeek(DateTime.now());

    final fb = StudentFeedbackModel(
      id: '',
      studentId: studentId,
      courseId: myCourse!.id,
      trainerId: myTrainer!.id,
      weekStart: ws,
      rating: rating,
      comments: comments,
      submittedAt: DateTime.now(),
    );

    final inserted = await _supabase
        .from('student_weekly_feedback')
        .upsert(
          fb.toInsertMap(
            studentId: studentId,
            courseId: myCourse!.id,
            trainerId: myTrainer!.id,
          ),
          onConflict: 'student_id,course_id,week_start',
        )
        .select()
        .single();

    myWeeklyFeedback
      ..removeWhere(
        (f) =>
            f.weekStart.year == ws.year &&
            f.weekStart.month == ws.month &&
            f.weekStart.day == ws.day,
      )
      ..insert(
        0,
        StudentFeedbackModel.fromMap(inserted),
      );

    update();
  }

  // ================================================================
  // SUBMIT QUERY
  // ================================================================

  Future<void> submitQuery({
    required String subject,
    required String message,
  }) async {
    final appState = Get.find<AppState>();

    final studentId = appState.currentUser?.id;

    if (studentId == null ||
        myCourse == null ||
        myTrainer == null) {
      return;
    }

    final q = QueryModel(
      id: '',
      studentId: studentId,
      courseId: myCourse!.id,
      trainerId: myTrainer!.id,
      subject: subject,
      message: message,
      status: 'open',
      reply: '',
      createdAt: DateTime.now(),
    );

    final inserted = await _supabase
        .from('student_queries')
        .insert(
          q.toInsertMap(
            studentId: studentId,
            courseId: myCourse!.id,
            trainerId: myTrainer!.id,
          ),
        )
        .select()
        .single();

    myQueries.insert(
      0,
      QueryModel.fromMap(inserted),
    );

    update();
  }

  // ================================================================
  // TRAINER SIDE
  // ================================================================

  Future<void> _loadTrainerData(String trainerId) async {
    final enrollRows = await _supabase
        .from('course_enrollments')
        .select()
        .eq('trainer_id', trainerId)
        .order('assigned_at', ascending: false);

    myEnrollments
      ..clear()
      ..addAll(
        (enrollRows as List)
            .map((r) => EnrollmentModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // TRAINER COURSES
    // --------------------------------------------------------------

    final courseIds =
        myEnrollments.map((e) => e.courseId).toSet().toList();

    myCourses.clear();

    if (courseIds.isNotEmpty) {
      final courseRows = await _supabase
          .from('trainings')
          .select()
          .inFilter('id', courseIds)
          .order('created_at', ascending: false);

      myCourses.addAll(
        (courseRows as List)
            .map((r) => CourseModel.fromMap(r)),
      );
    }

    // --------------------------------------------------------------
    // TRAINER STUDENTS
    // --------------------------------------------------------------

    final studentIds =
        myEnrollments.map((e) => e.studentId).toSet().toList();

    myStudents.clear();

    if (studentIds.isNotEmpty) {
      final studentRows = await _supabase
          .from('profiles')
          .select()
          .inFilter('id', studentIds);

      myStudents.addAll(
        (studentRows as List)
            .map((r) => UserModel.fromMap(r)),
      );
    }

    // --------------------------------------------------------------
    // STUDENT REPORTS
    // --------------------------------------------------------------

    final reportRows = await _supabase
        .from('training_reports')
        .select()
        .eq('trainer_id', trainerId)
        .order('submitted_at', ascending: false);

    studentReports
      ..clear()
      ..addAll(
        (reportRows as List)
            .map((r) => WeeklyReportModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // STUDENT QUERIES
    // --------------------------------------------------------------

    final queryRows = await _supabase
        .from('student_queries')
        .select()
        .eq('trainer_id', trainerId)
        .order('created_at', ascending: false);

    studentQueries
      ..clear()
      ..addAll(
        (queryRows as List)
            .map((r) => QueryModel.fromMap(r)),
      );

    // --------------------------------------------------------------
    // TRAINER FEEDBACK
    // --------------------------------------------------------------

    final fbRows = await _supabase
        .from('trainer_evaluations')
        .select()
        .eq('trainer_id', trainerId)
        .order('week_start', ascending: false);

    feedbackGiven
      ..clear()
      ..addAll(
        (fbRows as List)
            .map((r) => TrainerFeedbackModel.fromMap(r)),
      );
  }

  // ================================================================
  // PENDING REPORTS
  // ================================================================

  List<WeeklyReportModel> get pendingReports =>
      studentReports.where((r) => r.isPending).toList();

  // ================================================================
  // FIND STUDENT
  // ================================================================

  UserModel? studentById(String id) {
    for (final s in myStudents) {
      if (s.id == id) {
        return s;
      }
    }

    return null;
  }

  // ================================================================
  // FIND COURSE
  // ================================================================

  CourseModel? courseById(String id) {
    for (final c in myCourses) {
      if (c.id == id) {
        return c;
      }
    }

    return null;
  }

  // ================================================================
  // COURSE FOR STUDENT
  // ================================================================

  String? courseIdForStudent(String studentId) {
    for (final e in myEnrollments) {
      if (e.studentId == studentId) {
        return e.courseId;
      }
    }

    return null;
  }

  // ================================================================
  // POST DAILY TOPIC
  // ================================================================

  Future<void> postDailyTopic({
    required String courseId,
    required String title,
    required String description,
    DateTime? date,
  }) async {
    final trainerId =
        Get.find<AppState>().currentUser!.id;

    final topic = DailyTopicModel(
      id: '',
      courseId: courseId,
      trainerId: trainerId,
      topicDate: date ?? DateTime.now(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );

    await _supabase.from('daily_topics').insert(
          topic.toInsertMap(
            trainerId: trainerId,
            courseId: courseId,
          ),
        );
  }

  // ================================================================
  // MARK ATTENDANCE
  // ================================================================

  Future<void> markAttendance({
    required String studentId,
    required String courseId,
    required AttendanceStatus status,
    DateTime? date,
  }) async {
    final trainerId =
        Get.find<AppState>().currentUser!.id;

    final record = AttendanceModel(
      id: '',
      studentId: studentId,
      courseId: courseId,
      trainerId: trainerId,
      date: date ?? DateTime.now(),
      status: status,
    );

    await _supabase.from('attendance_records').upsert(
          record.toUpsertMap(
            studentId: studentId,
            courseId: courseId,
            trainerId: trainerId,
          ),
          onConflict:
              'student_id,course_id,session_date',
        );
  }

  // ================================================================
  // REVIEW WEEKLY REPORT
  // ================================================================

  Future<void> reviewWeeklyReport({
    required String reportId,
    required String comment,
  }) async {
    await _supabase.from('training_reports').update({
      'trainer_comment': comment,
      'status': 'reviewed',
      'reviewed_at': DateTime.now().toIso8601String(),
    }).eq('id', reportId);

    final idx =
        studentReports.indexWhere((r) => r.id == reportId);

    if (idx != -1) {
      studentReports[idx].trainerComment = comment;
      studentReports[idx].status = 'reviewed';
    }

    update();
  }

  // ================================================================
  // GIVE FEEDBACK
  // ================================================================

  Future<void> giveFeedback({
    required String studentId,
    required String courseId,
    required int performanceRating,
    required String comments,
  }) async {
    final trainerId =
        Get.find<AppState>().currentUser!.id;

    final ws = startOfWeek(DateTime.now());

    final fb = TrainerFeedbackModel(
      id: '',
      studentId: studentId,
      courseId: courseId,
      trainerId: trainerId,
      weekStart: ws,
      performanceRating: performanceRating,
      comments: comments,
      createdAt: DateTime.now(),
    );

    final inserted = await _supabase
        .from('trainer_evaluations')
        .upsert(
          fb.toUpsertMap(
            studentId: studentId,
            courseId: courseId,
            trainerId: trainerId,
          ),
          onConflict:
              'student_id,course_id,week_start',
        )
        .select()
        .single();

    feedbackGiven
      ..removeWhere(
        (f) =>
            f.studentId == studentId &&
            f.weekStart.year == ws.year &&
            f.weekStart.month == ws.month &&
            f.weekStart.day == ws.day,
      )
      ..insert(
        0,
        TrainerFeedbackModel.fromMap(inserted),
      );

    update();
  }

  // ================================================================
  // REPLY TO QUERY
  // ================================================================

  Future<void> replyToQuery({
    required String queryId,
    required String reply,
  }) async {
    await _supabase.from('student_queries').update({
      'reply': reply,
      'status': 'answered',
      'replied_at': DateTime.now().toIso8601String(),
    }).eq('id', queryId);

    final idx =
        studentQueries.indexWhere((q) => q.id == queryId);

    if (idx != -1) {
      studentQueries[idx].reply = reply;
      studentQueries[idx].status = 'answered';
    }

    update();
  }
}