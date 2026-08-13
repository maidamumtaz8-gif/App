# Student & Trainer Panel — What Was Added

## 1. Run the updated schema
Run `supabase/schema.sql` again on your Supabase project (it's all
`create table if not exists` / `add column if not exists`, so it's safe to
re-run on top of your existing database — nothing existing is dropped).

This adds: `courses`, `signup_codes`, `student_course_enrollments`,
`daily_topics`, `attendance`, `weekly_reports`, `student_weekly_feedback`,
`trainer_feedback`, `student_queries`, plus `role`/`trainer_id`/
`specialization`/`experience_years`/`bio` columns on `profiles`.

## 2. How signup now works
- Sign Up now asks the person to pick **Student** or **Trainer**, and enter
  a **Student Code** / **Trainer Code**.
- A demo trainer code `TRAINER-DEMO` is seeded automatically — use it to
  create your first trainer account.
- Once logged in as a trainer: go to **Panel → My Courses → New Course**,
  then **Generate Student Code** on that course. Share that code with a
  student — it auto-assigns them to you and that course when they sign up.
- Logging in afterwards just needs email + password — the app reads the
  saved role from Supabase and opens the right panel automatically.

## 3. Where everything lives
- New 3rd bottom tab, **Panel** — shows the Student Panel or Trainer Panel
  depending on the logged-in user's role.
- `lib/screens/panel/student/` — Course & Trainer info, Daily Topics,
  Attendance, Weekly Report (submit + history), Progress History,
  Weekly Feedback, Trainer Feedback (view), Queries. A reminder banner
  appears on the panel home once it's Thursday and that week's report is
  still unsubmitted.
- `lib/screens/panel/trainer/` — My Courses (create + generate student
  codes), My Students, per-student hub (mark attendance, weekly
  evaluation/rating, review reports), Daily Topic posting, all Student
  Reports (with a Pending filter), Student Queries (reply), Trainer
  Profile.
- `lib/providers/panel_state.dart` — all the data loading/actions for both
  panels, refreshed automatically after login/signup and cleared on logout.

## 4. Known simplifications worth knowing about
- Each student is assumed to be enrolled in **one** course/trainer at a
  time (matches "assigned trainer" in the spec). Extending to multiple
  courses per student is possible but would need enrollment picking added
  to a few screens.
- If your Supabase project requires email confirmation, the role/code is
  only finalized once a real session exists — if the user confirms on a
  **different device**, the app can't finish assigning the role (this is a
  general limitation of client-only "remember what I was doing" state, not
  specific to this feature). Turning off email confirmation for testing
  avoids this entirely.
