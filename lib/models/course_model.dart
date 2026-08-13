/// A course, created and managed by the Admin Panel. Trainers and
/// students only ever read these — see PanelState for how a trainer's
/// or student's courses are derived from course_enrollments.
class CourseModel {
  final String id;
  String title;
  String description;
  String level;
  String duration;
  bool isActive;
  final DateTime createdAt;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    this.level = 'Beginner',
    this.duration = '',
    this.isActive = true,
    required this.createdAt,
  });

  factory CourseModel.fromMap(Map<String, dynamic> map) => CourseModel(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? '',
        description: (map['description'] as String?) ?? '',
        level: (map['level'] as String?) ?? 'Beginner',
        duration: (map['duration'] as String?) ?? '',
        isActive: (map['is_active'] as bool?) ?? true,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
