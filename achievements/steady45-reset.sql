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
