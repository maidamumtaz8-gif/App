class InternshipModel {
  final String id;
  final String title;
  final String company; // always "The Net Rider"
  final String location;
  final List<String> durationOptions;
  final String employmentType; // always "Full Time"
  final String internshipType; // always "Unpaid"
  final List<String> requirements;
  final String description;
  final DateTime postedDate;
  final DateTime applicationDeadline;
  final bool isRemote;

  const InternshipModel({
    required this.id,
    required this.title,
    this.company = 'The Net Rider',
    required this.location,
    this.durationOptions = const [],
    this.employmentType = 'Full Time',
    this.internshipType = 'Unpaid',
    required this.requirements,
    required this.description,
    required this.postedDate,
    required this.applicationDeadline,
    this.isRemote = false,
  });

  factory InternshipModel.fromMap(Map<String, dynamic> map) {
    return InternshipModel(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      company: (map['company'] as String?) ?? 'The Net Rider',
      location: (map['location'] as String?) ?? '',
      durationOptions: ((map['duration_options'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      employmentType: (map['employment_type'] as String?) ?? 'Full Time',
      internshipType: (map['internship_type'] as String?) ?? 'Unpaid',
      requirements: ((map['requirements'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      description: (map['description'] as String?) ?? '',
      postedDate: DateTime.parse(map['posted_date'] as String),
      applicationDeadline: DateTime.parse(map['application_deadline'] as String),
      isRemote: (map['is_remote'] as bool?) ?? false,
    );
  }

  bool get isExpired => DateTime.now().isAfter(applicationDeadline);
}
