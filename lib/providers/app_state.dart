import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';
import '../models/notification_model.dart';
import '../models/certificate_model.dart';
import '../models/training_model.dart';
import '../models/internship_model.dart';
import '../models/training_enrollment_model.dart';
import '../models/internship_application_model.dart';
import '../screens/reset_password_screen.dart';
import 'panel_state.dart';

/// Central app state, backed by Supabase (Auth + Postgres + Storage).
///
/// Kept as a GetxController using GetBuilder-style `update()` calls (rather
/// than converting every field to `.obs`) so screens watch via
/// `GetBuilder<AppState>` and act via `Get.find<AppState>()`.
class AppState extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ---------------- Auth / user ----------------
  bool isLoggedIn = false;
  UserModel? currentUser;

  // ---------------- User-generated data (loaded from Supabase) ----------------
  final List<ApplicationModel> applications = [];
  final List<NotificationModel> notifications = [];
  final List<CertificateModel> certificates = [];
  final List<TrainingEnrollmentModel> trainingEnrollments = [];
  final List<InternshipApplicationModel> internshipApplications = [];

  // ---------------- Listings (managed by the admin panel, public read) ----------------
  final List<JobModel> jobs = [];
  final List<InternshipModel> internships = [];
  final List<TrainingModel> trainings = [];
  bool listingsLoaded = false;

  bool isLoading = false;

  /// Set right after signUp() when Supabase requires email confirmation
  /// before a session exists — screens use this to show "check your
  /// email" instead of silently treating the user as logged in with no
  /// real session (which used to cause every subsequent DB write to fail
  /// RLS with a confusing error).
  String? pendingConfirmationEmail;

  /// Set right after signUp() so the role/code can be redeemed once a real
  /// session exists — either immediately (email confirmation off) or later,
  /// when the user confirms their email and this same app instance is still
  /// around to receive the onAuthStateChange signedIn event. If the app was
  /// closed and reopened after confirming on another device, this is lost —
  /// same limitation as any client-only "remember what I was doing" state.
  String? _pendingSignupRole;
  String? _pendingSignupCode;

  @override
  void onInit() {
    super.onInit();
    _loadListings();
    _restoreSession();
    // Keep state in sync with Supabase auth changes (e.g. token refresh,
    // sign-in from another flow such as OAuth, or sign-out).
    _supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;
      if (session == null) {
        isLoggedIn = false;
        currentUser = null;
        _clearUserData();
        if (Get.isRegistered<PanelState>()) {
          Get.find<PanelState>().clear();
        }
        update();
      } else if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.tokenRefreshed) {
        // Covers the OAuth browser-redirect flow completing asynchronously,
        // separate from the login()/signUp() call paths below.
        if (!isLoggedIn) {
          _loadUserData(session.user.id);
        }
      } else if (event == AuthChangeEvent.passwordRecovery) {
        // Fires when the user opens the "reset password" link from their
        // email and lands back in the app with a fresh (recovery) session.
        // Send them straight to the dedicated reset screen instead of the
        // normal home flow — Get.offAll clears the stack so they can't
        // back out into a half-signed-in state.
        if (!isLoggedIn) {
          _loadUserData(session.user.id);
        }
        Get.offAll(() => const ResetPasswordScreen());
      }
    });
  }

  /// Jobs/internships/trainings are public content managed by the admin
  /// panel (RLS allows anyone to read active listings), so this loads
  /// independently of login state — it only needs to run once per app
  /// session, not per user.
  Future<void> _loadListings() async {
    try {
      final jobRows = await _supabase
          .from('jobs')
          .select()
          .eq('is_active', true)
          .order('posted_date', ascending: false);
      jobs
        ..clear()
        ..addAll((jobRows as List).map((r) => JobModel.fromMap(r)));

      final internshipRows = await _supabase
          .from('internships')
          .select()
          .eq('is_active', true)
          .order('posted_date', ascending: false);
      internships
        ..clear()
        ..addAll((internshipRows as List).map((r) => InternshipModel.fromMap(r)));

      final trainingRows = await _supabase
          .from('trainings')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);
      trainings
        ..clear()
        ..addAll((trainingRows as List).map((r) => TrainingModel.fromMap(r)));

      listingsLoaded = true;
    } finally {
      update();
    }
  }

  /// Called by pull-to-refresh on the listing screens.
  Future<void> refreshListings() => _loadListings();

  Future<void> _restoreSession() async {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      await _loadUserData(session.user.id);
    }
  }

  void _clearUserData() {
    applications.clear();
    notifications.clear();
    certificates.clear();
    trainingEnrollments.clear();
    internshipApplications.clear();
  }

  // ---------------- Auth actions ----------------

  /// Throws on failure — callers should wrap in try/catch and show the
  /// error message to the user.
  Future<void> login({required String email, required String password}) async {
    isLoading = true;
    update();
    try {
      final res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = res.user;
      if (user == null) {
        throw const AuthException('Login failed. Please try again.');
      }
      await _loadUserData(user.id);
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Returns `true` if the account is immediately active (no email
  /// confirmation required by your Supabase project's Auth settings), in
  /// which case the caller should proceed straight to Complete Profile.
  /// Returns `false` if a confirmation email was sent and there is no
  /// session yet — the caller should show a "check your email" screen
  /// instead. Throws on any other failure.
  /// [role] must be 'student' or 'trainer' — chosen on the Sign Up screen.
  /// [code] is the Student Code / Trainer Code, validated + consumed via
  /// the Admin Panel's redeem_trainer_invite() / redeem_student_invite()
  /// Postgres functions (see supabase/schema.sql) once a real session exists.
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String role,
    required String code,
  }) async {
    isLoading = true;
    update();
    try {
      final res = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
        emailRedirectTo: SupabaseConfig.authRedirectUrl,
      );
      final user = res.user;
      if (user == null) {
        throw const AuthException('Sign up failed. Please try again.');
      }

      _pendingSignupRole = role;
      _pendingSignupCode = code;

      if (res.session == null) {
        // Email confirmation is required. There is no authenticated
        // session yet, so we deliberately do NOT touch any RLS-protected
        // table here (a prior version of this code called _loadUserData
        // in this exact situation, which silently marked the user as
        // "logged in" with no real auth token — every subsequent insert
        // then failed Row Level Security). The role/code is redeemed later,
        // in _loadUserData, once a session shows up.
        pendingConfirmationEmail = email;
        return false;
      }

      // Confirmation disabled on this project (or already auto-confirmed)
      // -> there's a real session right away.
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': fullName,
        'email': email,
      });
      await _loadUserData(user.id);
      pendingConfirmationEmail = null;
      return true;
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Redeems `_pendingSignupCode` (set by signUp()) against whichever of the
  /// Admin Panel's two invite-code RPCs matches `_pendingSignupRole` —
  /// `redeem_trainer_invite()` or `redeem_student_invite()` (see
  /// supabase/schema.sql). Both functions set the profile's role (and, for
  /// students whose code was tied to a course, insert the course_enrollments
  /// row) entirely server-side, so there's nothing left to do here but
  /// mirror the result onto currentUser and refresh the panel.
  /// No-ops if the profile already has a role (e.g. every login after the
  /// first) or if there's nothing pending (e.g. a returning user).
  Future<void> _finalizeRoleAndCode(String userId) async {
    if (currentUser?.role != null) return;
    final role = _pendingSignupRole;
    final code = _pendingSignupCode;
    // Guest sign-ups deliberately have no code — nothing to redeem, and the
    // profile is left with role == null (that's what "guest" means here).
    if (role == null || code == null || code.isEmpty) return;

    final rpcName =
        role == 'trainer' ? 'redeem_trainer_invite' : 'redeem_student_invite';
    final ok = await _supabase
        .rpc(rpcName, params: {'invite_code': code}) as bool;

    if (!ok) {
      throw Exception('This code is invalid or has already been used.');
    }

    currentUser?.role = role;
    _pendingSignupRole = null;
    _pendingSignupCode = null;
  }

  /// Lets a guest (currentUser.role == null) redeem a Student/Trainer code
  /// later from Settings, instead of only at signup. Reuses the same
  /// Supabase RPCs as _finalizeRoleAndCode. Throws on an invalid/used code
  /// or if the account already has a role, so the caller can show the
  /// error inline.
  Future<void> redeemInviteCode({
    required String role,
    required String code,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('You need to be logged in.');
    if (user.role != null) {
      throw Exception('Your account already has a role assigned.');
    }
    final rpcName =
        role == 'trainer' ? 'redeem_trainer_invite' : 'redeem_student_invite';
    final ok =
        await _supabase.rpc(rpcName, params: {'invite_code': code}) as bool;
    if (!ok) {
      throw Exception('This code is invalid or has already been used.');
    }
    currentUser?.role = role;
    update();
    if (Get.isRegistered<PanelState>()) {
      await Get.find<PanelState>().loadForCurrentUser();
    }
  }

  /// Re-sends the signup confirmation email — used by the "check your
  /// email" screen's "Resend" button.
  Future<void> resendConfirmationEmail(String email) async {
    await _supabase.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: SupabaseConfig.authRedirectUrl,
    );
  }

  /// Real Google OAuth via Supabase Auth. Opens the system browser / an
  /// in-app browser tab for consent, then redirects back into the app.
  ///
  /// Requires one-time setup that lives outside this codebase (this repo
  /// ships lib/ only, no android/ios/web folders):
  ///  1. Supabase Dashboard -> Authentication -> Providers -> enable Google,
  ///     with your OAuth client ID/secret from Google Cloud Console.
  ///  2. Register a redirect/callback URL scheme for the app (e.g.
  ///     `io.supabase.netrider://login-callback`) in the platform project —
  ///     see README.md "OAuth setup" for the exact native config.
  Future<void> signInWithGoogle({String? redirectTo}) async {
    isLoading = true;
    update();
    try {
      final ok = await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectTo ?? SupabaseConfig.oauthRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
        // Without this, Google silently signs the user back in with
        // whichever Google account is already active in the system
        // browser/webview, skipping the account picker entirely. This
        // forces Google to always show the chooser so the user can pick a
        // different account (or add one) instead of always landing on
        // whichever one they used last.
        queryParams: const {'prompt': 'select_account'},
      );
      if (!ok) {
        throw const AuthException('Could not open Google sign-in.');
      }
      // Session arrives asynchronously via onAuthStateChange once the user
      // finishes in the browser and is redirected back — see onInit().
    } finally {
      isLoading = false;
      update();
    }
  }

  /// Without an explicit [redirectTo], Supabase falls back to whatever
  /// "Site URL" is configured in the dashboard (Authentication -> URL
  /// Configuration) — which is often a stale/dead local dev address like
  /// `http://localhost:30000`. That's exactly the "reset link says the
  /// site refused to connect" symptom. Passing the same redirect used for
  /// Google sign-in fixes it: on mobile it's the app's own deep-link
  /// scheme, and on web it falls back to the page's current origin (see
  /// [SupabaseConfig.oauthRedirectUrl]).
  ///
  /// IMPORTANT: this URL (or a wildcard covering it, e.g. `http://localhost:*`
  /// for local web testing) must ALSO be added under Supabase Dashboard ->
  /// Authentication -> URL Configuration -> Redirect URLs, or Supabase will
  /// silently ignore it and use the Site URL default anyway.
  Future<void> resetPasswordForEmail(String email, {String? redirectTo}) async {
    await _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: redirectTo ?? SupabaseConfig.oauthRedirectUrl,
    );
  }

  Future<void> changePassword(String newPassword) async {
    await _supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> completeProfile({
    required String fullName,
    required String phone,
    required String dob,
    required String location,
    required String resumeFileName,
    String? resumeUrl,
  }) async {
    final userId = currentUser?.id ?? _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final updated = {
      'full_name': fullName.isNotEmpty ? fullName : (currentUser?.fullName ?? ''),
      'phone': phone,
      'dob': dob,
      'location': location,
      'resume_file_name': resumeFileName,
      'resume_url': resumeUrl ?? currentUser?.resumeUrl,
      'profile_complete': true,
    };
    await _supabase.from('profiles').update(updated).eq('id', userId);

    currentUser ??= UserModel(id: userId, fullName: fullName, email: '');
    currentUser!
      ..fullName = updated['full_name'] as String
      ..phone = phone
      ..dob = dob
      ..location = location
      ..resumeFileName = resumeFileName
      ..resumeUrl = updated['resume_url'] as String?
      ..profileComplete = true;
    update();
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    final userId = currentUser?.id;
    if (userId == null) return;
    currentUser?.notificationsEnabled = enabled;
    update();
    await _supabase
        .from('profiles')
        .update({'notifications_enabled': enabled}).eq('id', userId);
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    isLoggedIn = false;
    currentUser = null;
    _clearUserData();
    if (Get.isRegistered<PanelState>()) {
      Get.find<PanelState>().clear();
    }
    update();
  }

  Future<void> _loadUserData(String userId) async {
    final profileRow =
        await _supabase.from('profiles').select().eq('id', userId).maybeSingle();

    currentUser = profileRow != null
        ? UserModel.fromMap(profileRow)
        : UserModel(
            id: userId,
            fullName: '',
            email: _supabase.auth.currentUser?.email ?? '',
          );
    isLoggedIn = true;

    await _finalizeRoleAndCode(userId);

    final appRows = await _supabase
        .from('applications')
        .select()
        .eq('user_id', userId)
        .order('applied_date', ascending: false);
    applications
      ..clear()
      ..addAll((appRows as List).map((r) => ApplicationModel.fromMap(r)));

    final notifRows = await _supabase
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    notifications
      ..clear()
      ..addAll((notifRows as List).map((r) => NotificationModel.fromMap(r)));

    final certRows = await _supabase
        .from('certificates')
        .select()
        .eq('user_id', userId)
        .order('verified_at', ascending: false);
    certificates
      ..clear()
      ..addAll((certRows as List).map((r) => CertificateModel.fromMap(r)));

    final trainingRows = await _supabase
        .from('training_enrollments')
        .select()
        .eq('user_id', userId)
        .order('enrolled_at', ascending: false);
    trainingEnrollments
      ..clear()
      ..addAll((trainingRows as List)
          .map((r) => TrainingEnrollmentModel.fromMap(r)));

    final internshipRows = await _supabase
        .from('internship_applications')
        .select()
        .eq('user_id', userId)
        .order('applied_date', ascending: false);
    internshipApplications
      ..clear()
      ..addAll((internshipRows as List)
          .map((r) => InternshipApplicationModel.fromMap(r)));

    update();

    if (Get.isRegistered<PanelState>()) {
      await Get.find<PanelState>().loadForCurrentUser();
    }
  }

  // ---------------- Applications (Jobs) ----------------
  Future<void> applyToJob({
    required JobModel job,
    required String resumeFileName,
    String? resumeUrl,
    required String coverLetter,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) return;

    final application = ApplicationModel(
      id: '', // assigned by Supabase (uuid default)
      job: job,
      resumeFileName: resumeFileName,
      resumeUrl: resumeUrl,
      coverLetter: coverLetter,
      appliedDate: DateTime.now(),
    );
    final inserted = await _supabase
        .from('applications')
        .insert(application.toInsertMap(userId: userId))
        .select()
        .single();

    applications.insert(0, ApplicationModel.fromMap(inserted));
    await _addNotification(
      title: 'Your application for ${job.title} has been received',
      subtitle: job.company,
      type: NotificationType.job,
    );
    update();
  }

  int get applicationCount => applications.length;

  List<ApplicationModel> applicationsWithStatus(ApplicationStatus? status) {
    if (status == null) return applications;
    return applications.where((a) => a.status == status).toList();
  }

  // ---------------- Training enrollments ----------------
  bool isEnrolledIn(String trainingId) =>
      trainingEnrollments.any((e) => e.training.id == trainingId);

  Future<void> enrollInTraining(TrainingModel training, {String selectedDuration = ''}) async {
    final userId = currentUser?.id;
    if (userId == null) return;
    if (isEnrolledIn(training.id)) return;

    final enrollment = TrainingEnrollmentModel(
      id: '',
      training: training,
      selectedDuration: selectedDuration,
      enrolledAt: DateTime.now(),
    );
    final inserted = await _supabase
        .from('training_enrollments')
        .insert(enrollment.toInsertMap(userId: userId))
        .select()
        .single();
    trainingEnrollments.insert(0, TrainingEnrollmentModel.fromMap(inserted));
    await _addNotification(
      title: 'You enrolled in ${training.title}',
      subtitle: training.provider,
      type: NotificationType.course,
    );
    update();
  }

  int get coursesEnrolledCount => trainingEnrollments.length;

  // ---------------- Internship applications ----------------
  bool hasAppliedToInternship(String internshipId) =>
      internshipApplications.any((a) => a.internship.id == internshipId);

  Future<void> applyToInternship({
    required InternshipModel internship,
    String selectedDuration = '',
    required String resumeFileName,
    String? resumeUrl,
    required String coverLetter,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) return;

    final application = InternshipApplicationModel(
      id: '',
      internship: internship,
      selectedDuration: selectedDuration,
      resumeFileName: resumeFileName,
      resumeUrl: resumeUrl,
      coverLetter: coverLetter,
      appliedDate: DateTime.now(),
    );
    final inserted = await _supabase
        .from('internship_applications')
        .insert(application.toInsertMap(userId: userId))
        .select()
        .single();
    internshipApplications.insert(
        0, InternshipApplicationModel.fromMap(inserted));
    await _addNotification(
      title: 'Your application for ${internship.title} has been received',
      subtitle: internship.company,
      type: NotificationType.internship,
    );
    update();
  }

  int get internshipsOngoingCount => internshipApplications
      .where((a) => a.status != ApplicationStatus.rejected)
      .length;

  int get certificatesVerifiedCount =>
      certificates.where((c) => c.status == CertificateStatus.valid).length;

  // ---------------- Notifications ----------------
  Future<void> _addNotification({
    required String title,
    required String subtitle,
    required NotificationType type,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) return;
    if (currentUser?.notificationsEnabled == false) return;
    final notif = NotificationModel(
      id: '',
      title: title,
      subtitle: subtitle,
      time: DateTime.now(),
      type: type,
    );
    final inserted = await _supabase
        .from('notifications')
        .insert(notif.toInsertMap(userId: userId))
        .select()
        .single();
    notifications.insert(0, NotificationModel.fromMap(inserted));
  }

  int get unreadNotificationCount =>
      notifications.where((n) => !n.read).length;

  Future<void> markAllNotificationsRead() async {
    final userId = currentUser?.id;
    if (userId == null) return;
    for (final n in notifications) {
      n.read = true;
    }
    update();
    await _supabase
        .from('notifications')
        .update({'read': true})
        .eq('user_id', userId);
  }

  // ---------------- Certificates ----------------
  /// Real verification: looks the certificate ID up against
  /// `certificate_registry` — the table an issuer actually populates (see
  /// supabase/schema.sql). A certificate is valid only if a matching,
  /// non-revoked row exists; everything else is a genuine "not found" or
  /// "revoked" result, not a client-side guess.
  ///
  /// [fileName]/[fileBytes] are optional — if provided, the supporting PDF
  /// is uploaded to the private `certificates` storage bucket and its URL
  /// is stored alongside the verification record.
  Future<CertificateModel> verifyCertificate({
    required String certificateId,
    String? fileName,
    Uint8List? fileBytes,
  }) async {
    final userId = currentUser?.id;
    final trimmedId = certificateId.trim();

    // Case-insensitive, whitespace-tolerant lookup. A plain `.eq()` is an
    // exact byte-for-byte match, so a genuinely valid certificate typed or
    // scanned as e.g. "nr-2024-1001" instead of the registry's stored
    // "NR-2024-1001" would silently come back "not found" even though it's
    // really the same certificate — the "backend mismatch" symptom.
    // `ilike` (with `%`/`_` escaped so they're treated as literal characters
    // rather than SQL wildcards) matches regardless of case.
    final escapedId =
        trimmedId.replaceAll('%', r'\%').replaceAll('_', r'\_');
    final registryRow = await _supabase
        .from('certificate_registry')
        .select()
        .ilike('certificate_id', escapedId)
        .maybeSingle();

    final bool found = registryRow != null;
    final bool revoked = found && (registryRow['revoked'] as bool? ?? false);
    final bool isValid = found && !revoked;

    String? fileUrl;
    if (userId != null && fileName != null && fileBytes != null) {
      fileUrl = await uploadFile(
        bucket: 'certificates',
        fileName: fileName,
        bytes: fileBytes,
      );
    }

    final cert = CertificateModel(
      id: '',
      fileName: fileName ?? '',
      fileUrl: fileUrl,
      status: isValid ? CertificateStatus.valid : CertificateStatus.invalid,
      certificateId: trimmedId,
      holderName: found ? (registryRow['holder_name'] as String? ?? '') : '',
      course: found ? (registryRow['course'] as String? ?? '') : '',
      issueDate: found ? (registryRow['issue_date'] as String? ?? '') : '',
      reason: !found
          ? 'No certificate found with this ID in our records.'
          : revoked
              ? 'This certificate has been revoked by the issuer.'
              : '',
      verifiedAt: DateTime.now(),
    );

    if (userId == null) {
      // Guest verification isn't persisted — just return the result.
      return cert;
    }

    final inserted = await _supabase
        .from('certificates')
        .insert(cert.toInsertMap(userId: userId))
        .select()
        .single();
    final saved = CertificateModel.fromMap(inserted);
    certificates.insert(0, saved);
    await _addNotification(
      title: isValid
          ? 'Your certificate has been verified successfully.'
          : 'Certificate verification failed.',
      subtitle: trimmedId,
      type: NotificationType.system,
    );
    update();
    return saved;
  }

  // ---------------- Storage uploads ----------------
  /// Uploads raw file [bytes] to the given [bucket] under the current
  /// user's folder and returns a signed URL valid for 7 days.
  Future<String?> uploadFile({
    required String bucket,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) return null;
    // Namespace by a timestamp so re-uploading a same-named file doesn't
    // silently collide with (or fail to overwrite due to caching) a
    // previous version.
    final safeName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final path = '$userId/$safeName';
    await _supabase.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return _supabase.storage.from(bucket).createSignedUrl(path, 60 * 60 * 24 * 7);
  }
}