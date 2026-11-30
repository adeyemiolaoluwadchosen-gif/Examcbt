-- Run this once in Supabase: SQL Editor, New query, paste, Run.
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text not null, class text, role text not null default 'student',
  created_at timestamptz default now());
create table results (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users on delete cascade,
  subject text, std text, cls text, mode text, score int, total int, secs int,
  created_at timestamptz default now());
create index on results (user_id, created_at desc);
alter table profiles enable row level security;
alter table results enable row level security;

create function is_teacher() returns boolean language sql security definer set search_path=public stable
as $$ select exists(select 1 from profiles where id=auth.uid() and role='teacher') $$;

create policy "read profiles" on profiles for select using (id=auth.uid() or is_teacher());
create policy "read results" on results for select using (user_id=auth.uid() or is_teacher());
create policy "add own results" on results for insert with check (user_id=auth.uid());

create function handle_new_user() returns trigger language plpgsql security definer set search_path=public
as $$ begin
  insert into profiles (id, full_name, class)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name','Student'), new.raw_user_meta_data->>'class');
  return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function handle_new_user();

-- After you create your own account in the app, make it a teacher (put your Gmail address):
-- update profiles set role='teacher' where id=(select id from auth.users where email='YOURGMAIL@gmail.com');

-- Added later: problem reports
create table reports (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users on delete cascade,
  subject text, std text, question text, options jsonb, answer_idx int,
  source text, note text, status text not null default 'open',
  created_at timestamptz default now());
alter table reports enable row level security;
create policy "add own reports" on reports for insert with check (user_id=auth.uid());
create policy "teacher reads reports" on reports for select using (is_teacher());
create policy "teacher updates reports" on reports for update using (is_teacher());

-- Added later: question bank in the database
create table bank (
  id bigint generated always as identity primary key,
  subject text not null, cls text not null default 'Any', std text not null default 'Any',
  q text not null, o jsonb not null, a int not null, e text, ai boolean not null default false,
  created_at timestamptz default now());
create index on bank (subject);
alter table bank enable row level security;
create policy "read bank" on bank for select using (auth.uid() is not null);
create policy "teacher adds bank" on bank for insert with check (is_teacher());
create policy "teacher edits bank" on bank for update using (is_teacher());
create policy "teacher deletes bank" on bank for delete using (is_teacher());

-- Added later: sponsors
create table sponsors (
  id bigint generated always as identity primary key,
  name text not null, message text, link text, logo text,
  active boolean not null default true, created_at timestamptz default now());
alter table sponsors enable row level security;
create policy "read sponsors" on sponsors for select using (true);
create policy "teacher adds sponsors" on sponsors for insert with check (is_teacher());
create policy "teacher edits sponsors" on sponsors for update using (is_teacher());
create policy "teacher deletes sponsors" on sponsors for delete using (is_teacher());

-- Added later: topics
alter table bank add column topic text;
create index on bank (subject, topic);
create table topic_results (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users on delete cascade,
  subject text not null, topic text not null, correct int not null, total int not null,
  created_at timestamptz default now());
create index on topic_results (user_id, created_at desc);
alter table topic_results enable row level security;
create policy "read topic results" on topic_results for select using (user_id=auth.uid() or is_teacher());
create policy "add own topic results" on topic_results for insert with check (user_id=auth.uid());

-- Added later: question pictures
alter table bank add column image text;
insert into storage.buckets (id, name, public) values ('question-images','question-images',true) on conflict (id) do nothing;
create policy "public read question images" on storage.objects for select using (bucket_id='question-images');
create policy "teacher adds question images" on storage.objects for insert with check (bucket_id='question-images' and public.is_teacher());
create policy "teacher updates question images" on storage.objects for update using (bucket_id='question-images' and public.is_teacher());
create policy "teacher deletes question images" on storage.objects for delete using (bucket_id='question-images' and public.is_teacher());
-- CLASS QUIZZES: run this whole file once in Supabase, SQL Editor, New query.
create table quizzes (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  cls text,
  minutes int not null default 20 check (minutes between 1 and 240),
  open boolean not null default true,
  reveal text not null default 'after_finish' check (reveal in ('after_finish','after_close')),
  created_by uuid references auth.users on delete set null,
  created_at timestamptz default now());

create table quiz_questions (
  id bigint generated always as identity primary key,
  quiz_id uuid not null references quizzes on delete cascade,
  pos int not null, q text not null, o jsonb not null, a int not null, e text, image text);
create index on quiz_questions (quiz_id, pos);

create table quiz_attempts (
  id bigint generated always as identity primary key,
  quiz_id uuid not null references quizzes on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  started_at timestamptz not null default now(),
  submitted_at timestamptz, score int, total int, answers jsonb,
  late boolean not null default false,
  unique (quiz_id, user_id));

alter table quizzes enable row level security;
alter table quiz_questions enable row level security;
alter table quiz_attempts enable row level security;

-- Only the teacher can read or change quizzes and questions (students never see answers directly).
create policy "teacher manages quizzes" on quizzes for all using (public.is_teacher()) with check (public.is_teacher());
create policy "teacher manages quiz questions" on quiz_questions for all using (public.is_teacher()) with check (public.is_teacher());
create policy "read own attempts" on quiz_attempts for select using (user_id = auth.uid() or public.is_teacher());
create policy "teacher deletes attempts" on quiz_attempts for delete using (public.is_teacher());

-- 1. Basic details of a quiz, for the "before you start" screen.
create or replace function quiz_info(p_code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare qz quizzes; att quiz_attempts; n int; st text;
begin
  if auth.uid() is null then raise exception 'login'; end if;
  select * into qz from quizzes where code = upper(trim(p_code));
  if qz.id is null then return jsonb_build_object('status','missing'); end if;
  select count(*) into n from quiz_questions where quiz_id = qz.id;
  select * into att from quiz_attempts where quiz_id = qz.id and user_id = auth.uid();
  if att.id is not null and att.submitted_at is not null then st := 'done';
  elsif att.id is null and not qz.open then st := 'closed';
  else st := 'ok'; end if;
  return jsonb_build_object('status',st,'title',qz.title,'cls',qz.cls,'minutes',qz.minutes,'count',n,'resume',(att.id is not null and att.submitted_at is null),'reveal',qz.reveal);
end $$;

-- 2. Start (or resume) the attempt. Sends the questions WITHOUT the answers.
create or replace function quiz_start(p_code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare qz quizzes; att quiz_attempts; rem int; qs jsonb;
begin
  if auth.uid() is null then raise exception 'login'; end if;
  select * into qz from quizzes where code = upper(trim(p_code));
  if qz.id is null then return jsonb_build_object('status','missing'); end if;
  select * into att from quiz_attempts where quiz_id = qz.id and user_id = auth.uid();
  if att.id is not null and att.submitted_at is not null then return jsonb_build_object('status','done','title',qz.title); end if;
  if att.id is null then
    if not qz.open then return jsonb_build_object('status','closed','title',qz.title); end if;
    insert into quiz_attempts (quiz_id, user_id) values (qz.id, auth.uid()) returning * into att;
  end if;
  rem := greatest(0, qz.minutes * 60 - extract(epoch from (now() - att.started_at))::int);
  select jsonb_agg(jsonb_build_object('id', id, 'q', q, 'o', o, 'image', image) order by pos)
    into qs from quiz_questions where quiz_id = qz.id;
  return jsonb_build_object('status','ok','title',qz.title,'minutes',qz.minutes,'remaining',rem,'questions',coalesce(qs,'[]'::jsonb));
end $$;

-- 3. Submit answers. Marks them on the server, then reveals the correct answers.
create or replace function quiz_submit(p_code text, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare qz quizzes; att quiz_attempts; sc int; tot int; rev jsonb; is_late boolean; ans jsonb; can_show boolean;
begin
  if auth.uid() is null then raise exception 'login'; end if;
  select * into qz from quizzes where code = upper(trim(p_code));
  if qz.id is null then return jsonb_build_object('status','missing'); end if;
  select * into att from quiz_attempts where quiz_id = qz.id and user_id = auth.uid() for update;
  if att.id is null then return jsonb_build_object('status','missing'); end if;
  if att.submitted_at is null then
    ans := coalesce(p_answers, '{}'::jsonb);
    select count(*), count(*) filter (where (ans ->> id::text) is not null and (ans ->> id::text)::int = a)
      into tot, sc from quiz_questions where quiz_id = qz.id;
    is_late := now() > att.started_at + make_interval(secs => qz.minutes * 60 + 120);
    update quiz_attempts set submitted_at = now(), score = sc, total = tot, answers = ans, late = is_late where id = att.id;
  else
    sc := att.score; tot := att.total; ans := coalesce(att.answers, '{}'::jsonb);
  end if;
  can_show := (qz.reveal = 'after_finish' or not qz.open);
  if can_show then
    select jsonb_agg(jsonb_build_object('id', id, 'q', q, 'o', o, 'a', a, 'e', e, 'image', image, 'chosen', ans ->> id::text) order by pos)
      into rev from quiz_questions where quiz_id = qz.id;
  end if;
  return jsonb_build_object('status','ok','title',qz.title,'score',sc,'total',tot,'hidden',(not can_show),'review',coalesce(rev,'[]'::jsonb));
end $$;

revoke all on function quiz_info(text), quiz_start(text), quiz_submit(text, jsonb) from public, anon;
grant execute on function quiz_info(text), quiz_start(text), quiz_submit(text, jsonb) to authenticated;
