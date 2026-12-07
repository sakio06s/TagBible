begin;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000007','Sharing','00000000-0000-0000-0000-000000000001');
insert into public.eyebible_members(user_id,group_id,name) values('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000007','A'),('00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000007','B');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
set local request.jwt.claim.role='authenticated';
insert into public.eyebible_posts(id,group_id,author_id,author,text) values('20000000-0000-0000-0000-000000000007','10000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000001','{}','自己的分享');
insert into public.eyebible_replies(id,post_id,author_id,author,text) values(gen_random_uuid(),'20000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000001','{}','回自己');
do $$begin if exists(select 1 from tagbible_ach.activity where kind='reply') then raise exception 'self reply counted';end if;end$$;
alter table public.eyebible_replies add column if not exists parent_reply_id uuid;
insert into public.eyebible_replies(id,post_id,author_id,author,text) values('30000000-0000-0000-0000-000000000007','20000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000002','{}','別人的回應');
insert into public.eyebible_replies(id,post_id,parent_reply_id,author_id,author,text) values(gen_random_uuid(),'20000000-0000-0000-0000-000000000007','30000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000001','{}','回應別人的回覆');
insert into public.eyebible_replies(id,post_id,parent_reply_id,author_id,author,text,created_at)
select gen_random_uuid(),'20000000-0000-0000-0000-000000000007','30000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000001','{}','不同天回覆',now()-i*interval '1 day' from generate_series(0,6)i;
insert into public.eyebible_posts(id,group_id,author_id,author,text,reading)
select gen_random_uuid(),'10000000-0000-0000-0000-000000000007','00000000-0000-0000-0000-000000000001','{}','經文領受',jsonb_build_object('date',tagbible_ach.today()-i) from generate_series(0,6)i;
do $$begin
 if (select count(*) from tagbible_ach.activity where user_id=auth.uid() and kind='reply')<>7 then raise exception 'operation-day reply dedup wrong';end if;
 if (select count(*) from tagbible_ach.activity where user_id=auth.uid() and kind='share')<>7 then raise exception 'reading-day share dedup wrong';end if;
 if (select count(*) from tagbible_ach.personal_awards where user_id=auth.uid() and achievement_id in ('share_first','share_7','reply_7'))<>3 then raise exception 'interaction milestones missing';end if;
end$$;
rollback;
