-- TagBible: eleven halo stages; gold begins at 33 consecutive days.
-- No checkin, medal, halo-unlock or notification rows are removed.
begin;
do $$begin if not exists(select 1 from tagbible_ach.config where id='halo_1') then raise exception 'Install achievements before upgrading halo levels';end if;end$$;
insert into tagbible_ach.config(id,definition)
select '_halos_before_11_v1',jsonb_build_object('savedAt',clock_timestamp(),'halos',(select jsonb_agg(to_jsonb(c) order by id) from tagbible_ach.config c where definition->>'kind'='halo'))
on conflict(id) do nothing;
alter table tagbible_ach.halos drop constraint if exists halos_level_check;
alter table tagbible_ach.halos add constraint halos_level_check check(level between 1 and 11);
insert into tagbible_ach.config(id,definition) values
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
('halo_11','{"level":11,"days":33,"color":"#c28a31","accent":"#fff5ce","family":"gold","weight":2,"glow":26,"rings":3,"stars":3,"id":"halo_11","kind":"halo"}'::jsonb)
on conflict(id) do update set definition=excluded.definition;
commit;
