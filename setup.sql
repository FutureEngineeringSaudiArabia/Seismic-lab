-- قبل التشغيل: غيّري 1234 (في سطر insert) إلى الرقم السري الذي تختارينه لصفحة المعلمة.
-- ثم الصقي هذا كله في Supabase > SQL Editor واضغطي Run (مرة واحدة فقط).
create table if not exists results (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 60),
  grp text check (char_length(grp) <= 30),
  score int check (score between 0 and 10),
  total int check (total between 1 and 10),
  answers text check (char_length(answers) <= 10)
);
alter table results enable row level security;
-- الطالبات يضفن نتائجهن فقط، ولا يستطعن قراءة نتائج غيرهن
create policy "students can add results" on results for insert to anon with check (true);

create table if not exists lab_settings (pin text not null);
alter table lab_settings enable row level security;

-- المعلمة تقرأ النتائج بالرقم السري فقط
create or replace function get_results(p text)
returns setof results language sql security definer set search_path = public as $$
  select * from results
  where exists (select 1 from lab_settings where pin = p)
    and created_at >= now() - interval '1 day'
  order by created_at;
$$;
grant execute on function get_results(text) to anon;

insert into lab_settings (pin) values ('1234');

-- للتحقق من الرقم السري عند الدخول
create or replace function check_pin(p text)
returns boolean language sql security definer set search_path = public as $$
  select exists (select 1 from lab_settings where pin = p);
$$;
grant execute on function check_pin(text) to anon;
