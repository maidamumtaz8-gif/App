class DailyTopicModel {
  final String id;
  final String courseId;
  final String trainerId;
  final DateTime topicDate;
  String title;
  String description;
  final DateTime createdAt;

  DailyTopicModel({
    required this.id,
    required this.courseId,
    required this.trainerId,
    required this.topicDate,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  factory DailyTopicModel.fromMap(Map<String, dynamic> map) => DailyTopicModel(
        id: map['id'] as String,
        courseId: map['course_id'] as String,
        trainerId: map['trainer_id'] as String,
        topicDate: DateTime.parse(map['topic_date'] as String),
        title: (map['title'] as String?) ?? '',
        description: (map['description'] as String?) ?? '',
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  Map<String, dynamic> toInsertMap({
    required String trainerId,
    required String courseId,
  }) =>
      {
        'trainer_id': trainerId,
        'course_id': courseId,
        'topic_date': topicDate.toIso8601String().substring(0, 10),
        'title': title,
        'description': description,
      };
}
