class TrainerFeedbackModel {
  final String id;
  final String studentId;
  final String courseId;
  final String trainerId;
  final DateTime weekStart;
  int performanceRating; // 1-5
  String comments;
  final DateTime createdAt;

  TrainerFeedbackModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.trainerId,
    required this.weekStart,
    required this.performanceRating,
    required this.comments,
    required this.createdAt,
  });

  // Columns match the Admin Panel's trainer_evaluations table:
  // 'rating' (not performance_rating) and 'feedback' (not comments).
  factory TrainerFeedbackModel.fromMap(Map<String, dynamic> map) =>
      TrainerFeedbackModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String,
        weekStart: DateTime.parse(map['week_start'] as String),
        performanceRating: (map['rating'] as num?)?.toInt() ?? 5,
        comments: (map['feedback'] as String?) ?? '',
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toUpsertMap({
    required String studentId,
    required String courseId,
    required String trainerId,
  }) =>
      {
        'student_id': studentId,
        'course_id': courseId,
        'trainer_id': trainerId,
        'week_start': weekStart.toIso8601String().substring(0, 10),
        'rating': performanceRating,
        'feedback': comments,
      };
}
