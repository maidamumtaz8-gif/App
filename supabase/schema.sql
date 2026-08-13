-- Net Rider — Supabase schema
-- Run this in Supabase Dashboard -> SQL Editor (or `supabase db push`).
-- Safe to re-run: guarded with IF NOT EXISTS / OR REPLACE where possible.

-- ============================================================
-- 1. profiles  (1:1 with auth.users)
-- ============================================================
create table if not exists public.profiles (
  id                    uuid primary key references auth.users (id) on delete cascade,
  full_name             text not null default '',
  email                 text not null default '',
  phone                 text not null default '',
  dob                   text not null default '',
  location              text not null default '',
  resume_file_name      text not null default '',
  resume_url            text,
  profile_complete      boolean not null default false,
  notifications_enabled boolean not null default true,
  created_at            timestamptz not null default now()
);

-- Safe to re-run on a database created from an older version of this file,
-- where `profiles` already existed without these columns.
alter table public.profiles add column if not exists resume_url text;
alter table public.profiles add column if not exists notifications_enabled boolean not null default true;

alter table public.profiles enable row level security;

drop policy if exists "profiles: select own" on public.profiles;
create policy "profiles: select own" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "profiles: insert own" on public.profiles;
create policy "profiles: insert own" on public.profiles
  for insert with check (auth.uid() = id);

drop policy if exists "profiles: update own" on public.profiles;
create policy "profiles: update own" on public.profiles
  for update using (auth.uid() = id);

-- Auto-create a blank profile row whenever a new auth user signs up.
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''), new.email)
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ============================================================
-- 2. applications
-- ============================================================
create table if not exists public.applications (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references auth.users (id) on delete cascade,
  job_id             text not null,
  job_title          text not null,
  job_company        text not null,
  resume_file_name   text not null default '',
  resume_url         text,
  cover_letter       text not null default '',
  status             text not null default 'applied'
                       check (status in ('applied', 'interview', 'offer', 'rejected')),
  applied_date       timestamptz not null default now()
);

alter table public.applications enable row level security;

drop policy if exists "applications: select own" on public.applications;
create policy "applications: select own" on public.applications
  for select using (auth.uid() = user_id);

drop policy if exists "applications: insert own" on public.applications;
create policy "applications: insert own" on public.applications
  for insert with check (auth.uid() = user_id);

drop policy if exists "applications: update own" on public.applications;
create policy "applications: update own" on public.applications
  for update using (auth.uid() = user_id);

-- Defensive: older databases created before resume_url existed.
alter table public.applications add column if not exists resume_url text;

-- ============================================================
-- 3. notifications
-- ============================================================
create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  title       text not null,
  subtitle    text not null default '',
  type        text not null default 'system'
                check (type in ('job', 'course', 'internship', 'system')),
  read        boolean not null default false,
  created_at  timestamptz not null default now()
);

alter table public.notifications enable row level security;

drop policy if exists "notifications: select own" on public.notifications;
create policy "notifications: select own" on public.notifications
  for select using (auth.uid() = user_id);

drop policy if exists "notifications: insert own" on public.notifications;
create policy "notifications: insert own" on public.notifications
  for insert with check (auth.uid() = user_id);

drop policy if exists "notifications: update own" on public.notifications;
create policy "notifications: update own" on public.notifications
  for update using (auth.uid() = user_id);

-- ============================================================
-- 4. certificates
-- ============================================================
create table if not exists public.certificates (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references auth.users (id) on delete cascade,
  file_name        text not null,
  file_url         text,
  status           text not null check (status in ('valid', 'invalid')),
  certificate_id   text not null,
  holder_name      text not null default '',
  course           text not null default '',
  issue_date       text not null default '',
  reason           text not null default '',
  verified_at      timestamptz not null default now()
);

alter table public.certificates enable row level security;

drop policy if exists "certificates: select own" on public.certificates;
create policy "certificates: select own" on public.certificates
  for select using (auth.uid() = user_id);

drop policy if exists "certificates: insert own" on public.certificates;
create policy "certificates: insert own" on public.certificates
  for insert with check (auth.uid() = user_id);

-- Defensive: older databases created before file_url existed.
alter table public.certificates add column if not exists file_url text;

-- ============================================================
-- 4b. certificate_registry — the "source of truth" a certificate is
-- checked against. In production this is populated by whoever issues
-- certificates (e.g. via the Supabase dashboard, an admin tool, or a
-- bulk import), never by app users — there is no insert/update policy
-- for regular users below on purpose. Verifying a certificate means
-- looking up its ID here, which is why it's readable by anyone
-- (including signed-out visitors), unlike every other table in this
-- schema.
-- ============================================================
create table if not exists public.certificate_registry (
  certificate_id  text primary key,
  holder_name     text not null,
  course          text not null,
  issue_date      text not null,
  issuer          text not null default 'Net Rider',
  revoked         boolean not null default false,
  created_at      timestamptz not null default now()
);

alter table public.certificate_registry enable row level security;

drop policy if exists "certificate_registry: public read" on public.certificate_registry;
create policy "certificate_registry: public read" on public.certificate_registry
  for select using (true);

-- A couple of demo rows so certificate verification works out of the box.
-- Replace/delete these once you're issuing real certificates.
insert into public.certificate_registry (certificate_id, holder_name, course, issue_date, issuer)
values
  ('NR-2024-1001', 'Ayesha Khan', 'Flutter Development', '10 May 2024', 'Net Rider'),
  ('NR-2024-1002', 'Bilal Ahmed', 'UI/UX Design Fundamentals', '02 Jun 2024', 'Net Rider')
on conflict (certificate_id) do nothing;

-- ============================================================
-- 4c. training_enrollments (Training tab -> real, persisted enrollments)
-- ============================================================
create table if not exists public.training_enrollments (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null references auth.users (id) on delete cascade,
  training_id      text not null,
  training_title   text not null,
  provider         text not null default '',
  status           text not null default 'enrolled'
                     check (status in ('enrolled', 'in_progress', 'completed')),
  enrolled_at      timestamptz not null default now(),
  unique (user_id, training_id)
);

alter table public.training_enrollments enable row level security;

drop policy if exists "training_enrollments: select own" on public.training_enrollments;
create policy "training_enrollments: select own" on public.training_enrollments
  for select using (auth.uid() = user_id);

drop policy if exists "training_enrollments: insert own" on public.training_enrollments;
create policy "training_enrollments: insert own" on public.training_enrollments
  for insert with check (auth.uid() = user_id);

drop policy if exists "training_enrollments: update own" on public.training_enrollments;
create policy "training_enrollments: update own" on public.training_enrollments
  for update using (auth.uid() = user_id);

-- ============================================================
-- 4d. internship_applications (Internships tab -> real, persisted applications)
-- ============================================================
create table if not exists public.internship_applications (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null references auth.users (id) on delete cascade,
  internship_id         text not null,
  internship_title      text not null,
  internship_company    text not null,
  resume_file_name      text not null default '',
  resume_url            text,
  cover_letter          text not null default '',
  status                text not null default 'applied'
                          check (status in ('applied', 'interview', 'offer', 'rejected')),
  applied_date          timestamptz not null default now()
);

alter table public.internship_applications enable row level security;

drop policy if exists "internship_applications: select own" on public.internship_applications;
create policy "internship_applications: select own" on public.internship_applications
  for select using (auth.uid() = user_id);

drop policy if exists "internship_applications: insert own" on public.internship_applications;
create policy "internship_applications: insert own" on public.internship_applications
  for insert with check (auth.uid() = user_id);

drop policy if exists "internship_applications: update own" on public.internship_applications;
create policy "internship_applications: update own" on public.internship_applications
  for update using (auth.uid() = user_id);

-- ============================================================
-- 5. Storage buckets (resumes, certificates) — private, per-user folders
-- ============================================================
insert into storage.buckets (id, name, public)
values ('resumes', 'resumes', false)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('certificates', 'certificates', false)
on conflict (id) do nothing;

-- Convention: files are stored at "<bucket>/<user_id>/<filename>" so the
-- policies below can check the first path segment against auth.uid().
drop policy if exists "resumes: rw own folder" on storage.objects;
create policy "resumes: rw own folder" on storage.objects
  for all using (bucket_id = 'resumes' and auth.uid()::text = (storage.foldername(name))[1])
  with check (bucket_id = 'resumes' and auth.uid()::text = (storage.foldername(name))[1]);

drop policy if exists "certificates: rw own folder" on storage.objects;
create policy "certificates: rw own folder" on storage.objects
  for all using (bucket_id = 'certificates' and auth.uid()::text = (storage.foldername(name))[1])
  with check (bucket_id = 'certificates' and auth.uid()::text = (storage.foldername(name))[1]);

-- ============================================================
-- 6. Helpful indexes (queries filter/order by these constantly)
-- ============================================================
create index if not exists applications_user_id_idx on public.applications (user_id);
create index if not exists notifications_user_id_idx on public.notifications (user_id);
create index if not exists certificates_user_id_idx on public.certificates (user_id);
create index if not exists training_enrollments_user_id_idx on public.training_enrollments (user_id);
create index if not exists internship_applications_user_id_idx on public.internship_applications (user_id);

-- ============================================================
-- 7. Migration: record which duration option the applicant/enrollee
--    picked (a listing can offer more than one duration — see the
--    admin panel's `duration_options` column on internships/trainings).
--    Safe to re-run.
-- ============================================================
alter table public.internship_applications
  add column if not exists selected_duration text not null default '';

-- ============================================================
-- 8. Student & Trainer Panel
--
-- NOTE: this section is kept in sync with the Admin Panel's
-- supabase/academy_schema.sql + supabase/additional_updates.sql,
-- which is the source of truth for these tables. Courses, invite
-- codes, enrollments, attendance, training reports and trainer
-- evaluations are all managed/owned by the Admin Panel — the app
-- only reads/writes rows within them (never creates the tables with
-- a different shape). Only daily_topics, student_weekly_feedback and
-- student_queries are app-only additions with no admin-panel
-- equivalent, so they're unaffected by this section.
-- ============================================================
-- 8a. profiles: role + trainer-only fields.
-- role is null until signup finishes (set from the verified code).
-- Matches academy_schema.sql's check (user/admin/trainer/student) —
-- if academy_schema.sql runs after this file the constraint is
-- replaced anyway, but declaring the full set here keeps this file
-- correct when run standalone too.
alter table public.profiles add column if not exists role text;
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('user', 'admin', 'trainer', 'student'));
alter table public.profiles add column if not exists specialization text not null default '';
alter table public.profiles add column if not exists experience_years text not null default '';
alter table public.profiles add column if not exists bio text not null default '';

-- Deprecated: a student's trainer is now derived from course_enrollments
-- (per-course, set by the admin), not stored directly on the profile.
-- Dropped so the two schemas can't disagree about where this lives.
alter table public.profiles drop column if exists trainer_id;

create or replace function public.is_admin()
returns boolean as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$ language sql stable security definer set search_path = public;

create or replace function public.is_trainer()
returns boolean as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'trainer'
  );
$$ language sql stable security definer set search_path = public;

-- ============================================================
-- 8b. courses — owned/managed by the Admin Panel. Trainers get
-- access to a course only once the admin assigns them a student on
-- it (see course_enrollments below); there is no trainer self-service
-- course creation any more.
-- ============================================================
create table if not exists public.courses (
  id            uuid primary key default gen_random_uuid(),
  title         text not null,
  description   text not null default '',
  created_at    timestamptz not null default now()
);

-- Bring an existing (trainer-owned) courses table in line with the
-- admin-panel shape, without losing any rows.
alter table public.courses add column if not exists level text not null default 'Beginner';
alter table public.courses add column if not exists duration text not null default '';
alter table public.courses add column if not exists is_active boolean not null default true;
alter table public.courses drop column if exists trainer_id;

alter table public.courses enable row level security;

drop policy if exists "courses: trainer manage own" on public.courses;
drop policy if exists "courses: admin all" on public.courses;
create policy "courses: admin all" on public.courses
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "courses: trainer read" on public.courses;
create policy "courses: trainer read" on public.courses
  for select using (public.is_trainer() or public.is_admin());

-- "courses: student read own" policy is created further down, right
-- after course_enrollments exists (it references that table).

-- ============================================================
-- 8c. trainer_invite_codes — admin-generated code a trainer redeems
-- to self-register as a trainer.
-- ============================================================
create table if not exists public.trainer_invite_codes (
  id            uuid primary key default gen_random_uuid(),
  code          text not null unique,
  note          text not null default '',
  created_by    uuid references public.profiles(id),
  used_by       uuid references public.profiles(id),
  used_at       timestamptz,
  is_active     boolean not null default true,
  expires_at    timestamptz,
  created_at    timestamptz not null default now()
);

alter table public.trainer_invite_codes enable row level security;

drop policy if exists "trainer_invite_codes: admin all" on public.trainer_invite_codes;
create policy "trainer_invite_codes: admin all" on public.trainer_invite_codes
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "trainer_invite_codes: authenticated lookup" on public.trainer_invite_codes;
create policy "trainer_invite_codes: authenticated lookup" on public.trainer_invite_codes
  for select using (auth.uid() is not null);

create or replace function public.redeem_trainer_invite(invite_code text)
returns boolean as $$
declare
  v_id uuid;
begin
  select id into v_id from public.trainer_invite_codes
    where code = invite_code
      and is_active = true
      and used_by is null
      and (expires_at is null or expires_at > now())
    limit 1;

  if v_id is null then
    return false;
  end if;

  update public.trainer_invite_codes
    set used_by = auth.uid(), used_at = now(), is_active = false
    where id = v_id;

  update public.profiles set role = 'trainer' where id = auth.uid();

  return true;
end;
$$ language plpgsql security definer set search_path = public;

grant execute on function public.redeem_trainer_invite(text) to anon, authenticated;

-- ============================================================
-- 8d. student_invite_codes — admin-generated code/link a student
-- redeems to self-register as a student, optionally pre-assigned to
-- a course + trainer.
-- ============================================================
create table if not exists public.student_invite_codes (
  id            uuid primary key default gen_random_uuid(),
  code          text not null unique,
  note          text not null default '',
  course_id     uuid references public.courses(id),
  trainer_id    uuid references public.profiles(id),
  created_by    uuid references public.profiles(id),
  used_by       uuid references public.profiles(id),
  used_at       timestamptz,
  is_active     boolean not null default true,
  expires_at    timestamptz,
  created_at    timestamptz not null default now()
);

alter table public.student_invite_codes enable row level security;

drop policy if exists "student_invite_codes: admin all" on public.student_invite_codes;
create policy "student_invite_codes: admin all" on public.student_invite_codes
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "student_invite_codes: authenticated lookup" on public.student_invite_codes;
create policy "student_invite_codes: authenticated lookup" on public.student_invite_codes
  for select using (auth.uid() is not null);

create or replace function public.redeem_student_invite(invite_code text)
returns boolean as $$
declare
  v_id uuid;
  v_course_id uuid;
  v_trainer_id uuid;
begin
  select id, course_id, trainer_id into v_id, v_course_id, v_trainer_id
    from public.student_invite_codes
    where code = invite_code
      and is_active = true
      and used_by is null
      and (expires_at is null or expires_at > now())
    limit 1;

  if v_id is null then
    return false;
  end if;

  update public.student_invite_codes
    set used_by = auth.uid(), used_at = now(), is_active = false
    where id = v_id;

  update public.profiles set role = 'student' where id = auth.uid();

  if v_course_id is not null then
    insert into public.course_enrollments (student_id, course_id, trainer_id)
    values (auth.uid(), v_course_id, v_trainer_id)
    on conflict (student_id, course_id) do nothing;
  end if;

  return true;
end;
$$ language plpgsql security definer set search_path = public;

grant execute on function public.redeem_student_invite(text) to anon, authenticated;

-- The app previously had its own parallel single-table signup_codes /
-- redeem_signup_code() system — replaced by the two admin-owned
-- tables/functions above. Drop the old ones if they exist.
drop function if exists public.redeem_signup_code(text, text);
drop table if exists public.signup_codes cascade;

-- ============================================================
-- 8e. course_enrollments — assigns a student to a course + trainer.
-- ============================================================
create table if not exists public.course_enrollments (
  id            uuid primary key default gen_random_uuid(),
  student_id    uuid not null references public.profiles(id) on delete cascade,
  course_id     uuid not null references public.courses(id) on delete cascade,
  trainer_id    uuid references public.profiles(id),
  status        text not null default 'assigned'
                  check (status in ('assigned', 'in_progress', 'completed', 'dropped')),
  assigned_at   timestamptz not null default now(),
  unique (student_id, course_id)
);

alter table public.course_enrollments enable row level security;

-- Backfills trainer_id in case this table already existed (from an
-- earlier run) without it.
alter table public.course_enrollments add column if not exists trainer_id uuid references public.profiles(id);

drop policy if exists "course_enrollments: admin all" on public.course_enrollments;
create policy "course_enrollments: admin all" on public.course_enrollments
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "course_enrollments: trainer read own" on public.course_enrollments;
create policy "course_enrollments: trainer read own" on public.course_enrollments
  for select using (trainer_id = auth.uid());

drop policy if exists "course_enrollments: student read own" on public.course_enrollments;
create policy "course_enrollments: student read own" on public.course_enrollments
  for select using (student_id = auth.uid());

-- redeem_student_invite() (a student signing up in the app) inserts
-- its own enrollment row directly, bypassing this policy via
-- security definer — no separate student-insert policy is needed.

create index if not exists course_enrollments_course_idx on public.course_enrollments (course_id);
create index if not exists course_enrollments_trainer_idx on public.course_enrollments (trainer_id);

-- Deferred from 8b: courses' student-read policy needs course_enrollments
-- to exist first.
drop policy if exists "courses: enrolled student read" on public.courses;
drop policy if exists "courses: student read own" on public.courses;
create policy "courses: student read own" on public.courses
  for select using (
    auth.uid() is not null and exists (
      select 1 from public.course_enrollments ce
      where ce.course_id = courses.id and ce.student_id = auth.uid()
    )
  );

-- Trainers need to see their students' basic profile info (name/email).
drop policy if exists "profiles: trainer read own students" on public.profiles;
create policy "profiles: trainer read own students" on public.profiles
  for select using (
    exists (
      select 1 from public.course_enrollments ce
      where ce.student_id = profiles.id and ce.trainer_id = auth.uid()
    )
  );

-- The app's old parallel enrollments table — replaced by
-- course_enrollments above.
drop table if exists public.student_course_enrollments cascade;

-- ============================================================
-- 8f. daily_topics — trainer posts what was covered each day.
-- (App-only feature; no admin-panel equivalent table.)
-- ============================================================
create table if not exists public.daily_topics (
  id            uuid primary key default gen_random_uuid(),
  course_id     uuid not null references public.courses(id) on delete cascade,
  trainer_id    uuid not null references public.profiles(id) on delete cascade,
  topic_date    date not null default current_date,
  title         text not null,
  description   text not null default '',
  created_at    timestamptz not null default now()
);

alter table public.daily_topics enable row level security;

-- Backfills trainer_id in case this table already existed (from an
-- earlier run) without it.
alter table public.daily_topics add column if not exists trainer_id uuid references public.profiles(id);

drop policy if exists "daily_topics: trainer manage own" on public.daily_topics;
create policy "daily_topics: trainer manage own" on public.daily_topics
  for all using (auth.uid() = trainer_id) with check (auth.uid() = trainer_id);

drop policy if exists "daily_topics: enrolled student read" on public.daily_topics;
create policy "daily_topics: enrolled student read" on public.daily_topics
  for select using (
    exists (
      select 1 from public.course_enrollments ce
      where ce.course_id = daily_topics.course_id and ce.student_id = auth.uid()
    )
  );

-- ============================================================
-- 8g. attendance_records — trainer marks, student reads own.
-- Same table the Admin Panel uses; 'leave' is kept as an extra
-- allowed status alongside the admin panel's present/absent/late/
-- excused so the app's existing "leave" option keeps working.
-- ============================================================
create table if not exists public.attendance_records (
  id            uuid primary key default gen_random_uuid(),
  student_id    uuid not null references public.profiles(id) on delete cascade,
  course_id     uuid not null references public.courses(id) on delete cascade,
  trainer_id    uuid references public.profiles(id),
  session_date  date not null default current_date,
  status        text not null default 'present',
  marked_by     uuid references public.profiles(id),
  notes         text not null default '',
  created_at    timestamptz not null default now(),
  unique (student_id, course_id, session_date)
);

alter table public.attendance_records drop constraint if exists attendance_records_status_check;
alter table public.attendance_records add constraint attendance_records_status_check
  check (status in ('present', 'absent', 'late', 'excused', 'leave'));

alter table public.attendance_records enable row level security;

-- Backfills trainer_id in case this table already existed (from an
-- earlier run) without it.
alter table public.attendance_records add column if not exists trainer_id uuid references public.profiles(id);

drop policy if exists "attendance_records: admin all" on public.attendance_records;
create policy "attendance_records: admin all" on public.attendance_records
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "attendance_records: trainer manage own students" on public.attendance_records;
create policy "attendance_records: trainer manage own students" on public.attendance_records
  for all using (auth.uid() = trainer_id) with check (auth.uid() = trainer_id);

drop policy if exists "attendance_records: student read own" on public.attendance_records;
create policy "attendance_records: student read own" on public.attendance_records
  for select using (auth.uid() = student_id);

create index if not exists attendance_records_student_idx on public.attendance_records (student_id);
create index if not exists attendance_records_trainer_idx on public.attendance_records (trainer_id);
create index if not exists attendance_records_course_idx on public.attendance_records (course_id);

-- The app's old parallel table — replaced by attendance_records above.
drop table if exists public.attendance cascade;

-- ============================================================
-- 8h. training_reports — student's weekly practical/theory report,
-- reviewed by the trainer. Same table the Admin Panel uses for daily
-- + weekly reports; extended (additively) with the app's original
-- weekly-report columns so nothing here changes on the Dart side.
-- ============================================================
create table if not exists public.training_reports (
  id              uuid primary key default gen_random_uuid(),
  student_id      uuid not null references public.profiles(id) on delete cascade,
  course_id       uuid not null references public.courses(id) on delete cascade,
  trainer_id      uuid references public.profiles(id),
  report_type     text not null default 'weekly' check (report_type in ('daily', 'weekly')),
  report_date     date not null default current_date,
  title           text not null default '',
  content         text not null default '',
  progress_score  int check (progress_score between 0 and 100),
  status          text not null default 'pending',
  created_at      timestamptz not null default now()
);

alter table public.training_reports drop constraint if exists training_reports_status_check;
alter table public.training_reports add constraint training_reports_status_check
  check (status in ('pending', 'submitted', 'reviewed'));

alter table public.training_reports add column if not exists trainer_id uuid references public.profiles(id);
alter table public.training_reports add column if not exists week_start date;
alter table public.training_reports add column if not exists practical_percent numeric not null default 0;
alter table public.training_reports add column if not exists theory_percent numeric not null default 0;
alter table public.training_reports add column if not exists summary text not null default '';
alter table public.training_reports add column if not exists trainer_comment text not null default '';
alter table public.training_reports add column if not exists submitted_at timestamptz not null default now();
alter table public.training_reports add column if not exists reviewed_at timestamptz;

drop index if exists training_reports_week_uidx;
create unique index training_reports_week_uidx
  on public.training_reports (student_id, course_id, week_start);

alter table public.training_reports enable row level security;

drop policy if exists "training_reports: admin all" on public.training_reports;
create policy "training_reports: admin all" on public.training_reports
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "training_reports: student manage own" on public.training_reports;
create policy "training_reports: student manage own" on public.training_reports
  for all using (auth.uid() = student_id) with check (auth.uid() = student_id);

drop policy if exists "training_reports: trainer manage own" on public.training_reports;
create policy "training_reports: trainer manage own" on public.training_reports
  for all using (trainer_id = auth.uid()) with check (trainer_id = auth.uid());

create index if not exists training_reports_status_idx on public.training_reports (status);
create index if not exists training_reports_course_idx on public.training_reports (course_id);
create index if not exists training_reports_student_idx on public.training_reports (student_id);
create index if not exists training_reports_trainer_idx on public.training_reports (trainer_id);

-- The app's old parallel table — replaced by training_reports above.
drop table if exists public.weekly_reports cascade;

-- ============================================================
-- 8i. student_weekly_feedback — student's feedback ABOUT the
-- training. (App-only feature; no admin-panel equivalent table.)
-- ============================================================
create table if not exists public.student_weekly_feedback (
  id            uuid primary key default gen_random_uuid(),
  student_id    uuid not null references public.profiles(id) on delete cascade,
  course_id     uuid not null references public.courses(id) on delete cascade,
  trainer_id    uuid not null references public.profiles(id) on delete cascade,
  week_start    date not null,
  rating        int not null check (rating between 1 and 5),
  comments      text not null default '',
  submitted_at  timestamptz not null default now(),
  unique (student_id, course_id, week_start)
);

alter table public.student_weekly_feedback enable row level security;

-- Backfills trainer_id in case this table already existed (from an
-- earlier run) without it.
alter table public.student_weekly_feedback add column if not exists trainer_id uuid references public.profiles(id);

drop policy if exists "student_weekly_feedback: student manage own" on public.student_weekly_feedback;
create policy "student_weekly_feedback: student manage own" on public.student_weekly_feedback
  for all using (auth.uid() = student_id) with check (auth.uid() = student_id);

drop policy if exists "student_weekly_feedback: trainer read own students" on public.student_weekly_feedback;
create policy "student_weekly_feedback: trainer read own students" on public.student_weekly_feedback
  for select using (auth.uid() = trainer_id);

-- ============================================================
-- 8j. trainer_evaluations — trainer's weekly rating OF a student.
-- Same table the Admin Panel uses; extended (additively) with a
-- week_start column so a trainer gives at most one evaluation per
-- student per week, matching the app's original behavior.
-- ============================================================
create table if not exists public.trainer_evaluations (
  id            uuid primary key default gen_random_uuid(),
  trainer_id    uuid not null references public.profiles(id),
  student_id    uuid not null references public.profiles(id) on delete cascade,
  course_id     uuid references public.courses(id) on delete cascade,
  rating        int not null check (rating between 1 and 5),
  feedback      text not null default '',
  created_at    timestamptz not null default now()
);

alter table public.trainer_evaluations add column if not exists trainer_id uuid references public.profiles(id);
alter table public.trainer_evaluations add column if not exists week_start date;

drop index if exists trainer_evaluations_week_uidx;
create unique index trainer_evaluations_week_uidx
  on public.trainer_evaluations (student_id, course_id, week_start);

alter table public.trainer_evaluations enable row level security;

drop policy if exists "trainer_evaluations: admin all" on public.trainer_evaluations;
create policy "trainer_evaluations: admin all" on public.trainer_evaluations
  for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "trainer_evaluations: trainer manage own" on public.trainer_evaluations;
create policy "trainer_evaluations: trainer manage own" on public.trainer_evaluations
  for all using (trainer_id = auth.uid()) with check (trainer_id = auth.uid());

drop policy if exists "trainer_evaluations: student read own" on public.trainer_evaluations;
create policy "trainer_evaluations: student read own" on public.trainer_evaluations
  for select using (student_id = auth.uid());

-- The app's old parallel table — replaced by trainer_evaluations above.
drop table if exists public.trainer_feedback cascade;

-- ============================================================
-- 8k. student_queries — student raises a problem, trainer replies.
-- (App-only feature; no admin-panel equivalent table.)
-- ============================================================
create table if not exists public.student_queries (
  id            uuid primary key default gen_random_uuid(),
  student_id    uuid not null references public.profiles(id) on delete cascade,
  course_id     uuid not null references public.courses(id) on delete cascade,
  trainer_id    uuid not null references public.profiles(id) on delete cascade,
  subject       text not null,
  message       text not null,
  status        text not null default 'open' check (status in ('open', 'answered')),
  reply         text not null default '',
  created_at    timestamptz not null default now(),
  replied_at    timestamptz
);

alter table public.student_queries enable row level security;

-- Backfills trainer_id in case this table already existed (from an
-- earlier run) without it.
alter table public.student_queries add column if not exists trainer_id uuid references public.profiles(id);

drop policy if exists "student_queries: student manage own" on public.student_queries;
create policy "student_queries: student manage own" on public.student_queries
  for all using (auth.uid() = student_id) with check (auth.uid() = student_id);

drop policy if exists "student_queries: trainer read own students" on public.student_queries;
create policy "student_queries: trainer read own students" on public.student_queries
  for select using (auth.uid() = trainer_id);

drop policy if exists "student_queries: trainer reply" on public.student_queries;
create policy "student_queries: trainer reply" on public.student_queries
  for update using (auth.uid() = trainer_id);

-- ============================================================
-- 8l. Indexes
-- ============================================================
create index if not exists daily_topics_course_id_idx on public.daily_topics (course_id);
create index if not exists student_weekly_feedback_trainer_id_idx on public.student_weekly_feedback (trainer_id);
create index if not exists trainer_evaluations_student_id_idx on public.trainer_evaluations (student_id);
create index if not exists student_queries_student_id_idx on public.student_queries (student_id);
create index if not exists student_queries_trainer_id_idx on public.student_queries (trainer_id);

alter table public.training_enrollments
  add column if not exists selected_duration text not null default '';
