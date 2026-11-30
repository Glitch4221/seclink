-- Run this once in Supabase SQL Editor to enable Seclink file sharing.
-- Private chat attachments (screenshots, documents, and other shared files).
-- Objects are stored under either:
--   dm/<sender-uuid>/<recipient-uuid>/<unique-filename>
--   group/<conversation-id>/<sender-uuid>/<unique-filename>
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('chat-files', 'chat-files', false, 20971520, null)
on conflict (id) do update
set public = false, file_size_limit = 20971520, allowed_mime_types = null;

drop policy if exists "Chat participants can upload attachments" on storage.objects;
create policy "Chat participants can upload attachments"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'chat-files'
  and (
    (
      (storage.foldername(name))[1] = 'dm'
      and (storage.foldername(name))[2] = auth.uid()::text
      and (storage.foldername(name))[3] <> auth.uid()::text
    )
    or
    (
      (storage.foldername(name))[1] = 'group'
      and (storage.foldername(name))[3] = auth.uid()::text
      and case
        when (storage.foldername(name))[2] ~ '^[0-9]+$'
        then public.is_seclink_group_member(((storage.foldername(name))[2])::bigint, auth.uid())
        else false
      end
    )
  )
);

drop policy if exists "Chat participants can read attachments" on storage.objects;
create policy "Chat participants can read attachments"
on storage.objects for select to authenticated
using (
  bucket_id = 'chat-files'
  and (
    (
      (storage.foldername(name))[1] = 'dm'
      and (
        (storage.foldername(name))[2] = auth.uid()::text
        or (storage.foldername(name))[3] = auth.uid()::text
      )
    )
    or
    (
      (storage.foldername(name))[1] = 'group'
      and case
        when (storage.foldername(name))[2] ~ '^[0-9]+$'
        then public.is_seclink_group_member(((storage.foldername(name))[2])::bigint, auth.uid())
        else false
      end
    )
  )
);

drop policy if exists "Users can delete their own chat attachments" on storage.objects;
create policy "Users can delete their own chat attachments"
on storage.objects for delete to authenticated
using (
  bucket_id = 'chat-files'
  and (
    ((storage.foldername(name))[1] = 'dm' and (storage.foldername(name))[2] = auth.uid()::text)
    or
    ((storage.foldername(name))[1] = 'group' and (storage.foldername(name))[3] = auth.uid()::text)
  )
);
