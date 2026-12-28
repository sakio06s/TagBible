-- TagBible achievements. Additive, transactional and safe to re-run.
-- Requires existing personal/group schema. Never deletes original app records.
begin;
create schema if not exists tagbible_ach;
revoke all on schema tagbible_ach from public,anon,authenticated,service_role;
create table if not exists tagbible_ach.config(id text primary key,definition jsonb not null);
insert into tagbible_ach.config(id,definition) values
('reading_1','{"id":"reading_1","name":"第一顆種子","threshold":1,"motif":"seed","verse":"馬可福音 4:20","kind":"reading","condition":"累積完成 1 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_3','{"id":"reading_3","name":"嫩芽初長","threshold":3,"motif":"sprout","verse":"彼得前書 2:2","kind":"reading","condition":"累積完成 3 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_7','{"id":"reading_7","name":"話語同行","threshold":7,"motif":"book","verse":"詩篇 119:105","kind":"reading","condition":"累積完成 7 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_14','{"id":"reading_14","name":"向下扎根","threshold":14,"motif":"roots","verse":"歌羅西書 2:7","kind":"reading","condition":"累積完成 14 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_21','{"id":"reading_21","name":"溪水旁","threshold":21,"motif":"stream","verse":"詩篇 1:3","kind":"reading","condition":"累積完成 21 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_30','{"id":"reading_30","name":"漸漸成長","threshold":30,"motif":"tree","verse":"馬可福音 4:28","kind":"reading","condition":"累積完成 30 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_50','{"id":"reading_50","name":"日日更新","threshold":50,"motif":"sunrise","verse":"哥林多後書 4:16","kind":"reading","condition":"累積完成 50 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_75','{"id":"reading_75","name":"枝葉繁盛","threshold":75,"motif":"leaves","verse":"耶利米書 17:8","kind":"reading","condition":"累積完成 75 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_100','{"id":"reading_100","name":"百日足跡","threshold":100,"motif":"path","verse":"詩篇 119:133","kind":"reading","condition":"累積完成 100 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_180','{"id":"reading_180","name":"四季同行","threshold":180,"motif":"seasons","verse":"傳道書 3:1","kind":"reading","condition":"累積完成 180 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_270','{"id":"reading_270","name":"結出果實","threshold":270,"motif":"fruit","verse":"約翰福音 15:5","kind":"reading","condition":"累積完成 270 個不同經文日期的讀經打卡","public":true}'::jsonb),
('reading_365','{"id":"reading_365","name":"恩典滿年","threshold":365,"motif":"annual","verse":"詩篇 65:11","kind":"reading","condition":"累積完成 365 個不同經文日期的讀經打卡","public":true}'::jsonb),
('highlight_first','{"id":"highlight_first","name":"珍藏話語","threshold":1,"motif":"gem","condition":"首次畫記經文","metric":"highlight","kind":"special","verse":"詩篇 119:11","public":true}'::jsonb),
('share_first','{"id":"share_first","name":"彼此分享","threshold":1,"motif":"hands","condition":"首次發表讀經心得","metric":"share","kind":"special","verse":"約翰一書 1:3","public":true}'::jsonb),
('highlight_7','{"id":"highlight_7","name":"心中存記","threshold":7,"motif":"heartbook","condition":"累積 7 個不同經文日期有畫記","metric":"highlight","kind":"special","verse":"歌羅西書 3:16","public":true}'::jsonb),
('share_7','{"id":"share_7","name":"分享領受","threshold":7,"motif":"lantern","condition":"累積 7 個不同經文日期有讀經心得分享","metric":"share","kind":"special","verse":"詩篇 96:3","public":true}'::jsonb),
('reply_7','{"id":"reply_7","name":"彼此建立","threshold":7,"motif":"bridge","condition":"累積 7 個不同操作日期回應其他成員","metric":"reply","kind":"special","verse":"帖撒羅尼迦前書 5:11","public":true}'::jsonb),
('restart_3','{"id":"restart_3","name":"新的開始","threshold":3,"motif":"renewal","condition":"讀經中斷至少 7 天後重新連續讀經 3 天","metric":"restart","kind":"special","verse":"耶利米哀歌 3:22-23","public":false}'::jsonb),
('full_month','{"id":"full_month","name":"日日同行","threshold":1,"motif":"calendar","condition":"完成任一完整日曆月份的每日經文","metric":"month","kind":"special","verse":"詩篇 90:12","public":true}'::jsonb),
('steady_21','{"id":"steady_21","name":"不住前行","threshold":45,"motif":"compass","condition":"完成連續45天每日讀經","metric":"steady","kind":"special","verse":"加拉太書 6:9","public":true}'::jsonb),
('member_weekly_1','{"id":"member_weekly_1","name":"初次同行","threshold":1,"motif":"pair","verse":"傳道書 4:9","kind":"member","condition":"參與 1 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_3','{"id":"member_weekly_3","name":"同心同行","threshold":3,"motif":"linked","verse":"腓立比書 2:2","kind":"member","condition":"參與 3 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_5','{"id":"member_weekly_5","name":"彼此扶持","threshold":5,"motif":"shelter","verse":"加拉太書 6:2","kind":"member","condition":"參與 5 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_10','{"id":"member_weekly_10","name":"一同扎根","threshold":10,"motif":"grove","verse":"以弗所書 3:17","kind":"member","condition":"參與 10 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_20','{"id":"member_weekly_20","name":"同心成長","threshold":20,"motif":"wreath","verse":"以弗所書 4:15","kind":"member","condition":"參與 20 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_30','{"id":"member_weekly_30","name":"恩典同行","threshold":30,"motif":"dove","verse":"詩篇 133:1","kind":"member","condition":"參與 30 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('member_weekly_52','{"id":"member_weekly_52","name":"一路同行","threshold":52,"motif":"crown","verse":"希伯來書 10:24-25","kind":"member","condition":"參與 52 個正式達標週次，每週至少貢獻一次打卡","public":true}'::jsonb),
('group_30','{"id":"group_30","name":"一起播種","threshold":30,"motif":"seed","verse":"詩篇 126:5","kind":"group","condition":"小組累積 30 次有效打卡","public":true}'::jsonb),
('group_100','{"id":"group_100","name":"一起萌芽","threshold":100,"motif":"sprout","verse":"哥林多前書 3:6","kind":"group","condition":"小組累積 100 次有效打卡","public":true}'::jsonb),
('group_300','{"id":"group_300","name":"一起扎根","threshold":300,"motif":"roots","verse":"歌羅西書 2:7","kind":"group","condition":"小組累積 300 次有效打卡","public":true}'::jsonb),
('group_500','{"id":"group_500","name":"枝葉繁盛","threshold":500,"motif":"leaves","verse":"約翰福音 15:8","kind":"group","condition":"小組累積 500 次有效打卡","public":true}'::jsonb),
('group_1000','{"id":"group_1000","name":"一同成長","threshold":1000,"motif":"grove","verse":"以弗所書 4:16","kind":"group","condition":"小組累積 1,000 次有效打卡","public":true}'::jsonb),
('group_2000','{"id":"group_2000","name":"結出果實","threshold":2000,"motif":"fruit","verse":"加拉太書 5:22-23","kind":"group","condition":"小組累積 2,000 次有效打卡","public":true}'::jsonb),
('group_3650','{"id":"group_3650","name":"恩典滿溢","threshold":3650,"motif":"annual","verse":"詩篇 23:5","kind":"group","condition":"小組累積 3,650 次有效打卡","public":true}'::jsonb),
('group_weekly_1','{"id":"group_weekly_1","name":"一同起步","threshold":1,"motif":"pair","verse":"詩篇 119:105","kind":"groupWeekly","condition":"小組累積 1 個正式達標週次","public":true}'::jsonb),
('group_weekly_3','{"id":"group_weekly_3","name":"同行三程","threshold":3,"motif":"linked","verse":"腓立比書 1:27","kind":"groupWeekly","condition":"小組累積 3 個正式達標週次","public":true}'::jsonb),
('group_weekly_5','{"id":"group_weekly_5","name":"同心扶持","threshold":5,"motif":"shelter","verse":"腓立比書 3:14","kind":"groupWeekly","condition":"小組累積 5 個正式達標週次","public":true}'::jsonb),
('group_weekly_10','{"id":"group_weekly_10","name":"扎根同行","threshold":10,"motif":"grove","verse":"詩篇 92:13","kind":"groupWeekly","condition":"小組累積 10 個正式達標週次","public":true}'::jsonb),
('group_weekly_20','{"id":"group_weekly_20","name":"成長之路","threshold":20,"motif":"wreath","verse":"以賽亞書 40:31","kind":"groupWeekly","condition":"小組累積 20 個正式達標週次","public":true}'::jsonb),
('group_weekly_30','{"id":"group_weekly_30","name":"恩典相伴","threshold":30,"motif":"dove","verse":"希伯來書 4:16","kind":"groupWeekly","condition":"小組累積 30 個正式達標週次","public":true}'::jsonb),
('group_weekly_52','{"id":"group_weekly_52","name":"滿年同行","threshold":52,"motif":"crown","verse":"雅各書 1:12","kind":"groupWeekly","condition":"小組累積 52 個正式達標週次","public":true}'::jsonb),
('halo_1','{"level":1,"days":3,"color":"#23b950","accent":"#78ef73","family":"green","weight":2,"glow":6,"rings":1,"stars":0,"id":"halo_1","kind":"halo"}'::jsonb),
('halo_2','{"level":2,"days":6,"color":"#09e54e","accent":"#b7ff67","family":"green","weight":2,"glow":8,"rings":2,"stars":0,"id":"halo_2","kind":"halo"}'::jsonb),
('halo_3','{"level":3,"days":9,"color":"#e9b900","accent":"#ffe84e","family":"yellow","weight":2,"glow":10,"rings":1,"stars":0,"id":"halo_3","kind":"halo"}'::jsonb),
('halo_4','{"level":4,"days":12,"color":"#ffd100","accent":"#fff6a1","family":"yellow","weight":2,"glow":12,"rings":2,"stars":0,"id":"halo_4","kind":"halo"}'::jsonb),
('halo_5','{"level":5,"days":15,"color":"#168bff","accent":"#7cd4ff","family":"blue","weight":2,"glow":14,"rings":1,"stars":0,"id":"halo_5","kind":"halo"}'::jsonb),
('halo_6','{"level":6,"days":18,"color":"#2968ff","accent":"#a0e9ff","family":"blue","weight":2,"glow":16,"rings":2,"stars":0,"id":"halo_6","kind":"halo"}'::jsonb),
('halo_7','{"level":7,"days":21,"color":"#11d57b","accent":"#a54dff","family":"greenpurple","weight":2,"glow":18,"rings":1,"stars":0,"id":"halo_7","kind":"halo"}'::jsonb),
('halo_8','{"level":8,"days":24,"color":"#11d57b","accent":"#a54dff","family":"greenpurple","weight":2,"glow":20,"rings":2,"stars":1,"id":"halo_8","kind":"halo"}'::jsonb),
('halo_9','{"level":9,"days":27,"color":"#ff2d91","accent":"#00bee8","family":"pinkcyan","weight":2,"glow":22,"rings":1,"stars":1,"id":"halo_9","kind":"halo"}'::jsonb),
('halo_10','{"level":10,"days":30,"color":"#ff2d91","accent":"#00bee8","family":"pinkcyan","weight":2,"glow":24,"rings":2,"stars":2,"id":"halo_10","kind":"halo"}'::jsonb),
('halo_11','{"level":11,"days":33,"color":"#c28a31","accent":"#fff5ce","family":"gold","weight":2,"glow":26,"rings":3,"stars":3,"id":"halo_11","kind":"halo"}'::jsonb),
('_rules','{"id":"_rules","weeklyMultiplier":3}'::jsonb)
on conflict(id) do update set definition=excluded.definition;
create table if not exists tagbible_ach.readings(user_id uuid references auth.users(id) on delete cascade,day date,personal boolean not null default false,shared boolean not null default false,first_at timestamptz not null default clock_timestamp(),historical boolean not null default false,primary key(user_id,day));
create table if not exists tagbible_ach.activity(user_id uuid references auth.users(id) on delete cascade,kind text,day date,first_at timestamptz not null default clock_timestamp(),primary key(user_id,kind,day));
create table if not exists tagbible_ach.contributions(group_id uuid references public.eyebible_groups(id),user_id uuid references auth.users(id) on delete cascade,day date,active boolean not null default true,first_at timestamptz not null default clock_timestamp(),historical boolean not null default false,primary key(group_id,user_id,day));
create table if not exists tagbible_ach.targets(group_id uuid references public.eyebible_groups(id),week date,participants integer not null check(participants>0 and participants<=100000),primary key(group_id,week));
-- Server receipt time of the latest activation, independent from scripture date.
alter table tagbible_ach.contributions add column if not exists credited_at timestamptz;
update tagbible_ach.contributions set credited_at=first_at where credited_at is null;
alter table tagbible_ach.contributions alter column credited_at set default clock_timestamp();
alter table tagbible_ach.contributions alter column credited_at set not null;
create table if not exists tagbible_ach.weeks(group_id uuid references public.eyebible_groups(id),week date,target_participants integer not null,target integer not null,completed integer not null default 0,achieved_at timestamptz,finalized_at timestamptz,primary key(group_id,week));
create table if not exists tagbible_ach.participation(user_id uuid references auth.users(id) on delete cascade,week date,group_id uuid references public.eyebible_groups(id),qualifying integer not null,achieved_at timestamptz not null,primary key(user_id,week));
create table if not exists tagbible_ach.personal_awards(user_id uuid references auth.users(id) on delete cascade,achievement_id text references tagbible_ach.config(id),unlocked_at timestamptz not null,metadata jsonb not null default '{}',primary key(user_id,achievement_id));
-- Private, per-user backup and one-time eligibility boundary for revised badge rules.
create table if not exists tagbible_ach.rule_resets(user_id uuid references auth.users(id) on delete cascade,achievement_id text references tagbible_ach.config(id),rule_version text,reset_at timestamptz not null,reading_cutoff date,award jsonb not null,post_reset_days date[] not null default '{}',events jsonb not null default '[]',notifications jsonb not null default '[]',primary key(user_id,achievement_id,rule_version));
create table if not exists tagbible_ach.group_awards(group_id uuid references public.eyebible_groups(id),achievement_id text references tagbible_ach.config(id),unlocked_at timestamptz not null,metadata jsonb not null default '{}',primary key(group_id,achievement_id));
create table if not exists tagbible_ach.halos(user_id uuid references auth.users(id) on delete cascade,level integer check(level between 1 and 11),first_at timestamptz not null,primary key(user_id,level));
alter table tagbible_ach.halos drop constraint if exists halos_level_check;
alter table tagbible_ach.halos add constraint halos_level_check check(level between 1 and 11);
create table if not exists tagbible_ach.events(id uuid primary key default gen_random_uuid(),event_key text unique not null,kind text not null,user_id uuid references auth.users(id) on delete cascade,group_id uuid references public.eyebible_groups(id),created_at timestamptz not null default clock_timestamp(),data jsonb not null default '{}');
create table if not exists tagbible_ach.notifications(event_id uuid references tagbible_ach.events(id) on delete cascade,user_id uuid references auth.users(id) on delete cascade,popup_shown_at timestamptz,popup_ack_at timestamptz,read_at timestamptz,primary key(event_id,user_id));
alter table tagbible_ach.notifications add column if not exists claim_token text;
create table if not exists tagbible_ach.migrations(user_id uuid primary key references auth.users(id) on delete cascade,done_at timestamptz not null default clock_timestamp());
create index if not exists ach_contribution_group on tagbible_ach.contributions(group_id,day) where active;
create index if not exists ach_notice_user on tagbible_ach.notifications(user_id) where read_at is null;
do $$declare t text;begin for t in select tablename from pg_tables where schemaname='tagbible_ach' loop execute format('alter table tagbible_ach.%I enable row level security',t);end loop;end$$;
revoke all on all tables in schema tagbible_ach from public,anon,authenticated,service_role;

create or replace function tagbible_ach.today() returns date language sql stable as $$select (now() at time zone 'Asia/Taipei')::date$$;
create or replace function tagbible_ach.week(d date) returns date language sql immutable as $$select d-extract(dow from d)::integer$$;
create or replace function tagbible_ach.date(s text) returns date language plpgsql immutable as $$declare d date;begin if s !~ '^\d{4}-\d{2}-\d{2}$' then return null;end if;d:=s::date;if d::text<>s then return null;end if;return d;exception when others then return null;end$$;
-- JSON key spacing in existing snapshots is significant; use array lookup rather than serialization.
create or replace function tagbible_ach.reading_day(records jsonb,k text) returns date language plpgsql immutable as $$declare x record;p jsonb;d date;begin
 d:=tagbible_ach.date(coalesce(records->('["readings",'||to_jsonb(k)::text||']')->>'date',records->jsonb_build_array('readings',k)::text->>'date'));if d is not null then return d;end if;d:=tagbible_ach.date(k);if d is not null then return d;end if;
 for x in select key,value from jsonb_each(records) loop
  begin p:=x.key::jsonb;exception when others then continue;end;
  if p->>0='readings' and p->>1=k then return tagbible_ach.date(x.value->>'date');end if;
 end loop;return tagbible_ach.date(k);
end$$;
-- Exact consecutive dates. A recalled award needs a valid post-reset activation
-- inside its qualifying run, so passive sync cannot immediately restore it.
create or replace function tagbible_ach.steady_days(u uuid,p_reaward boolean default false) returns integer language sql stable security definer set search_path=pg_catalog,public as $$
 with boundary as(select post_reset_days from tagbible_ach.rule_resets where user_id=u and achievement_id='steady_21' and rule_version='consecutive_45_v1'),
 ordered as(select day,day-(row_number() over(order by day))::integer segment from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today()),
 runs as(select count(*) n,bool_or(day=any(coalesce((select post_reset_days from boundary),'{}'::date[]))) changed from ordered group by segment)
 select coalesce(max(n),0)::integer from runs where not p_reaward or not exists(select 1 from boundary) or changed
$$;
create or replace function tagbible_ach.steady_activation() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 if (new.personal or new.shared) and new.day<=tagbible_ach.today() then
  if tg_op='INSERT' or not(old.personal or old.shared) then
   update tagbible_ach.rule_resets set post_reset_days=array_append(post_reset_days,new.day)
   where user_id=new.user_id and achievement_id='steady_21' and rule_version='consecutive_45_v1' and not(new.day=any(post_reset_days));
  end if;
 end if;return new;
end$$;
drop trigger if exists ach_steady_activation on tagbible_ach.readings;
create trigger ach_steady_activation after insert or update of personal,shared on tagbible_ach.readings for each row execute function tagbible_ach.steady_activation();
create or replace function tagbible_ach.stats(u uuid) returns jsonb language plpgsql stable security definer set search_path=pg_catalog,public as $$
declare total integer;last_day date;streak integer:=0;longest integer:=0;level integer:=0;d date;run integer:=0;previous date;restart_run boolean:=false;steady integer:=0;begin
 select count(*),max(day) into total,last_day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today();
 for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today() order by day loop if previous is not null and d-previous>=8 then restart_run:=true;elsif d is distinct from previous+1 then restart_run:=false;end if;run:=case when d=previous+1 then run+1 else 1 end;longest:=greatest(longest,run);previous:=d;if d>=tagbible_ach.today()-3 then streak:=greatest(streak,run);end if;end loop;
 steady:=longest;
 select coalesce(max((definition->>'level')::integer),0) into level from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=streak;
 return jsonb_build_object('total',total,'last',last_day,'streak',streak,'longest',longest,'level',level,'participation',(select count(*) from tagbible_ach.participation where user_id=u),'metrics',jsonb_build_object('steady',steady,'restart',case when restart_run and last_day>=tagbible_ach.today()-3 then least(run,3) else 0 end,'month',(select count(*) from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1)x where c=extract(day from m+interval '1 month -1 day')),'highlight',(select count(*) from tagbible_ach.activity where user_id=u and kind='highlight'),'share',(select count(*) from tagbible_ach.activity where user_id=u and kind='share'),'reply',(select count(*) from tagbible_ach.activity where user_id=u and kind='reply')));
end$$;
-- Lean public-avatar calculation: no private metrics or award scans per avatar.
create or replace function tagbible_ach.halo(u uuid) returns integer language sql stable security definer set search_path=pg_catalog,public as $$
 with ordered as(select day,day-(row_number() over(order by day))::integer segment from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today()),
 runs as(select count(*) n,max(day) last_day from ordered group by segment),
 current_run as(select coalesce(max(n),0) n from runs where last_day>=tagbible_ach.today()-3)
 select coalesce(max((definition->>'level')::integer),0) from tagbible_ach.config,current_run where definition->>'kind'='halo' and (definition->>'days')::integer<=current_run.n
$$;
create or replace function tagbible_ach.emit(k text,kind text,u uuid,g uuid,data jsonb,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$declare eid uuid;begin
 if silent then return;end if;
 insert into tagbible_ach.events(event_key,kind,user_id,group_id,data) values(k,kind,u,g,data) on conflict(event_key) do nothing returning id into eid;
 if eid is null then return;end if;
 if u is not null then insert into tagbible_ach.notifications(event_id,user_id) values(eid,u) on conflict do nothing;
 else insert into tagbible_ach.notifications(event_id,user_id) select eid,user_id from public.eyebible_members where group_id=g on conflict do nothing;end if;
end$$;
create or replace function tagbible_ach.award(u uuid,g uuid,badge text,at_time timestamptz,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$declare n integer;begin
 if u is not null then insert into tagbible_ach.personal_awards values(u,badge,at_time,jsonb_build_object('historical',silent)) on conflict do nothing;
 else insert into tagbible_ach.group_awards values(g,badge,at_time,jsonb_build_object('historical',silent)) on conflict do nothing;end if;
 get diagnostics n=row_count;
 if n>0 then perform tagbible_ach.emit('badge:'||coalesce(u::text,g::text)||':'||badge,'badge',u,g,jsonb_build_object('achievementId',badge),silent);end if;
end$$;
create or replace function tagbible_ach.recompute_user(u uuid,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare s jsonb;def record;metric integer;qual boolean;d date;prev date;run integer:=0;restart boolean:=false;lev integer;n integer;award_time timestamptz;begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));s:=tagbible_ach.stats(u);
 for def in select id,definition b from tagbible_ach.config where definition->>'kind' in ('reading','special','member') loop
  metric:=0;qual:=false;
  if def.b->>'kind'='reading' then metric:=(s->>'total')::integer;
  elsif def.b->>'kind'='member' then select count(*) into metric from tagbible_ach.participation where user_id=u;
  elsif def.b->>'metric' in ('highlight','share','reply') then select count(*) into metric from tagbible_ach.activity where user_id=u and kind=def.b->>'metric';
  elsif def.b->>'metric'='month' then select count(*) into metric from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1) x where c=extract(day from m+interval '1 month -1 day');
  elsif def.b->>'metric'='steady' then metric:=tagbible_ach.steady_days(u,true);
  elsif def.b->>'metric'='restart' then
   prev:=null;run:=0;restart:=false;
   for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) order by day loop
    if prev is not null and d-prev>=8 then restart:=true;run:=1;elsif d=prev+1 then run:=run+1;else restart:=false;run:=1;end if;
    if restart and run>=3 then metric:=3;exit;end if;prev:=d;
   end loop;
  end if;
  if metric>=(def.b->>'threshold')::integer then
   award_time:=clock_timestamp();
   if def.b->>'kind'='member' then select achieved_at into award_time from tagbible_ach.participation where user_id=u order by achieved_at,week offset ((def.b->>'threshold')::integer-1) limit 1;end if;
   perform tagbible_ach.award(u,null,def.id,award_time,silent);
  end if;
 end loop;
 -- Historical longest runs seed all prior levels without replaying low-level popups.
 for lev in select (definition->>'level')::integer from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=case when silent then (s->>'longest')::integer else (s->>'streak')::integer end loop
  insert into tagbible_ach.halos values(u,lev,clock_timestamp()) on conflict do nothing;get diagnostics n=row_count;
  if n>0 then perform tagbible_ach.emit('halo:'||u||':'||lev,'halo',u,null,jsonb_build_object('level',lev,'days',(s->>'streak')::integer),silent);end if;
 end loop;
end$$;
create or replace function tagbible_ach.sync_personal(u uuid,records jsonb,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare x record;p jsonb;d date;g uuid;completed date[]:='{}';canceled date[]:='{}';begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));
 for x in select key,value from jsonb_each(records) loop
  begin p:=x.key::jsonb;exception when others then continue;end;
  if p->>0='checkins' and x.value='true'::jsonb then d:=tagbible_ach.reading_day(records,p->>1);
   if d is not null and d<=tagbible_ach.today() and (silent or d>=tagbible_ach.today()-2 or exists(select 1 from tagbible_ach.readings where user_id=u and day=d)) then completed:=array_append(completed,d);end if;
  elsif p->>0 in ('fullMarks','highlights') and x.value not in ('null'::jsonb,'false'::jsonb,'[]'::jsonb,'{}'::jsonb,'""'::jsonb) then
   d:=tagbible_ach.reading_day(records,p->>1);if d is not null and d<=tagbible_ach.today() then insert into tagbible_ach.activity values(u,'highlight',d,clock_timestamp()) on conflict do nothing;end if;
  end if;
 end loop;
 with changes as (update tagbible_ach.readings set personal=false where user_id=u and personal and not(day=any(completed)) returning day) select coalesce(array_agg(day),'{}') into canceled from changes;
 insert into tagbible_ach.readings(user_id,day,personal,historical) select distinct u,dd.day_value,true,silent from unnest(completed) as dd(day_value) on conflict(user_id,day) do update set personal=true;
 -- Freeze closed weekly results before a late personal cancellation changes active history.
 for g in select distinct group_id from tagbible_ach.contributions where user_id=u and active and day=any(canceled) order by group_id loop perform tagbible_ach.recompute_group(g);end loop;
 -- Personal cancellation also corrects retained contribution records, including past groups.
 update tagbible_ach.contributions c set active=false where c.user_id=u and c.active and c.day=any(canceled);
 update tagbible_ach.readings r set shared=exists(select 1 from tagbible_ach.contributions c where c.user_id=u and c.day=r.day and c.active) where r.user_id=u;
 perform tagbible_ach.recompute_user(u,silent);
end$$;
create or replace function tagbible_ach.recompute_group(g uuid,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare w date;start_week date;target_n integer;row_week tagbible_ach.weeks;done integer;at_time timestamptz;def record;total integer;wins integer;part record;begin
 -- Separate group namespace; all callers hold the actor lock before this lock.
 perform pg_advisory_xact_lock(hashtextextended('ach-group:'||g,0));
 select min(week) into start_week from tagbible_ach.targets where group_id=g;
 if start_week is not null then
  for w in select generate_series(start_week,tagbible_ach.week(tagbible_ach.today()),interval '7 days')::date loop
   select participants into target_n from tagbible_ach.targets where group_id=g and week<=w order by week desc limit 1;
   insert into tagbible_ach.weeks(group_id,week,target_participants,target) values(g,w,target_n,target_n*(select (definition->>'weeklyMultiplier')::integer from tagbible_ach.config where id='_rules')) on conflict do nothing;
   select * into row_week from tagbible_ach.weeks where group_id=g and week=w;
   if row_week.finalized_at is not null then continue;end if;
   select count(*) into done from tagbible_ach.contributions where group_id=g and active and day between w and w+6 and credited_at<((w+7)::timestamp at time zone 'Asia/Taipei');
   at_time:=case when done>=row_week.target then coalesce(row_week.achieved_at,clock_timestamp()) end;
   update tagbible_ach.weeks set completed=done,achieved_at=at_time,finalized_at=case when tagbible_ach.today()>=w+7 then ((w+7)::timestamp at time zone 'Asia/Taipei') end where group_id=g and week=w;
   if done>=row_week.target then perform tagbible_ach.emit('week:'||g||':'||w,'week',null,g,jsonb_build_object('week',w,'completed',done,'target',row_week.target),silent);end if;
   if tagbible_ach.today()>=w+7 and done>=row_week.target then
    insert into tagbible_ach.participation(user_id,week,group_id,qualifying,achieved_at) select user_id,w,g,count(*),((w+7)::timestamp at time zone 'Asia/Taipei') from tagbible_ach.contributions where group_id=g and active and day between w and w+6 and credited_at<((w+7)::timestamp at time zone 'Asia/Taipei') group by user_id on conflict(user_id,week) do nothing;
   end if;
  end loop;
 end if;
 select count(*) into total from tagbible_ach.contributions where group_id=g and active;
 select count(*) into wins from tagbible_ach.weeks where group_id=g and finalized_at is not null and achieved_at is not null;
 for def in select id,definition b from tagbible_ach.config where definition->>'kind' in ('group','groupWeekly') loop
  if (case when def.b->>'kind'='group' then total else wins end)>=(def.b->>'threshold')::integer then
   at_time:=clock_timestamp();if def.b->>'kind'='groupWeekly' then select finalized_at into at_time from tagbible_ach.weeks where group_id=g and finalized_at is not null and achieved_at is not null order by week offset ((def.b->>'threshold')::integer-1) limit 1;end if;
   perform tagbible_ach.award(null,g,def.id,at_time,silent);
  end if;
 end loop;
 -- Participant award calculation is performed by each recipient's refresh (avoids
 -- locking another user's state while a group transaction is in progress).
end$$;

create or replace function tagbible_ach.personal_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 if TG_OP='UPDATE' and NEW.payload=OLD.payload then return NEW;end if;
 perform tagbible_ach.sync_personal(NEW.user_id,NEW.payload->'records');return NEW;
end$$;
create or replace function tagbible_ach.completion_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$declare u uuid;g uuid;d date;begin
 if TG_OP='DELETE' then u:=OLD.user_id;g:=OLD.group_id;d:=OLD.date;else u:=NEW.user_id;g:=NEW.group_id;d:=NEW.date;end if;
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));
 -- Settle elapsed weeks before a late insert/delete can affect their snapshot.
 perform tagbible_ach.recompute_group(g);
 if TG_OP='INSERT' then
  -- Preserve the original write/offline outbox behavior. A newly received expired
  -- date is retained by the original app, but cannot mint new weekly credit.
  if d<tagbible_ach.today()-2 or d>tagbible_ach.today() then return NEW;end if;
  if not exists(select 1 from public.eyebible_members where user_id=u and group_id=g and not exists(select 1 from tagbible_ach.readings rr where rr.user_id=u and rr.day=d and (rr.personal or rr.shared) and (rr.first_at<public.eyebible_members.joined_at or rr.historical and d<(public.eyebible_members.joined_at at time zone 'Asia/Taipei')::date))) then return NEW;end if;
  insert into tagbible_ach.contributions(group_id,user_id,day) values(g,u,d) on conflict(group_id,user_id,day) do update set active=true,credited_at=case when tagbible_ach.contributions.active then tagbible_ach.contributions.credited_at else clock_timestamp() end;
  insert into tagbible_ach.readings(user_id,day,shared) values(u,d,true) on conflict(user_id,day) do update set shared=true;
 else
  update tagbible_ach.contributions set active=false where user_id=u and group_id=g and day=d;
  update tagbible_ach.readings set shared=false where user_id=u and day=d;
 end if;
 perform tagbible_ach.recompute_user(u);perform tagbible_ach.recompute_group(g);
 if TG_OP='DELETE' then return OLD;else return NEW;end if;
end$$;
create or replace function tagbible_ach.interaction_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$declare d date;k text;begin
 if NEW.author_id is null or NEW.deleted_at is not null or trim(NEW.text)='' then return NEW;end if;
 if TG_TABLE_NAME='eyebible_posts' then
  d:=tagbible_ach.date(NEW.reading->>'date');k:='share';if d is null then return NEW;end if;
 else
  if coalesce(to_jsonb(NEW)->>'parent_reply_id','')<>'' then
   if not exists(select 1 from public.eyebible_replies where id=(to_jsonb(NEW)->>'parent_reply_id')::uuid and author_id is distinct from NEW.author_id) then return NEW;end if;
  elsif not exists(select 1 from public.eyebible_posts where id=NEW.post_id and author_id is distinct from NEW.author_id) then return NEW;end if;
  d:=(NEW.created_at at time zone 'Asia/Taipei')::date;k:='reply';
 end if;
 perform pg_advisory_xact_lock(hashtextextended(NEW.author_id::text,0));
 insert into tagbible_ach.activity(user_id,kind,day) values(NEW.author_id,k,d) on conflict do nothing;
 perform tagbible_ach.recompute_user(NEW.author_id);return NEW;
end$$;

create or replace function public.achievement_action(p_action text default 'overview',p_data jsonb default '{}') returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();g uuid;target_user uuid;w date;n integer;s jsonb;awards jsonb;group_data jsonb;peers jsonb;notices jsonb;def record;rec record;claimed uuid[]:='{}';begin
 if actor is null then raise exception 'Authentication required' using errcode='42501';end if;
 if jsonb_typeof(p_data) is distinct from 'object' or octet_length(p_data::text)>16000 then raise exception 'Invalid achievement request' using errcode='22023';end if;
 if p_action<>'peer' then perform pg_advisory_xact_lock(hashtextextended(actor::text,0));end if;
 select group_id into g from public.eyebible_members where user_id=actor;
 if p_action='target' then
  if g is null or not exists(select 1 from public.eyebible_groups where id=g and owner_id=actor) then raise exception 'Leader required' using errcode='42501';end if;
  begin n:=(p_data->>'participants')::integer;exception when others then raise exception 'Invalid target' using errcode='22023';end;
  if n is null or n<1 or n>100000 then raise exception 'Invalid target' using errcode='22023';end if;
  perform pg_advisory_xact_lock(hashtextextended('ach-group:'||g,0));
  w:=tagbible_ach.week(tagbible_ach.today());
  if exists(select 1 from tagbible_ach.targets where group_id=g) then w:=w+7;end if;
  insert into tagbible_ach.targets values(g,w,n) on conflict(group_id,week) do update set participants=excluded.participants;
 elsif p_action in ('claim','release','ack','read') then
  if jsonb_typeof(p_data->'ids') is distinct from 'array' or jsonb_array_length(p_data->'ids')>100 then raise exception 'Invalid events' using errcode='22023';end if;
  for rec in select value #>> '{}' id from jsonb_array_elements(p_data->'ids') loop
   -- Event belongs to this recipient; current group membership is checked again.
   if p_action='claim' then
    update tagbible_ach.notifications x set popup_shown_at=clock_timestamp(),claim_token=p_data->>'claimId' from tagbible_ach.events e where x.event_id=rec.id::uuid and x.user_id=actor and x.event_id=e.id and (e.user_id=actor and e.group_id is null or e.group_id=g and (e.user_id is null or e.user_id=actor)) and (e.kind<>'week' or exists(select 1 from tagbible_ach.weeks z where z.group_id=e.group_id and z.week=tagbible_ach.date(e.data->>'week') and z.achieved_at is not null)) and x.popup_shown_at is null and x.popup_ack_at is null;
    if found then claimed:=array_append(claimed,rec.id::uuid);end if;
   elsif p_action='release' then update tagbible_ach.notifications set popup_shown_at=null,claim_token=null where event_id=rec.id::uuid and user_id=actor and claim_token=p_data->>'claimId' and popup_ack_at is null and read_at is null;
   elsif p_action='ack' then update tagbible_ach.notifications x set popup_ack_at=coalesce(x.popup_ack_at,clock_timestamp()) from tagbible_ach.events e where x.event_id=rec.id::uuid and x.user_id=actor and x.event_id=e.id and (e.user_id=actor and e.group_id is null or e.group_id=g and (e.user_id is null or e.user_id=actor)) and (e.kind<>'week' or exists(select 1 from tagbible_ach.weeks z where z.group_id=e.group_id and z.week=tagbible_ach.date(e.data->>'week') and z.achieved_at is not null));
   else update tagbible_ach.notifications x set read_at=coalesce(x.read_at,clock_timestamp()) from tagbible_ach.events e where x.event_id=rec.id::uuid and x.user_id=actor and x.event_id=e.id and (e.user_id=actor and e.group_id is null or e.group_id=g and (e.user_id is null or e.user_id=actor)) and (e.kind<>'week' or exists(select 1 from tagbible_ach.weeks z where z.group_id=e.group_id and z.week=tagbible_ach.date(e.data->>'week') and z.achieved_at is not null));end if;
  end loop;
  return jsonb_build_object('ok',true,'claimed',to_jsonb(claimed));
 elsif p_action='peer' then
  begin target_user:=(p_data->>'userId')::uuid;exception when others then raise exception 'Invalid member' using errcode='22023';end;
  if target_user is null or (target_user<>actor and (g is null or not exists(select 1 from public.eyebible_members where user_id=target_user and group_id=g))) then raise exception 'Active group membership required' using errcode='42501';end if;
  perform tagbible_ach.recompute_user(target_user);
  select coalesce(jsonb_agg(jsonb_build_object('id',a.achievement_id,'unlockedAt',a.unlocked_at,'historical',a.metadata->'historical') order by a.unlocked_at desc),'[]') into awards from tagbible_ach.personal_awards a join tagbible_ach.config c on c.id=a.achievement_id where a.user_id=target_user and (target_user=actor or (c.definition->>'public')::boolean);
  s:=jsonb_build_object('level',tagbible_ach.halo(target_user));
  return jsonb_build_object('userId',target_user,'halo',jsonb_build_object('level',s->'level'),'awards',awards);
 elsif p_action<>'overview' then raise exception 'Unknown action' using errcode='22023';end if;
 if g is not null then perform tagbible_ach.recompute_group(g);end if;
 perform tagbible_ach.recompute_user(actor);
 if g is not null then
  -- One batched public summary. Never return peers' calendars or private metrics.
  select coalesce(jsonb_agg(jsonb_build_object('userId',user_id,'level',tagbible_ach.halo(user_id))),'[]') into peers from public.eyebible_members where group_id=g;
  select jsonb_build_object('id',g,'targetParticipants',(select participants from tagbible_ach.targets where group_id=g and week<=tagbible_ach.week(tagbible_ach.today()) order by week desc limit 1),'nextTarget',(select participants from tagbible_ach.targets where group_id=g and week>tagbible_ach.week(tagbible_ach.today()) order by week limit 1),'total',(select count(*) from tagbible_ach.contributions where group_id=g and active),'successfulWeeks',(select count(*) from tagbible_ach.weeks where group_id=g and finalized_at is not null and achieved_at is not null),'weeks',coalesce((select jsonb_agg(to_jsonb(x)-'group_id' order by week desc) from (select * from tagbible_ach.weeks where group_id=g order by week desc limit 2)x),'[]'),'lastSuccess',(select max(week) from tagbible_ach.weeks where group_id=g and achieved_at is not null),'awards',coalesce((select jsonb_agg(jsonb_build_object('id',achievement_id,'unlockedAt',unlocked_at,'historical',metadata->'historical')) from tagbible_ach.group_awards where group_id=g),'[]'),'leader',exists(select 1 from public.eyebible_groups where id=g and owner_id=actor)) into group_data;
  perform tagbible_ach.emit('start:'||g||':'||tagbible_ach.week(tagbible_ach.today())||':'||actor,'start',actor,g,jsonb_build_object('week',tagbible_ach.week(tagbible_ach.today())),group_data->>'targetParticipants' is null);
 end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',achievement_id,'unlockedAt',unlocked_at,'historical',metadata->'historical') order by unlocked_at desc),'[]') into awards from tagbible_ach.personal_awards where user_id=actor;
 select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'kind',e.kind,'groupId',e.group_id,'data',e.data,'shown',x.popup_shown_at is not null,'ack',x.popup_ack_at is not null,'read',x.read_at is not null) order by e.created_at),'[]') into notices from tagbible_ach.notifications x join tagbible_ach.events e on e.id=x.event_id where x.user_id=actor and (e.user_id=actor and e.group_id is null or e.group_id=g and (e.user_id is null or e.user_id=actor)) and (e.kind<>'week' or exists(select 1 from tagbible_ach.weeks z where z.group_id=e.group_id and z.week=tagbible_ach.date(e.data->>'week') and z.achieved_at is not null)) and (x.read_at is null or x.popup_ack_at is null);
 return jsonb_build_object('version',1,'userId',actor,'stats',tagbible_ach.stats(actor),'awards',awards,'peers',coalesce(peers,'[]'),'group',group_data,'notifications',notices);
end$$;
revoke all on all functions in schema tagbible_ach from public,anon,authenticated,service_role;
revoke all on function public.achievement_action(text,jsonb) from public,anon;
grant execute on function public.achievement_action(text,jsonb) to authenticated;

-- Historical backfill: no weekly targets invented, no popup/notification flood.
-- On re-run only new users are scanned; unique constraints prevent re-awards.
do $$declare r record;x record;begin
 for r in select user_id,payload from public.personal_states where user_id not in(select user_id from tagbible_ach.migrations) loop
  perform tagbible_ach.sync_personal(r.user_id,r.payload->'records',true);insert into tagbible_ach.migrations(user_id) values(r.user_id) on conflict do nothing;
 end loop;
 insert into tagbible_ach.contributions(group_id,user_id,day,historical)
 select c.group_id,c.user_id,c.date,true from public.eyebible_completions c where c.date<=(now() at time zone 'Asia/Taipei')::date on conflict do nothing;
 insert into tagbible_ach.readings(user_id,day,shared,historical) select distinct user_id,day,true,true from tagbible_ach.contributions where active on conflict(user_id,day) do update set shared=true;
 insert into tagbible_ach.activity(user_id,kind,day,first_at) select author_id,'share',tagbible_ach.date(reading->>'date'),created_at from public.eyebible_posts where author_id is not null and deleted_at is null and trim(text)<>'' and tagbible_ach.date(reading->>'date') is not null on conflict do nothing;
 insert into tagbible_ach.activity(user_id,kind,day,first_at) select rr.author_id,'reply',(rr.created_at at time zone 'Asia/Taipei')::date,rr.created_at from public.eyebible_replies rr join public.eyebible_posts pp on pp.id=rr.post_id where rr.author_id is not null and rr.author_id is distinct from pp.author_id and rr.deleted_at is null and trim(rr.text)<>'' on conflict do nothing;
 for r in select distinct user_id from tagbible_ach.readings union select distinct user_id from tagbible_ach.activity loop perform tagbible_ach.recompute_user(r.user_id,true);end loop;
 for r in select id from public.eyebible_groups loop perform tagbible_ach.recompute_group(r.id,true);end loop;
end$$;
create or replace trigger achievement_personal_sync after insert or update on public.personal_states for each row execute function tagbible_ach.personal_changed();
create or replace trigger achievement_completion_sync after insert or delete on public.eyebible_completions for each row execute function tagbible_ach.completion_changed();
create or replace trigger achievement_post_sync after insert on public.eyebible_posts for each row execute function tagbible_ach.interaction_changed();
create or replace trigger achievement_reply_sync after insert on public.eyebible_replies for each row execute function tagbible_ach.interaction_changed();
commit;
notify pgrst,'reload schema';

-- Additive limited-time events. Requires the existing achievement installation.
begin;
create table if not exists tagbible_ach.limited_activities(activity_id text primary key,definition jsonb not null);
create table if not exists tagbible_ach.limited_checkins(user_id uuid references auth.users(id) on delete cascade,activity_id text references tagbible_ach.limited_activities(activity_id),scripture_date date,completed_at timestamptz not null,week_start date not null,close_at timestamptz not null,active boolean not null,primary key(user_id,activity_id,scripture_date));
create table if not exists tagbible_ach.limited_weeks(user_id uuid references auth.users(id) on delete cascade,activity_id text references tagbible_ach.limited_activities(activity_id),week_start date,completed integer not null default 0,finalized_at timestamptz,primary key(user_id,activity_id,week_start));
alter table tagbible_ach.limited_activities enable row level security;
alter table tagbible_ach.limited_checkins enable row level security;
alter table tagbible_ach.limited_weeks enable row level security;
revoke all on tagbible_ach.limited_activities,tagbible_ach.limited_checkins,tagbible_ach.limited_weeks from public,anon,authenticated,service_role;
insert into tagbible_ach.limited_activities values
('christmas_2026','{"activity_id":"christmas_2026","achievement_id":"christmas_2026_10_reads","activity_name":"聖誕同行 2026","type":"limited_time","description":"12/13–12/26 累積完成 10 次讀經，獲得聖誕限定勳章。","start_at":"2026-12-13T00:00:00+08:00","end_at":"2026-12-26T23:59:59+08:00","close_at":"2026-12-27T00:00:00+08:00","timezone":"Asia/Taipei","weekly_cutoff":[{"start_date":"2026-12-13","end_date":"2026-12-19","close_at":"2026-12-20T00:00:00+08:00"},{"start_date":"2026-12-20","end_date":"2026-12-26","close_at":"2026-12-27T00:00:00+08:00"}],"required_checkins":10,"theme_identifier":"christmas-2026","award_identifier":"christmas_2026_10_reads","status":"enabled"}'::jsonb)
on conflict(activity_id) do update set definition=excluded.definition;
insert into tagbible_ach.config values
('christmas_2026_10_reads','{"id":"christmas_2026_10_reads","name":"聖誕同行 2026","kind":"limited_time","activityId":"christmas_2026","threshold":10,"public":true,"iconSrc":"/assets/achievements/christmas-2026.png","condition":"12/13–12/26 累積完成 10 個不同經文日期的有效讀經打卡；每週六 23:59 截止，跨週補打卡不計入活動。","verse":"路加福音 2:10-11","message":"謝謝你在這個聖誕季，持續用神的話語與主同行。"}'::jsonb)
on conflict(id) do update set definition=excluded.definition;
-- Separate clock function permits exact boundary tests in an isolated transaction.
create or replace function tagbible_ach.limited_now() returns timestamptz language sql volatile as $$select clock_timestamp()$$;
create or replace function tagbible_ach.recompute_limited(u uuid,p_now timestamptz default null,p_award boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare a record;w jsonb;t timestamptz;done integer;total integer;start_day date;deadline timestamptz;frozen timestamptz;begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));t:=coalesce(p_now,tagbible_ach.limited_now());
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  if t<(a.d->>'start_at')::timestamptz then continue;end if;total:=0;
  for w in select value from jsonb_array_elements(a.d->'weekly_cutoff') loop
   start_day:=(w->>'start_date')::date;deadline:=(w->>'close_at')::timestamptz;
   if (t at time zone (a.d->>'timezone'))::date<start_day then continue;end if;
   insert into tagbible_ach.limited_weeks(user_id,activity_id,week_start) values(u,a.activity_id,start_day) on conflict do nothing;
   select finalized_at,completed into frozen,done from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id and week_start=start_day;
   if frozen is null then
    select count(*) into done from tagbible_ach.limited_checkins where user_id=u and activity_id=a.activity_id and week_start=start_day and active and completed_at<deadline;
    update tagbible_ach.limited_weeks set completed=done,finalized_at=case when t>=deadline then deadline end where user_id=u and activity_id=a.activity_id and week_start=start_day;
   end if;total:=total+done;
  end loop;
  if p_award and total>=(a.d->>'required_checkins')::integer then perform tagbible_ach.award(u,null,a.d->>'achievement_id',t,false);end if;
 end loop;
end$$;
create or replace function tagbible_ach.limited_reading_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$
declare a record;w jsonb;t timestamptz;local_day date;active_now boolean;active_before boolean;begin
 active_now:=NEW.personal or NEW.shared;active_before:=case when TG_OP='INSERT' then false else OLD.personal or OLD.shared end;
 if active_now=active_before then return NEW;end if;
 perform pg_advisory_xact_lock(hashtextextended(NEW.user_id::text,0));t:=tagbible_ach.limited_now();
 -- Seal expired weeks before cancellation/reactivation can touch history.
 perform tagbible_ach.recompute_limited(NEW.user_id,t);
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  if t<(a.d->>'start_at')::timestamptz or t>=(a.d->>'close_at')::timestamptz then continue;end if;
  local_day:=(t at time zone (a.d->>'timezone'))::date;
  for w in select value from jsonb_array_elements(a.d->'weekly_cutoff') loop
   if NEW.day<(w->>'start_date')::date or NEW.day>(w->>'end_date')::date or t>=(w->>'close_at')::timestamptz then continue;end if;
   if active_now then
    -- No trusted receipt before installation, no imported/offline historical assumptions.
    if NEW.historical or NEW.day>local_day or NEW.day<local_day-2 then continue;end if;
    insert into tagbible_ach.limited_checkins(user_id,activity_id,scripture_date,completed_at,week_start,close_at,active) values(NEW.user_id,a.activity_id,NEW.day,t,(w->>'start_date')::date,(w->>'close_at')::timestamptz,true) on conflict(user_id,activity_id,scripture_date) do update set completed_at=excluded.completed_at,active=true;
   else update tagbible_ach.limited_checkins set active=false where user_id=NEW.user_id and activity_id=a.activity_id and scripture_date=NEW.day;end if;
  end loop;
 end loop;
 perform tagbible_ach.recompute_limited(NEW.user_id,t);return NEW;
end$$;
create or replace trigger achievement_limited_reading after insert or update of personal,shared on tagbible_ach.readings for each row execute function tagbible_ach.limited_reading_changed();
-- Check the final transaction state: personal/shared updates may temporarily overlap.
create or replace function tagbible_ach.limited_award_committed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 perform tagbible_ach.recompute_limited(NEW.user_id,null,true);return NEW;
end$$;
do $$begin if not exists(select 1 from pg_trigger where tgrelid='tagbible_ach.limited_checkins'::regclass and tgname='achievement_limited_award') then execute 'create constraint trigger achievement_limited_award after insert or update on tagbible_ach.limited_checkins deferrable initially deferred for each row execute function tagbible_ach.limited_award_committed()';end if;end$$;
create or replace function tagbible_ach.limited_summary(u uuid) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare result jsonb:='[]';a record;t timestamptz:=tagbible_ach.limited_now();n integer;awarded timestamptz;phase text;begin
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  select coalesce(sum(completed),0) into n from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id;
  select unlocked_at into awarded from tagbible_ach.personal_awards where user_id=u and achievement_id=a.d->>'achievement_id';
  phase:=case when t<(a.d->>'start_at')::timestamptz then 'upcoming' when t>=(a.d->>'close_at')::timestamptz then 'ended' else 'active' end;
  result:=result||jsonb_build_array(jsonb_build_object('activityId',a.activity_id,'achievementId',a.d->>'achievement_id','status',phase,'progress',least(n,(a.d->>'required_checkins')::integer),'required',(a.d->>'required_checkins')::integer,'unlockedAt',awarded,'weeks',coalesce((select jsonb_agg(jsonb_build_object('week',week_start,'progress',completed,'finalizedAt',finalized_at) order by week_start) from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id),'[]')));
 end loop;return result;
end$$;
-- Preserve the installed RPC implementation; reuse its membership checks and claim/ack rules.
do $$begin
 if pg_get_functiondef('public.achievement_action(text,jsonb)'::regprocedure) not like '%tagbible_ach.base_achievement_action%' then
  execute replace(pg_get_functiondef('public.achievement_action(text,jsonb)'::regprocedure),'FUNCTION public.achievement_action(','FUNCTION tagbible_ach.base_achievement_action(');
 end if;
end$$;
create or replace function public.achievement_action(p_action text default 'overview',p_data jsonb default '{}') returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();result jsonb;target uuid;begin
 if actor is null then raise exception 'Authentication required' using errcode='42501';end if;
 if p_action='overview' then perform tagbible_ach.recompute_limited(actor);end if;
 result:=tagbible_ach.base_achievement_action(p_action,p_data);
 if p_action='overview' then return result||jsonb_build_object('serverNow',tagbible_ach.limited_now(),'activities',tagbible_ach.limited_summary(actor),'limitedVersion',1);
 elsif p_action='peer' then
  target:=(result->>'userId')::uuid;perform tagbible_ach.recompute_limited(target);
  return tagbible_ach.base_achievement_action(p_action,p_data);
 end if;return result;
end$$;
revoke all on function tagbible_ach.limited_now(),tagbible_ach.recompute_limited(uuid,timestamptz,boolean),tagbible_ach.limited_reading_changed(),tagbible_ach.limited_award_committed(),tagbible_ach.limited_summary(uuid),tagbible_ach.base_achievement_action(text,jsonb) from public,anon,authenticated,service_role;
revoke all on function public.achievement_action(text,jsonb) from public,anon;
grant execute on function public.achievement_action(text,jsonb) to authenticated;
commit;
notify pgrst,'reload schema';

-- TagBible: revise only 不住前行. Back up and recall its old awards once.
-- Run as the database owner in Supabase SQL Editor. No reading/checkin data is deleted.
begin;
do $$begin if not exists(select 1 from tagbible_ach.config where id='steady_21') then raise exception 'Install the achievement system before applying this rule update';end if;end$$;
create table if not exists tagbible_ach.rule_resets(user_id uuid references auth.users(id) on delete cascade,achievement_id text references tagbible_ach.config(id),rule_version text,reset_at timestamptz not null,reading_cutoff date,award jsonb not null,post_reset_days date[] not null default '{}',events jsonb not null default '[]',notifications jsonb not null default '[]',primary key(user_id,achievement_id,rule_version));
alter table tagbible_ach.rule_resets enable row level security;
revoke all on tagbible_ach.rule_resets from public,anon,authenticated,service_role;
create or replace function tagbible_ach.steady_days(u uuid,p_reaward boolean default false) returns integer language sql stable security definer set search_path=pg_catalog,public as $$
 with boundary as(select post_reset_days from tagbible_ach.rule_resets where user_id=u and achievement_id='steady_21' and rule_version='consecutive_45_v1'),
 ordered as(select day,day-(row_number() over(order by day))::integer segment from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today()),
 runs as(select count(*) n,bool_or(day=any(coalesce((select post_reset_days from boundary),'{}'::date[]))) changed from ordered group by segment)
 select coalesce(max(n),0)::integer from runs where not p_reaward or not exists(select 1 from boundary) or changed
$$;
create or replace function tagbible_ach.steady_activation() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 if (new.personal or new.shared) and new.day<=tagbible_ach.today() then
  if tg_op='INSERT' or not(old.personal or old.shared) then
   update tagbible_ach.rule_resets set post_reset_days=array_append(post_reset_days,new.day)
   where user_id=new.user_id and achievement_id='steady_21' and rule_version='consecutive_45_v1' and not(new.day=any(post_reset_days));
  end if;
 end if;return new;
end$$;
drop trigger if exists ach_steady_activation on tagbible_ach.readings;
create trigger ach_steady_activation after insert or update of personal,shared on tagbible_ach.readings for each row execute function tagbible_ach.steady_activation();
create or replace function tagbible_ach.stats(u uuid) returns jsonb language plpgsql stable security definer set search_path=pg_catalog,public as $$
declare total integer;last_day date;streak integer:=0;longest integer:=0;level integer:=0;d date;run integer:=0;previous date;restart_run boolean:=false;steady integer:=0;begin
 select count(*),max(day) into total,last_day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today();
 for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today() order by day loop if previous is not null and d-previous>=8 then restart_run:=true;elsif d is distinct from previous+1 then restart_run:=false;end if;run:=case when d=previous+1 then run+1 else 1 end;longest:=greatest(longest,run);previous:=d;if d>=tagbible_ach.today()-3 then streak:=greatest(streak,run);end if;end loop;
 steady:=longest;
 select coalesce(max((definition->>'level')::integer),0) into level from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=streak;
 return jsonb_build_object('total',total,'last',last_day,'streak',streak,'longest',longest,'level',level,'participation',(select count(*) from tagbible_ach.participation where user_id=u),'metrics',jsonb_build_object('steady',steady,'restart',case when restart_run and last_day>=tagbible_ach.today()-3 then least(run,3) else 0 end,'month',(select count(*) from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1)x where c=extract(day from m+interval '1 month -1 day')),'highlight',(select count(*) from tagbible_ach.activity where user_id=u and kind='highlight'),'share',(select count(*) from tagbible_ach.activity where user_id=u and kind='share'),'reply',(select count(*) from tagbible_ach.activity where user_id=u and kind='reply')));
end$$;
create or replace function tagbible_ach.recompute_user(u uuid,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare s jsonb;def record;metric integer;qual boolean;d date;prev date;run integer:=0;restart boolean:=false;lev integer;n integer;award_time timestamptz;begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));s:=tagbible_ach.stats(u);
 for def in select id,definition b from tagbible_ach.config where definition->>'kind' in ('reading','special','member') loop
  metric:=0;qual:=false;
  if def.b->>'kind'='reading' then metric:=(s->>'total')::integer;
  elsif def.b->>'kind'='member' then select count(*) into metric from tagbible_ach.participation where user_id=u;
  elsif def.b->>'metric' in ('highlight','share','reply') then select count(*) into metric from tagbible_ach.activity where user_id=u and kind=def.b->>'metric';
  elsif def.b->>'metric'='month' then select count(*) into metric from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1) x where c=extract(day from m+interval '1 month -1 day');
  elsif def.b->>'metric'='steady' then metric:=tagbible_ach.steady_days(u,true);
  elsif def.b->>'metric'='restart' then
   prev:=null;run:=0;restart:=false;
   for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) order by day loop
    if prev is not null and d-prev>=8 then restart:=true;run:=1;elsif d=prev+1 then run:=run+1;else restart:=false;run:=1;end if;
    if restart and run>=3 then metric:=3;exit;end if;prev:=d;
   end loop;
  end if;
  if metric>=(def.b->>'threshold')::integer then
   award_time:=clock_timestamp();
   if def.b->>'kind'='member' then select achieved_at into award_time from tagbible_ach.participation where user_id=u order by achieved_at,week offset ((def.b->>'threshold')::integer-1) limit 1;end if;
   perform tagbible_ach.award(u,null,def.id,award_time,silent);
  end if;
 end loop;
 -- Historical longest runs seed all prior levels without replaying low-level popups.
 for lev in select (definition->>'level')::integer from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=case when silent then (s->>'longest')::integer else (s->>'streak')::integer end loop
  insert into tagbible_ach.halos values(u,lev,clock_timestamp()) on conflict do nothing;get diagnostics n=row_count;
  if n>0 then perform tagbible_ach.emit('halo:'||u||':'||lev,'halo',u,null,jsonb_build_object('level',lev,'days',(s->>'streak')::integer),silent);end if;
 end loop;
end$$;
revoke all on function tagbible_ach.steady_activation() from public,anon,authenticated,service_role;
revoke all on function tagbible_ach.steady_days(uuid,boolean) from public,anon,authenticated,service_role;
update tagbible_ach.config set definition='{"id":"steady_21","name":"不住前行","threshold":45,"motif":"compass","condition":"完成連續45天每日讀經","metric":"steady","kind":"special","verse":"加拉太書 6:9","public":true}'::jsonb where id='steady_21';
-- Serialize with in-flight completion/award writes, then preserve complete original rows.
-- Re-running this migration never recalls awards legitimately earned under the new rule.
lock table tagbible_ach.readings,tagbible_ach.personal_awards,tagbible_ach.events,tagbible_ach.notifications in share row exclusive mode;
do $$begin
 if not exists(select 1 from tagbible_ach.config where id='_steady_45_reset_v1') then
  insert into tagbible_ach.rule_resets(user_id,achievement_id,rule_version,reset_at,reading_cutoff,award,events,notifications)
  select a.user_id,a.achievement_id,'consecutive_45_v1',clock_timestamp(),
   (select max(day) from tagbible_ach.readings where user_id=a.user_id and (personal or shared) and day<=tagbible_ach.today()),to_jsonb(a),
   coalesce((select jsonb_agg(to_jsonb(e)) from tagbible_ach.events e where e.user_id=a.user_id and e.kind='badge' and e.data->>'achievementId'='steady_21'),'[]'::jsonb),
   coalesce((select jsonb_agg(to_jsonb(n)) from tagbible_ach.notifications n join tagbible_ach.events e on e.id=n.event_id where e.user_id=a.user_id and e.kind='badge' and e.data->>'achievementId'='steady_21'),'[]'::jsonb)
  from tagbible_ach.personal_awards a where achievement_id='steady_21'
  on conflict do nothing;
  -- The event-key must also be cleared so the new qualifying award can notify once.
  delete from tagbible_ach.events where kind='badge' and data->>'achievementId'='steady_21';
  delete from tagbible_ach.personal_awards where achievement_id='steady_21';
  insert into tagbible_ach.config values('_steady_45_reset_v1',jsonb_build_object('ruleVersion','consecutive_45_v1','appliedAt',clock_timestamp()));
 end if;
end$$;

commit;
