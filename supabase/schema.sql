-- 后庄學扶遊樂園 Supabase 初始資料表
-- 正式匯入學生資料前，請先由學校管理者檢查並測試 RLS 與角色流程。
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null,
 grade smallint check (grade between 1 and 6),
 class_name text, seat_no smallint,
 role text not null default 'student' check (role in ('student','teacher','admin')),
 created_at timestamptz not null default now()
);
create table if not exists public.staff_allowlist (
 user_id uuid primary key references auth.users(id) on delete cascade,
 staff_role text not null check (staff_role in ('teacher','admin')),
 created_at timestamptz not null default now()
);
create table if not exists public.questions (
 id uuid primary key default gen_random_uuid(),
 subject text not null check (subject in ('國語','數學','英語')),
 grade smallint not null check (grade between 1 and 6),
 unit_name text, difficulty smallint not null default 1 check (difficulty between 1 and 3),
 question_text text not null, options jsonb not null check (jsonb_typeof(options) = 'array'),
 correct_index smallint not null, explanation text,
 is_published boolean not null default false,
 created_by uuid references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.attempts (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.profiles(id) on delete cascade,
 subject text not null check (subject in ('國語','數學','英語')),
 grade smallint not null check (grade between 1 and 6),
 total_questions integer not null check (total_questions > 0),
 correct_count integer not null check (correct_count between 0 and total_questions),
 score_percent integer not null check (score_percent between 0 and 100),
 created_at timestamptz not null default now()
);
create table if not exists public.rewards (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.profiles(id) on delete cascade,
 reward_type text not null, points integer not null default 0, note text,
 created_at timestamptz not null default now()
);
create or replace function public.is_school_staff()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.staff_allowlist where user_id = auth.uid()) $$;
alter table public.profiles enable row level security;
alter table public.staff_allowlist enable row level security;
alter table public.questions enable row level security;
alter table public.attempts enable row level security;
alter table public.rewards enable row level security;
revoke all on public.profiles, public.staff_allowlist, public.questions, public.attempts, public.rewards from anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select on public.questions to authenticated;
grant insert, select on public.attempts to authenticated;
grant select on public.rewards to authenticated;
grant execute on function public.is_school_staff() to authenticated;
create policy "profile_self_or_staff_read" on public.profiles for select to authenticated using (id = auth.uid() or public.is_school_staff());
create policy "profile_self_create" on public.profiles for insert to authenticated with check (id = auth.uid() and role = 'student');
create policy "profile_self_update_limited" on public.profiles for update to authenticated using (id = auth.uid() or public.is_school_staff()) with check ((id = auth.uid() and role = 'student') or public.is_school_staff());
create policy "staff_read_allowlist" on public.staff_allowlist for select to authenticated using (user_id = auth.uid());
create policy "signed_in_read_published_questions" on public.questions for select to authenticated using (is_published = true or public.is_school_staff());
create policy "student_insert_own_attempts" on public.attempts for insert to authenticated with check (student_id = auth.uid());
create policy "student_or_staff_read_attempts" on public.attempts for select to authenticated using (student_id = auth.uid() or public.is_school_staff());
create policy "student_or_staff_read_rewards" on public.rewards for select to authenticated using (student_id = auth.uid() or public.is_school_staff());
create index if not exists attempts_student_created_idx on public.attempts(student_id, created_at desc);
create index if not exists questions_grade_subject_idx on public.questions(grade, subject) where is_published = true;
-- 上線前仍須完成：教師題庫寫入政策、帳號邀請／重設流程、稽核、備份及 RLS 實測。
-- 不可將 service_role / secret key 放入前端或公開 Repository。