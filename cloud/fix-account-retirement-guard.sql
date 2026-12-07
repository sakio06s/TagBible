-- Repairs normal saves, group membership and checkins. Does not delete data.
begin;
create or replace function tagbible_account_private.guard_retired() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();role_name text:=coalesce(nullif(current_setting('request.jwt.claim.role',true),''),nullif(current_setting('request.jwt.claims',true),'')::jsonb->>'role');
begin
 if role_name is distinct from 'service_role' and actor is not null then
  perform pg_advisory_xact_lock(hashtextextended(actor::text,0));
  if exists(select 1 from tagbible_account_private.retired where user_id=actor) then raise exception 'Account retired' using errcode='42501';end if;
  -- Resolve owner_id only for group rows; SQL AND does not guard record fields.
  if TG_TABLE_NAME='eyebible_groups' and TG_OP<>'DELETE' then
   if exists(select 1 from tagbible_account_private.retired where user_id=NEW.owner_id) then raise exception 'Owner retired' using errcode='42501';end if;
  end if;
 end if;
 if TG_OP='DELETE' then return OLD;else return NEW;end if;
end$$;
revoke all on function tagbible_account_private.guard_retired() from public,anon,authenticated,service_role;
commit;
notify pgrst,'reload schema';
