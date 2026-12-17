-- MUTABA'AH database schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 role text not null check (role in ('teacher','parent')),
 full_name text,
 created_at timestamptz not null default now()
);
create table if not exists public.students (
 id uuid primary key default gen_random_uuid(),
 full_name text not null,
 class_name text,
 parent_name text,
 parent_email text,
 photo_url text,
 access_code text unique,
 level int not null default 1 check(level between 1 and 5),
 progress int not null default 0 check(progress between 0 and 100),
 strengths text,
 improvement text,
 teacher_note text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.parent_students (
 id uuid primary key default gen_random_uuid(),
 parent_id uuid not null references public.profiles(id) on delete cascade,
 student_id uuid not null references public.students(id) on delete cascade,
 unique(parent_id,student_id)
);
create table if not exists public.attendance (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id) on delete cascade,
 attendance_date date not null,
 status text not null check(status in ('hadir','izin','sakit','alpa')),
 created_at timestamptz not null default now(),
 unique(student_id,attendance_date)
);
create table if not exists public.progress_notes (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id) on delete cascade,
 note_date date not null default current_date,
 title text not null,
 content text not null,
 strengths text,
 improvement text,
 parent_message text,
 created_at timestamptz not null default now()
);
create table if not exists public.change_logs (
 id uuid primary key default gen_random_uuid(),
 actor_id uuid references auth.users(id),
 table_name text not null,
 record_id uuid,
 action text not null,
 changed_at timestamptz not null default now(),
 details jsonb
);

create or replace function public.is_teacher()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='teacher') $$;
create or replace function public.owns_student(sid uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.parent_students where parent_id=auth.uid() and student_id=sid) $$;

alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.parent_students enable row level security;
alter table public.attendance enable row level security;
alter table public.progress_notes enable row level security;
alter table public.change_logs enable row level security;

create policy "profile self read" on public.profiles for select using(id=auth.uid() or public.is_teacher());
create policy "teacher profile manage" on public.profiles for all using(public.is_teacher()) with check(public.is_teacher());
create policy "teacher manage students" on public.students for all using(public.is_teacher()) with check(public.is_teacher());
create policy "parent read linked student" on public.students for select using(public.owns_student(id));
create policy "teacher manage links" on public.parent_students for all using(public.is_teacher()) with check(public.is_teacher());
create policy "parent read own link" on public.parent_students for select using(parent_id=auth.uid());
create policy "teacher manage attendance" on public.attendance for all using(public.is_teacher()) with check(public.is_teacher());
create policy "parent read attendance" on public.attendance for select using(public.owns_student(student_id));
create policy "teacher manage notes" on public.progress_notes for all using(public.is_teacher()) with check(public.is_teacher());
create policy "parent read notes" on public.progress_notes for select using(public.owns_student(student_id));
create policy "teacher read logs" on public.change_logs for select using(public.is_teacher());
create policy "teacher write logs" on public.change_logs for insert with check(public.is_teacher());

-- SECURITY: Create teacher and parent auth users in Supabase Auth first.
-- Then insert corresponding profile rows using the same auth user UUID.
-- Link parent accounts to exactly their child using parent_students.
-- Never expose the service_role key in frontend code.
-- Parent code access RPC is intentionally omitted from public access. Prefer Supabase Auth
-- plus parent_students links for production-grade authentication.
