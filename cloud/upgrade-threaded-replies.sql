-- Additive, re-runnable thread upgrade. Existing replies remain root replies.
begin;
alter table public.eyebible_replies add column if not exists parent_reply_id uuid;
create unique index if not exists eyebible_reply_parent_identity on public.eyebible_replies(id,post_id);
do $$begin
 if not exists(select 1 from pg_constraint where conrelid='public.eyebible_replies'::regclass and conname='eyebible_reply_same_post_parent') then
  alter table public.eyebible_replies add constraint eyebible_reply_same_post_parent foreign key(parent_reply_id,post_id) references public.eyebible_replies(id,post_id);
 end if;
 if not exists(select 1 from pg_constraint where conrelid='public.eyebible_replies'::regclass and conname='eyebible_reply_not_self') then
  alter table public.eyebible_replies add constraint eyebible_reply_not_self check(parent_reply_id is null or parent_reply_id<>id);
 end if;
end$$;
create or replace function public.eyebible_immutable_reply_parent()
returns trigger language plpgsql set search_path=pg_catalog,public as $$begin
 if NEW.parent_reply_id is distinct from OLD.parent_reply_id or NEW.post_id is distinct from OLD.post_id then raise exception 'Reply parent is immutable' using errcode='23514';end if;return NEW;
end$$;
revoke all on function public.eyebible_immutable_reply_parent() from public,anon,authenticated;
create or replace trigger eyebible_reply_parent_immutable before update of parent_reply_id,post_id on public.eyebible_replies for each row execute function public.eyebible_immutable_reply_parent();
create or replace function public.group_reply(p_data jsonb)
returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();g public.eyebible_groups;m public.eyebible_members;p public.eyebible_posts;parent public.eyebible_replies;existing public.eyebible_replies;rid uuid;pid uuid;target uuid;body text;
begin
 if actor is null then raise exception 'Authentication required' using errcode='42501';end if;
 if jsonb_typeof(p_data) is distinct from 'object' or octet_length(p_data::text)>30000 or jsonb_typeof(p_data->'text') is distinct from 'string' then raise exception 'Invalid reply' using errcode='22023';end if;
 rid:=(p_data->>'id')::uuid;pid:=(p_data->>'post_id')::uuid;target:=(p_data->>'parent_reply_id')::uuid;body:=trim(p_data->>'text');
 if rid is null or pid is null or target is null or target=rid or length(body) not between 1 and 2000 then raise exception 'Invalid parent or text' using errcode='22023';end if;
 perform pg_advisory_xact_lock(hashtextextended(actor::text,0));
 select * into m from public.eyebible_members where user_id=actor;
 if not found or m.group_id is distinct from (p_data->>'group_id')::uuid then raise exception 'Membership required' using errcode='42501';end if;
 select * into g from public.eyebible_groups where id=m.group_id for update;
 if not exists(select 1 from public.eyebible_members where user_id=actor and group_id=g.id) then raise exception 'Membership required' using errcode='42501';end if;
 select * into p from public.eyebible_posts where id=pid and group_id=g.id and deleted_at is null;
 if not found then raise exception 'Post unavailable' using errcode='42501';end if;
 select * into existing from public.eyebible_replies where id=rid;
 if found then
  if existing.author_id is distinct from actor or existing.post_id<>pid or existing.parent_reply_id is distinct from target then raise exception 'Reply ID belongs to another context' using errcode='42501';end if;
  return jsonb_build_object('ok',true,'duplicate',true);
 end if;
 select * into parent from public.eyebible_replies where id=target and post_id=pid and deleted_at is null;
 if not found then raise exception 'Reply target unavailable' using errcode='42501';end if;
 insert into public.eyebible_replies(id,post_id,author_id,author,text,parent_reply_id) values(rid,pid,actor,jsonb_build_object('name',m.name,'avatar',m.avatar,'image',''),body,target);
 return jsonb_build_object('ok',true);
end$$;
create or replace function public.eyebible_post_payload(p_id uuid,p_group uuid,p_actor uuid)
returns jsonb language sql stable set search_path=pg_catalog,public as $$
 select jsonb_build_object('threadVersion',1,'id',pp.id,'authorId',pp.author_id,'name',coalesce(mm.name,pp.author->>'name','已離開的成員'),'avatar',coalesce(mm.avatar,pp.author->>'avatar','🌿'),'image','','text',pp.text,'reference',pp.reference,'quote',pp.quote,'reading',pp.reading,'verse',pp.verse,'createdAt',pp.created_at,'date',(pp.created_at at time zone 'Asia/Taipei')::date,'lastActivity',greatest(pp.last_reply_at,pp.created_at),'hasReplies',pp.last_reply_at is not null,
 'likes',(select count(*) from public.eyebible_reactions where post_id=pp.id),'liked',exists(select 1 from public.eyebible_reactions where post_id=pp.id and user_id=p_actor),
 'replyCount',(select count(*) from public.eyebible_replies where post_id=pp.id and deleted_at is null),
 'replies',coalesce((select jsonb_agg(to_jsonb(r) order by r."createdAt",r.id) from (
  select rr.id,rr.parent_reply_id as "parentReplyId",case when rr.parent_reply_id is null or pr.deleted_at is not null then '' else coalesce(pm.name,pr.author->>'name','組員') end as "replyToName",(rr.parent_reply_id is not null and pr.deleted_at is not null) as "parentDeleted",rr.author_id as "authorId",coalesce(rm.name,rr.author->>'name') as name,coalesce(rm.avatar,rr.author->>'avatar') as avatar,''::text as image,rr.text,rr.created_at as "createdAt",(select count(*) from public.eyebible_reply_reactions where reply_id=rr.id) as likes,exists(select 1 from public.eyebible_reply_reactions where reply_id=rr.id and user_id=p_actor) as liked
  from public.eyebible_replies rr left join public.eyebible_members rm on rm.user_id=rr.author_id and rm.group_id=p_group left join public.eyebible_replies pr on pr.id=rr.parent_reply_id left join public.eyebible_members pm on pm.user_id=pr.author_id and pm.group_id=p_group where rr.post_id=pp.id and rr.deleted_at is null order by rr.created_at,rr.id limit 100
 )r),'[]'::jsonb),
 'unseen',coalesce((select jsonb_agg(activity) from (
  select 'post:'||pp.id::text as activity where not exists(select 1 from public.eyebible_seen where group_id=p_group and user_id=p_actor and activity='post:'||pp.id::text)
  union all select 'reply:'||rr.id::text from (select id from public.eyebible_replies where post_id=pp.id and deleted_at is null order by created_at,id limit 100)rr where not exists(select 1 from public.eyebible_seen where group_id=p_group and user_id=p_actor and activity='reply:'||rr.id::text)
 )s),'[]'::jsonb))
 from public.eyebible_posts pp left join public.eyebible_members mm on mm.user_id=pp.author_id and mm.group_id=p_group where pp.id=p_id and pp.group_id=p_group and pp.deleted_at is null;
$$;
revoke all on function public.eyebible_post_payload(uuid,uuid,uuid) from public,anon,authenticated;

create or replace function public.group_reply_page(p_post_id uuid,p_before timestamptz default null,p_before_id uuid default null)
returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();gid uuid;rows jsonb;extra boolean;
begin
 if actor is null then raise exception 'Authentication required' using errcode='42501';end if;
 select group_id into gid from public.eyebible_members where user_id=actor;
 if not found or not exists(select 1 from public.eyebible_posts where id=p_post_id and group_id=gid and deleted_at is null) then raise exception 'Post unavailable' using errcode='42501';end if;
 select coalesce(jsonb_agg(to_jsonb(q) order by q."createdAt",q.id),'[]'::jsonb) into rows from (
  select rr.id,rr.parent_reply_id as "parentReplyId",case when rr.parent_reply_id is null or pr.deleted_at is not null then '' else coalesce(pm.name,pr.author->>'name','組員') end as "replyToName",(rr.parent_reply_id is not null and pr.deleted_at is not null) as "parentDeleted", rr.author_id as "authorId",coalesce(rm.name,rr.author->>'name','組員') as name,coalesce(rm.avatar,rr.author->>'avatar','🌿') as avatar,''::text as image,rr.text,rr.created_at as "createdAt",(select count(*) from public.eyebible_reply_reactions where reply_id=rr.id) as likes,exists(select 1 from public.eyebible_reply_reactions where reply_id=rr.id and user_id=actor) as liked,not exists(select 1 from public.eyebible_seen where group_id=gid and user_id=actor and activity='reply:'||rr.id::text) as unseen
  from public.eyebible_replies rr left join public.eyebible_members rm on rm.user_id=rr.author_id and rm.group_id=gid left join public.eyebible_replies pr on pr.id=rr.parent_reply_id left join public.eyebible_members pm on pm.user_id=pr.author_id and pm.group_id=gid
  where rr.post_id=p_post_id and rr.deleted_at is null and (p_before is null or (rr.created_at,rr.id)>(p_before,coalesce(p_before_id,'00000000-0000-0000-0000-000000000000'::uuid))) order by rr.created_at,rr.id limit 101
 )q;
 extra:=jsonb_array_length(rows)>100;if extra then rows:=rows-100;end if;
 return jsonb_build_object('group_id',gid,'replies',rows,'more',extra);
end$$;
revoke all on function public.eyebible_post_payload(uuid,uuid,uuid) from public,anon,authenticated;
revoke all on function public.group_reply(jsonb),public.group_reply_page(uuid,timestamptz,uuid) from public,anon;
grant execute on function public.group_reply(jsonb),public.group_reply_page(uuid,timestamptz,uuid) to authenticated;
commit;
notify pgrst,'reload schema';
