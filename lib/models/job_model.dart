class JobModel {
  final String id;
  final String title;
  final String company; // always "The Net Rider"
  final String location;
  final String employmentType; // always "Full Time"
  final String experience;
  final List<String> skillsRequired;
  final String description;
  final DateTime postedDate;
  final DateTime applicationDeadline;
  final bool isRemote;

  const JobModel({
    required this.id,
    required this.title,
    this.company = 'The Net Rider',
    required this.location,
    this.employmentType = 'Full Time',
    required this.experience,
    required this.skillsRequired,
    required this.description,
    required this.postedDate,
    required this.applicationDeadline,
    this.isRemote = false,
  });

  factory JobModel.fromMap(Map<String, dynamic> map) {
    return JobModel(
      id: map['id'] as String,
      title: (map['title'] as String?) ?? '',
      company: (map['company'] as String?) ?? 'The Net Rider',
      location: (map['location'] as String?) ?? '',
      employmentType: (map['employment_type'] as String?) ?? 'Full Time',
      experience: (map['experience'] as String?) ?? '',
      skillsRequired: ((map['skills_required'] as List?) ?? const [])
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
