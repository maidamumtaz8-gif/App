enum AttendanceStatus { present, absent, leave }

AttendanceStatus attendanceStatusFromString(String s) {
  switch (s) {
    case 'present':
      return AttendanceStatus.present;
    case 'leave':
    case 'excused':
      return AttendanceStatus.leave;
    default:
      return AttendanceStatus.absent;
  }
}

String attendanceStatusToString(AttendanceStatus s) {
  switch (s) {
    case AttendanceStatus.present:
      return 'present';
    case AttendanceStatus.leave:
      return 'leave';
    case AttendanceStatus.absent:
      return 'absent';
  }
}

class AttendanceModel {
  final String id;
  final String studentId;
  final String courseId;
  final String? trainerId;
  final DateTime date;
  AttendanceStatus status;

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.courseId,
    this.trainerId,
    required this.date,
    required this.status,
  });

  factory AttendanceModel.fromMap(Map<String, dynamic> map) => AttendanceModel(
        id: map['id'] as String,
        studentId: map['student_id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String?,
        date: DateTime.parse(map['session_date'] as String),
        status: attendanceStatusFromString(map['status'] as String),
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
        'marked_by': trainerId,
        'session_date': date.toIso8601String().substring(0, 10),
        'status': attendanceStatusToString(status),
      };
}
