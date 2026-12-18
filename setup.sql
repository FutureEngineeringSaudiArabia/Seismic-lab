-- معمل الأمواج الزلزالية: آمن للتشغيل في مشروع Supabase موجود.
-- كل الأسماء تبدأ بـ seismic_lab_ فلا تلمس أي جدول أو دالة لمشروعك السابق.
-- قبل التشغيل: غيّري 1234 (في سطر insert) إلى الرقم السري لصفحة المعلمة.
-- ثم الصقي هذا كله في SQL Editor واضغطي Run مرة واحدة.

create table seismic_lab_results (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 60),
  grp text check (char_length(grp) <= 30),
  score int check (score between 0 and 10),
  total int check (total between 1 and 10),
  answers text check (char_length(answers) <= 10)
);
alter table seismic_lab_results enable row level security;
-- الطالبات يضفن نتائجهن فقط، ولا يستطعن قراءة نتائج غيرهن
grant insert on seismic_lab_results to anon;
create policy "seismic_lab students add" on seismic_lab_results for insert to anon with check (true);

create table seismic_lab_settings (pin text not null);
alter table seismic_lab_settings enable row level security;
insert into seismic_lab_settings (pin) values ('1234');

-- المعلمة تقرأ نتائج آخر يوم بالرقم السري فقط
create function seismic_lab_get_results(p text)
returns setof seismic_lab_results language sql security definer set search_path = public as $$
  select * from seismic_lab_results
  where exists (select 1 from seismic_lab_settings where pin = p)
    and created_at >= now() - interval '1 day'
  order by created_at;
$$;
grant execute on function seismic_lab_get_results(text) to anon;

create function seismic_lab_check_pin(p text)
returns boolean language sql security definer set search_path = public as $$
  select exists (select 1 from seismic_lab_settings where pin = p);
$$;
grant execute on function seismic_lab_check_pin(text) to anon;
