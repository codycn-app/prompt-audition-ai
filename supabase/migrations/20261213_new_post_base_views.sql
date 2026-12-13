-- ============================================================================
-- Migration: Base Views (+500..1500 random) for new posts + 8 newest posts
-- Run once in Supabase Dashboard > SQL Editor (no $$ / no begin-commit)
-- ============================================================================

-- 1. Boost the 8 newest posts that haven't received base views yet (< 500)
update public.images
set views = coalesce(views, 0) + (500 + floor(random() * 1001)::int)
where id in (
  select id
  from public.images
  order by created_at desc, id desc
  limit 8
)
and coalesce(views, 0) < 500;

-- 2. Trigger: every future new post automatically starts with random 500..1500 base views
create or replace function public.set_initial_base_views()
returns trigger
language plpgsql
security definer
set search_path = public
as '
begin
  if new.views is null or new.views < 500 then
    new.views := coalesce(new.views, 0) + (500 + floor(random() * 1001)::int);
  end if;
  return new;
end;
';

drop trigger if exists trg_images_initial_base_views on public.images;
create trigger trg_images_initial_base_views
before insert on public.images
for each row
execute function public.set_initial_base_views();
