enum CertificateStatus { valid, invalid }

extension CertificateStatusX on CertificateStatus {
  String get dbValue => name;

  static CertificateStatus fromDbValue(String value) {
    return CertificateStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => CertificateStatus.invalid,
    );
  }
}

class CertificateModel {
  final String id;
  final String fileName;
  final String? fileUrl;
  final CertificateStatus status;
  final String certificateId;
  final String holderName;
  final String course;
  final String issueDate;
  final String reason; // only used when invalid
  final DateTime verifiedAt;

  CertificateModel({
    required this.id,
    required this.fileName,
    this.fileUrl,
    required this.status,
    required this.certificateId,
    required this.holderName,
    required this.course,
    required this.issueDate,
    this.reason = '',
    required this.verifiedAt,
  });

  factory CertificateModel.fromMap(Map<String, dynamic> map) {
    return CertificateModel(
      id: map['id'] as String,
      fileName: (map['file_name'] as String?) ?? '',
      fileUrl: map['file_url'] as String?,
      status: CertificateStatusX.fromDbValue(map['status'] as String),
      certificateId: (map['certificate_id'] as String?) ?? '',
      holderName: (map['holder_name'] as String?) ?? '',
      course: (map['course'] as String?) ?? '',
      issueDate: (map['issue_date'] as String?) ?? '',
      reason: (map['reason'] as String?) ?? '',
      verifiedAt: DateTime.parse(map['verified_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) => {
        'user_id': userId,
        'file_name': fileName,
        'file_url': fileUrl,
        'status': status.dbValue,
        'certificate_id': certificateId,
        'holder_name': holderName,
        'course': course,
        'issue_date': issueDate,
        'reason': reason,
      };
}
