-- Emergency pause only. Preserves original records AND all achievements.
-- Re-apply upgrade-achievements.sql to re-enable after a code fix.
begin;
drop trigger if exists achievement_personal_sync on public.personal_states;
drop trigger if exists achievement_completion_sync on public.eyebible_completions;
drop trigger if exists achievement_post_sync on public.eyebible_posts;
drop trigger if exists achievement_reply_sync on public.eyebible_replies;
revoke execute on function public.achievement_action(text,jsonb) from authenticated;
commit;
notify pgrst,'reload schema';
