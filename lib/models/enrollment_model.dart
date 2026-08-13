class EnrollmentModel {
  final String id;
  final String studentId;
  final String? trainerId;
  final String courseId;
  final String status;
  final DateTime assignedAt;

  EnrollmentModel({
    required this.id,
    required this.studentId,
    this.trainerId,
    required this.courseId,
    this.status = 'assigned',
    required this.assignedAt,
  });

  factory EnrollmentModel.fromMap(Map<String, dynamic> map) => EnrollmentModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        trainerId: map['trainer_id'] as String?,
        courseId: map['course_id'] as String,
        status: (map['status'] as String?) ?? 'assigned',
        assignedAt: DateTime.parse(map['assigned_at'] as String),
      );
}
