class UserModel {
  final String id; // Supabase auth user id
  String fullName;
  String email;
  String phone;
  String dob;
  String location;
  String resumeFileName;
  String? resumeUrl;
  bool profileComplete;
  bool notificationsEnabled;

  /// 'student' | 'trainer' | 'admin' | 'user' | null (not yet set — should
  /// not normally happen once signup finishes, since role is required at
  /// signup time).
  String? role;

  // Trainer-only profile fields.
  String specialization;
  String experienceYears;
  String bio;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.dob = '',
    this.location = '',
    this.resumeFileName = '',
    this.resumeUrl,
    this.profileComplete = false,
    this.notificationsEnabled = true,
    this.role,
    this.specialization = '',
    this.experienceYears = '',
    this.bio = '',
  });

  bool get isStudent => role == 'student';
  bool get isTrainer => role == 'trainer';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      fullName: (map['full_name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      dob: (map['dob'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      resumeFileName: (map['resume_file_name'] as String?) ?? '',
      resumeUrl: map['resume_url'] as String?,
      profileComplete: (map['profile_complete'] as bool?) ?? false,
      notificationsEnabled: (map['notifications_enabled'] as bool?) ?? true,
      role: map['role'] as String?,
      specialization: (map['specialization'] as String?) ?? '',
      experienceYears: (map['experience_years'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'dob': dob,
        'location': location,
        'resume_file_name': resumeFileName,
        'resume_url': resumeUrl,
        'profile_complete': profileComplete,
        'notifications_enabled': notificationsEnabled,
        'role': role,
        'specialization': specialization,
        'experience_years': experienceYears,
        'bio': bio,
      };

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
