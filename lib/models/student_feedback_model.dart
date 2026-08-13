class StudentFeedbackModel {
  final String id;
  final String studentId;
  final String courseId;
  final String trainerId;
  final DateTime weekStart;
  int rating; // 1-5
  String comments;
  final DateTime submittedAt;

  StudentFeedbackModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.trainerId,
    required this.weekStart,
    required this.rating,
    required this.comments,
    required this.submittedAt,
  });

  factory StudentFeedbackModel.fromMap(Map<String, dynamic> map) =>
      StudentFeedbackModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String,
        weekStart: DateTime.parse(map['week_start'] as String),
        rating: (map['rating'] as num?)?.toInt() ?? 5,
        comments: (map['comments'] as String?) ?? '',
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
        'rating': rating,
        'comments': comments,
      };
}
