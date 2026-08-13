import 'job_model.dart';

enum ApplicationStatus { applied, interview, offer, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.offer:
        return 'Offer';
      case ApplicationStatus.rejected:
        return 'Rejected';
    }
  }

  String get dbValue => name;

  static ApplicationStatus fromDbValue(String value) {
    return ApplicationStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => ApplicationStatus.applied,
    );
  }
}

class ApplicationModel {
  final String id;
  final JobModel job;
  final String resumeFileName;
  final String? resumeUrl;
  final String coverLetter;
  final DateTime appliedDate;
  ApplicationStatus status;

  ApplicationModel({
    required this.id,
    required this.job,
    required this.resumeFileName,
    this.resumeUrl,
    required this.coverLetter,
    required this.appliedDate,
    this.status = ApplicationStatus.applied,
  });

  factory ApplicationModel.fromMap(Map<String, dynamic> map) {
    return ApplicationModel(
      id: map['id'] as String,
      job: JobModel(
        id: (map['job_id'] as String?) ?? '',
        title: (map['job_title'] as String?) ?? '',
        company: (map['job_company'] as String?) ?? 'The Net Rider',
        location: '',
        experience: '',
        skillsRequired: const [],
        description: '',
        postedDate: DateTime.now(),
        applicationDeadline: DateTime.now(),
      ),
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
        'job_id': job.id,
        'job_title': job.title,
        'job_company': job.company,
        'resume_file_name': resumeFileName,
        'resume_url': resumeUrl,
        'cover_letter': coverLetter,
        'status': status.dbValue,
      };
}
