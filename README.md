# Net Rider — Flutter App

Flutter + GetX frontend for Net Rider, backed by Supabase (Auth + Postgres +
Storage). Every feature listed below is wired to a real backend — no
placeholder buttons or mock data flows.

## Latest fixes

- **"Continue with LinkedIn" removed** from Login and Sign Up — only Google
  remains.
- **Google sign-in redirect fixed for web testing** (`flutter run -d chrome`
  or any web build): `SupabaseConfig.oauthRedirectUrl` now returns `null` on
  web instead of the mobile-only custom scheme, so `supabase_flutter` falls
  back to the page's own origin. Previously, testing on web always ended up
  at the dashboard's default Site URL (usually `http://localhost:3000`),
  which is exactly the "goes to a localhost error" symptom. On a real
  Android/iOS build, the *native* deep-link registration below is what
  fixes the same symptom.
- **Certificate ID verification made case/whitespace-tolerant**:
  verification now does a case-insensitive match against
  `certificate_registry` instead of an exact byte match, so e.g.
  `nr-2024-1001` now matches `NR-2024-1001`. If verification still fails
  for an ID you believe is valid, double check it was actually inserted
  into `certificate_registry` (see "Setting up Supabase" below) — an ID
  that only exists in your own verification history (the `certificates`
  table) or only in your head doesn't count.
- **QR scanner now shows a real message instead of a blank/black screen**
  when the camera can't start (e.g. permission denied or not declared) —
  see "Certificate QR scanning" below for why the camera may not open at
  all on a fresh build of this zip.
- **`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`
  reference files added** (see "This zip ships `lib/` only" below) with
  the exact camera permission, internet permission, package-visibility
  queries (for file upload), and OAuth deep-link registration this app
  needs — these were the underlying cause of the Google-redirect, QR
  camera, and certificate-upload issues on a real device build.

## Stack

| Layer          | Tech                                             |
|----------------|---------------------------------------------------|
| Frontend       | Flutter + GetX                                    |
| Backend        | Supabase                                           |
| Database       | PostgreSQL (via Supabase)                          |
| Storage        | Supabase Storage (resumes, certificates)           |
| Authentication | Supabase Auth (email/password + Google OAuth) |

## Screens included

1. Splash Screen
2. Home Dashboard (Guest View)
3. Login (email/password + Google)
4. Sign Up (Create Account)
5. Check Your Email (email confirmation pending)
6. Complete Profile (with real resume upload)
7. Jobs — Browse Jobs (filter by category)
8. Job Details
9. Apply Job (real resume upload)
10. Application Status (My Applications)
11. Training — Browse Trainings (filter by category)
12. Training Details / Enroll
13. Internships — Browse Internships (filter by category)
14. Internship Details
15. Apply Internship (real resume upload)
16. User Dashboard (logged-in Home)
17. Notifications
18. Certificate Verify (Certificate ID lookup + QR scan + file attach)
19. Verification Result
20. Settings (notifications toggle, change password, privacy/terms)
21. Profile Edit
22. Logout

## ⚠️ This zip ships `lib/` only (+ two reference platform files)

This export does **not** include full `android/`, `ios/`, or `web/` platform
project folders — Flutter generates those from a template, and most of what
they contain (Gradle wrapper binaries, launcher icon assets, Xcode project
files) can't usefully ship as loose text files in a zip. To run this app you
need an actual Flutter project shell:

```bash
# 1. From inside this extracted folder, generate the missing platform
#    projects. This does NOT touch your existing lib/, pubspec.yaml, or
#    supabase/ -- it only adds what's missing.
flutter create --org com.netrider --platforms=android,ios .

# 2. Drop in the two reference config files already included in this zip,
#    overwriting the ones `flutter create` just generated:
#      android/app/src/main/AndroidManifest.xml
#      ios/Runner/Info.plist
#    (If flutter create picked a different application label than
#    "Net Rider", that's fine -- the manifest/plist above only add the
#    permissions, package-visibility queries, and OAuth deep-link entries;
#    everything else is a normal generated file.)

flutter pub get
```

This matters for the three device-native bugs specifically: Google sign-in
not returning to the app, the QR scanner not opening the camera, and
certificate PDF upload -- all three need native config that only exists in
those platform folders, which is exactly what the two reference files above
add. See below for what each one fixes and why.

## Setting up Supabase

1. Create a project at [supabase.com](https://supabase.com) (free tier is fine).
2. Open **SQL Editor**, paste the contents of
   [`supabase/schema.sql`](supabase/schema.sql), and run it. It's safe to
   re-run on an existing project — every `CREATE TABLE`/`ALTER TABLE` is
   `IF NOT EXISTS` / defensive, so it will patch in any columns that were
   missing (this is what fixes "column does not exist" errors from an older
   version of this schema). It creates:
   - `profiles`, `applications`, `notifications`, `certificates`,
     `certificate_registry`, `training_enrollments`, `internship_applications`
   - Row Level Security policies so each user can only read/write their own
     rows (`certificate_registry` is the one exception — it's public-read,
     because verifying a certificate means looking it up there)
   - A trigger that auto-creates a blank `profiles` row when someone signs up
   - Private `resumes` and `certificates` Storage buckets with per-user
     folder policies
   - Two demo rows in `certificate_registry` (`NR-2024-1001`, `NR-2024-1002`)
     so certificate verification works immediately — delete these once you're
     issuing real certificates, and insert real ones the same way (this table
     is meant to be populated by whoever issues certificates, not by app
     users — there's no insert policy for regular users on purpose).
3. Go to **Project Settings → API** and copy the **Project URL** and **anon /
   public key**.
4. Wire them into the app — either:
   - Edit the defaults directly in `lib/config/supabase_config.dart`, or
   - Pass them at build/run time (preferred, keeps secrets out of source control):
     ```bash
     flutter run \
       --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
       --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
     ```
   If you skip this, the app shows a clear "Supabase Setup Required" screen
   at launch instead of crashing with a confusing network error.
5. In **Storage**, create two buckets named `resumes` and `certificates`
   (private) if `schema.sql`'s bucket policies didn't already create them —
   Supabase sometimes requires the bucket to exist before policies attach.

## Fixing "the confirmation link doesn't open" / making OAuth work

This was a real bug in the original code, not just a config gap: `signUp()`
used to treat the account as "logged in" immediately, even when Supabase's
"Confirm email" setting means there's no session yet. That silently broke
every subsequent database write (insert/update calls were rejected by Row
Level Security because there was no authenticated user). It's fixed now —
`signUp()` correctly detects this and shows a "Check your email" screen
instead. But the *link itself* not opening is a separate, one-time
configuration step:

**Why it happens:** when the app doesn't explicitly configure a redirect
URL, Supabase falls back to your project's default **Site URL**, which is
often the placeholder `http://localhost:3000`. On a phone, tapping that link
tries to load a local dev server that doesn't exist there — hence "the
browser doesn't load".

**The fix (one URL, registered in two places):**

The app already sends every email-confirmation and OAuth request with the
same redirect URL, `io.supabase.netrider://login-callback` (see
`SupabaseConfig.authRedirectUrl`). You need to register that exact URL in:

1. **Supabase Dashboard → Authentication → URL Configuration**
   Set **Site URL** to `io.supabase.netrider://login-callback` and add it
   again under **Redirect URLs**.

2. **Android** — `android/app/src/main/AndroidManifest.xml`, inside your
   launcher `<activity>`:
   ```xml
   <intent-filter android:autoVerify="true">
     <action android:name="android.intent.action.VIEW" />
     <category android:name="android.intent.category.DEFAULT" />
     <category android:name="android.intent.category.BROWSABLE" />
     <data android:scheme="io.supabase.netrider" android:host="login-callback" />
   </intent-filter>
   ```

3. **iOS** — `ios/Runner/Info.plist`:
   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>io.supabase.netrider</string>
       </array>
     </dict>
   </array>
   ```

Once both ends agree on the scheme, tapping the confirmation link (or
finishing Google sign-in) hands control back to the app instead of a dead
browser tab. Using a different bundle ID / package name? Change the scheme
to match and override it everywhere with:
```
--dart-define=AUTH_REDIRECT_URL=your.scheme://login-callback
```

**Also required for Google specifically:** enable the provider under
**Authentication → Providers** in the Supabase dashboard and supply your
OAuth client ID/secret from Google Cloud Console. When creating that OAuth
client, add Supabase's own callback URL (shown on that same dashboard page,
`https://<project-ref>.supabase.co/auth/v1/callback`) as an **Authorized
redirect URI** — this is a separate hop from the `io.supabase.netrider://`
scheme above: Google redirects to Supabase first, and only then does
Supabase redirect to the app.

Testing on web (`flutter run -d chrome`) instead of a real device? The app
already handles this automatically — `SupabaseConfig.oauthRedirectUrl`
returns `null` on web so `supabase_flutter` falls back to the page's own
origin instead of the mobile-only custom scheme, which is what used to
cause the "goes to a localhost error" symptom specifically when testing on
web.

## Certificate QR scanning — camera permission

The QR scanner (`mobile_scanner` package) needs a camera permission
declared natively — already included in the reference
`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`
files in this zip (see "This zip ships `lib/` only" above):

- **Android** — `AndroidManifest.xml`:
  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  ```
- **iOS** — `Info.plist`:
  ```xml
  <key>NSCameraUsageDescription</key>
  <string>Net Rider uses the camera to scan certificate QR codes.</string>
  ```

If you've already applied these and the camera still won't open, the
scanner now shows the actual reason on screen (permission denied,
unsupported device, etc.) instead of a blank black box — check that message
first. A "permission denied" message after the permission is declared means
it was refused at the OS level; the fix there is enabling it manually in
the device's per-app Settings, since Android/iOS only prompt once.

## What's wired up to Supabase (all real, no placeholders)

- **Auth**: sign up, login, logout, password reset, and Google OAuth via
  `supabase_flutter`'s `auth` client. Sessions persist across app restarts.
  `signUp()` correctly distinguishes "confirmed & logged in" from
  "confirmation email sent" instead of faking a session.
- **Profiles**: `completeProfile()` / profile editing / notification
  preference toggle all read and write the `profiles` table.
- **Resume uploads**: the file picker (`file_picker` package) reads real
  file bytes on every platform (including web) and uploads them to the
  `resumes` Storage bucket via `AppState.uploadFile()`; the returned signed
  URL is stored on the profile and on each job/internship application.
- **Applications**: applying to a job or internship inserts a row into
  `applications` / `internship_applications` and is immediately reflected in
  *My Applications* and the dashboard counters.
- **Training enrollment**: enrolling inserts into `training_enrollments`;
  the dashboard's "Courses Enrolled" count reads this table, not a hardcoded
  number.
- **Notifications**: applying to a job/internship, enrolling in training, and
  verifying a certificate all insert a row into `notifications` (skipped if
  the user has turned notifications off in Settings); "mark all read" updates
  Postgres too. The guest home page's bell icon jumps to the Notifications
  tab via `NavShellController`.
- **Certificates**: verification looks up the entered Certificate ID against
  `certificate_registry` — the table an issuer actually populates — so
  "valid"/"invalid" is a real database match, not client-side guesswork. An
  attached PDF (optional) is uploaded to the `certificates` bucket. QR
  scanning (`mobile_scanner`) reads a certificate ID from a QR code and runs
  the same verification.
- **Settings**: notification toggle and password change both write to
  Supabase for real.

## State management

`lib/providers/app_state.dart` is a `GetxController` registered once in
`main.dart` via `Get.put(AppState())`. Screens that need to rebuild on state
changes wrap their body in `GetBuilder<AppState>(builder: (appState) => ...)`;
screens that only need to call a method use `Get.find<AppState>()`.

`lib/providers/nav_shell_controller.dart` is a separate small GetX controller
that tracks which bottom-nav tab is active, so any screen nested inside
`MainNavShell` (like the guest dashboard's notification bell) can switch
tabs with `Get.find<NavShellController>().goTo(NavShellController.notifications)`.

## Project structure

```
lib/
  main.dart                      # Supabase init, app-wide responsive wrapper, config-check screen
  config/supabase_config.dart    # Supabase URL/anon key + canonical OAuth/email redirect URL
  theme/app_theme.dart           # colors & ThemeData
  utils/file_upload.dart         # real cross-platform file picker (file_picker wrapper)
  models/                        # UserModel, JobModel, InternshipModel, TrainingModel,
                                  # ApplicationModel, InternshipApplicationModel,
                                  # TrainingEnrollmentModel, NotificationModel, CertificateModel
  data/
    categories.dart              # kJobCategories / kInternshipCategories / kTrainingCategories
    jobs_data.dart                # static job listings (app content, not user data)
    internships_data.dart         # static internship listings
    trainings_data.dart           # static training/course catalog
  providers/
    app_state.dart               # GetX controller: auth, applications, notifications,
                                  # certificates, trainings, internships — all via Supabase
    nav_shell_controller.dart    # bottom-nav tab switching
  widgets/
    common_widgets.dart          # AppTextField, PrimaryButton, EmptyState, StatusPill, DashboardTile
    main_nav_shell.dart          # bottom nav bar (Home / Explore / Notifications / Profile)
  screens/                       # all screens
supabase/
  schema.sql                    # tables, RLS policies, auth trigger, storage bucket policies,
                                 # defensive ALTER TABLE statements, certificate_registry seed data
```

## Getting started

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
```

Requires Flutter 3.19+ (Dart 3.x).

## Job / Internship / Training categories

Jobs and Internships share the exact same seven categories (every job has a
matching internship track):

- AI Agentic Development
- Generative AI
- AI Digital Marketing
- YouTube Automation
- E-Commerce
- Full Stack Development
- App Development

All jobs and internships are posted by **The Net Rider**, Full Time, with no
salary/stipend field. Internships are additionally always **Unpaid**.

Training categories (12): Graphic Designing, AI Digital Marketing, Video
Animation & Editing, Web Development, App Development, E-Commerce, Data
Entry, Programming, Artificial Intelligence, Safety & Architecture, Full
Stack Web Development, Professional Certifications.

## Possible next steps

- Move `jobs_data.dart` / `internships_data.dart` / `trainings_data.dart`
  into their own Postgres tables if listings need to be managed dynamically
  (e.g. from an admin panel) instead of shipped with the app build.
- Add an admin tool or Supabase Edge Function for issuers to insert rows
  into `certificate_registry` instead of doing it manually via SQL Editor.
- Add push notifications (e.g. via Firebase Cloud Messaging) so the
  `notifications` table triggers a real device notification, not just an
  in-app one.
