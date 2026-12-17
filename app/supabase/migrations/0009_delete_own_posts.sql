-- Let an author delete their own post at any status (including published), and let an admin delete any post.
-- Run once in the Supabase SQL editor after 0008.
create policy posts_delete_own_any on public.posts for delete to authenticated
  using (author_id = auth.uid() and public.can_write());
create policy posts_delete_admin on public.posts for delete to authenticated
  using (public.my_role() = 'admin');
