class QueryModel {
  final String id;
  final String studentId;
  final String courseId;
  final String trainerId;
  final String subject;
  final String message;
  String status; // 'open' | 'answered'
  String reply;
  final DateTime createdAt;
  DateTime? repliedAt;

  QueryModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.trainerId,
    required this.subject,
    required this.message,
    required this.status,
    required this.reply,
    required this.createdAt,
    this.repliedAt,
  });

  bool get isAnswered => status == 'answered';

  factory QueryModel.fromMap(Map<String, dynamic> map) => QueryModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String,
        subject: (map['subject'] as String?) ?? '',
        message: (map['message'] as String?) ?? '',
        status: (map['status'] as String?) ?? 'open',
        reply: (map['reply'] as String?) ?? '',
        createdAt: DateTime.parse(map['created_at'] as String),
        repliedAt: map['replied_at'] != null
            ? DateTime.parse(map['replied_at'] as String)
            : null,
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
        'subject': subject,
        'message': message,
      };
}
