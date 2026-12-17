-- Per-post byline (the name a post is published under) and display dates. Run once in the Supabase SQL editor after 0009.
-- A post is never published under the account's username automatically: byline is its own field.
alter table public.posts
  add column if not exists byline text check (byline is null or char_length(byline) <= 80),
  add column if not exists display_published_at timestamptz,
  add column if not exists display_edited_at timestamptz;

-- Drafts are saved with the normal insert / update.
grant insert (byline, display_published_at, display_edited_at) on public.posts to authenticated;
grant update (byline, display_published_at, display_edited_at) on public.posts to authenticated;

-- A live post is changed through this function. Trusted authors and admins may change their own live post's byline and dates
-- at once; anyone else must go through review, so the function refuses.
create or replace function public.set_post_display(p_post uuid, p_byline text, p_published timestamptz, p_edited timestamptz)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
declare me public.app_role := public.my_role();
begin
  if auth.uid() is null or me is null or me = 'pending' then perform public._forbidden(); end if;
  if not exists (select 1 from public.posts where id = p_post and (author_id = auth.uid() or me = 'admin')) then perform public._forbidden(); end if;
  if me not in ('trusted_author', 'admin') and exists (select 1 from public.posts where id = p_post and status = 'published') then
    raise exception 'forbidden: only trusted authors can change a live post''s name or dates' using errcode = '42501';
  end if;
  update public.posts set byline = nullif(btrim(p_byline), ''), display_published_at = p_published, display_edited_at = p_edited where id = p_post;
end $$;
revoke execute on function public.set_post_display(uuid, text, timestamptz, timestamptz) from anon, public;
grant execute on function public.set_post_display(uuid, text, timestamptz, timestamptz) to authenticated;
