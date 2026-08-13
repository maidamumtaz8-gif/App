import 'training_model.dart';

enum EnrollmentStatus { enrolled, inProgress, completed }

extension EnrollmentStatusX on EnrollmentStatus {
  String get label {
    switch (this) {
      case EnrollmentStatus.enrolled:
        return 'Enrolled';
      case EnrollmentStatus.inProgress:
        return 'In Progress';
      case EnrollmentStatus.completed:
        return 'Completed';
    }
  }

  String get dbValue {
    switch (this) {
      case EnrollmentStatus.enrolled:
        return 'enrolled';
      case EnrollmentStatus.inProgress:
        return 'in_progress';
      case EnrollmentStatus.completed:
        return 'completed';
    }
  }

  static EnrollmentStatus fromDbValue(String value) {
    switch (value) {
      case 'in_progress':
        return EnrollmentStatus.inProgress;
      case 'completed':
        return EnrollmentStatus.completed;
      default:
        return EnrollmentStatus.enrolled;
    }
  }
}

class TrainingEnrollmentModel {
  final String id;
  final TrainingModel training;
  final String selectedDuration;
  final DateTime enrolledAt;
  final EnrollmentStatus status;

  TrainingEnrollmentModel({
    required this.id,
    required this.training,
    this.selectedDuration = '',
    required this.enrolledAt,
    this.status = EnrollmentStatus.enrolled,
  });

  factory TrainingEnrollmentModel.fromMap(Map<String, dynamic> map) {
    return TrainingEnrollmentModel(
      id: map['id'] as String,
      training: TrainingModel(
        id: (map['training_id'] as String?) ?? '',
        title: (map['training_title'] as String?) ?? '',
        provider: (map['provider'] as String?) ?? '',
        level: '',
        mode: '',
        price: '',
        description: '',
        curriculum: const [],
      ),
      selectedDuration: (map['selected_duration'] as String?) ?? '',
      enrolledAt: DateTime.parse(map['enrolled_at'] as String),
      status: EnrollmentStatusX.fromDbValue(
          (map['status'] as String?) ?? 'enrolled'),
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) => {
        'user_id': userId,
        'training_id': training.id,
        'training_title': training.title,
        'provider': training.provider,
        'selected_duration': selectedDuration,
        'status': status.dbValue,
      };
}
