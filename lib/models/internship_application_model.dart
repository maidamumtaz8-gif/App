import 'internship_model.dart';
import 'application_model.dart' show ApplicationStatus, ApplicationStatusX;

class InternshipApplicationModel {
  final String id;
  final InternshipModel internship;
  final String selectedDuration;
  final String resumeFileName;
  final String? resumeUrl;
  final String coverLetter;
  final DateTime appliedDate;
  ApplicationStatus status;

  InternshipApplicationModel({
    required this.id,
    required this.internship,
    this.selectedDuration = '',
    required this.resumeFileName,
    this.resumeUrl,
    required this.coverLetter,
    required this.appliedDate,
    this.status = ApplicationStatus.applied,
  });

  factory InternshipApplicationModel.fromMap(Map<String, dynamic> map) {
    return InternshipApplicationModel(
      id: map['id'] as String,
      internship: InternshipModel(
        id: (map['internship_id'] as String?) ?? '',
        title: (map['internship_title'] as String?) ?? '',
        company: (map['internship_company'] as String?) ?? 'The Net Rider',
        location: '',
        requirements: const [],
        description: '',
        postedDate: DateTime.now(),
        applicationDeadline: DateTime.now(),
      ),
      selectedDuration: (map['selected_duration'] as String?) ?? '',
      resumeFileName: (map['resume_file_name'] as String?) ?? '',
      resumeUrl: map['resume_url'] as String?,
      coverLetter: (map['cover_letter'] as String?) ?? '',
      appliedDate: DateTime.parse(map['applied_date'] as String),
      status: ApplicationStatusX.fromDbValue(
          (map['status'] as String?) ?? 'applied'),
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) => {
        'user_id': userId,
        'internship_id': internship.id,
        'internship_title': internship.title,
        'internship_company': internship.company,
        'selected_duration': selectedDuration,
        'resume_file_name': resumeFileName,
        'resume_url': resumeUrl,
        'cover_letter': coverLetter,
        'status': status.dbValue,
      };
}
