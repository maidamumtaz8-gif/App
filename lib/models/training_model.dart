class TrainingModel {
  final String id;
  final String title;
  final String provider;
  final String level; // Beginner, Intermediate, Advanced
  final List<String> durationOptions;
  final String mode; // Online, In-person, Hybrid
  final String price; // "Free" or "PKR X"
  final String description;
  final List<String> curriculum;

  const TrainingModel({
    required this.id,
    required this.title,
    required this.provider,
    required this.level,
    this.durationOptions = const [],
    required this.mode,
    required this.price,
    required this.description,
    required this.curriculum,
  });

  factory TrainingModel.fromMap(Map<String, dynamic> map) {
    return TrainingModel(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      provider: (map['provider'] as String?) ?? '',
      level: (map['level'] as String?) ?? 'Beginner',
      durationOptions: ((map['duration_options'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      mode: (map['mode'] as String?) ?? 'Online',
      price: (map['price'] as String?) ?? 'Free',
      description: (map['description'] as String?) ?? '',
      curriculum: ((map['curriculum'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
