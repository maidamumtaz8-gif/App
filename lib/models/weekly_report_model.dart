class WeeklyReportModel {
  final String id;
  final String studentId;
  final String courseId;
  final String? trainerId;
  final DateTime weekStart;
  double practicalPercent;
  double theoryPercent;
  String summary;
  String status; // 'pending' | 'reviewed'
  String trainerComment;
  final DateTime submittedAt;

  WeeklyReportModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    this.trainerId,
    required this.weekStart,
    required this.practicalPercent,
    required this.theoryPercent,
    required this.summary,
    required this.status,
    required this.trainerComment,
    required this.submittedAt,
  });

  bool get isPending => status == 'pending';

  factory WeeklyReportModel.fromMap(Map<String, dynamic> map) =>
      WeeklyReportModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String?,
        weekStart: DateTime.parse(map['week_start'] as String),
        practicalPercent:
            (map['practical_percent'] as num?)?.toDouble() ?? 0,
        theoryPercent: (map['theory_percent'] as num?)?.toDouble() ?? 0,
        summary: (map['summary'] as String?) ?? '',
        status: (map['status'] as String?) ?? 'pending',
        trainerComment: (map['trainer_comment'] as String?) ?? '',
        submittedAt: DateTime.parse(map['submitted_at'] as String),
      );

  Map<String, dynamic> toInsertMap({
    required String studentId,
    required String courseId,
    required String trainerId,
  }) =>
      {
        'student_id': studentId,
        'course_id': courseId,
        'trainer_id': trainerId,
        'week_start': weekStart.toIso8601String().substring(0, 10),
        'practical_percent': practicalPercent,
        'theory_percent': theoryPercent,
        'summary': summary,
      };
}
