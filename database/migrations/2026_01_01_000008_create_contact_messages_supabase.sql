-- Supabase migration: contact_messages table for public contact-form submissions.
-- Run this in the Supabase SQL editor (or via `supabase db push`).
--
-- Security model:
--   * Anyone (anon role) can INSERT a new message.
--   * Only authenticated users can SELECT / read messages.
--   * Nobody (via the API) can UPDATE or DELETE — admin work happens
--     through the service_role key, which bypasses RLS.

-- 1. Table ---------------------------------------------------------------
create table if not exists public.contact_messages (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  email      text not null,
  phone      text,
  subject    text,
  message    text not null,
  created_at timestamptz not null default now(),
  constraint contact_messages_name_len    check (char_length(name)    between 1 and 120),
  constraint contact_messages_email_len   check (char_length(email)   between 3 and 160),
  constraint contact_messages_message_len check (char_length(message) between 1 and 5000)
);

create index if not exists contact_messages_created_at_idx
  on public.contact_messages (created_at desc);

-- 2. Row Level Security --------------------------------------------------
alter table public.contact_messages enable row level security;

-- Drop existing policies if re-running
drop policy if exists "Anyone can submit a contact message"       on public.contact_messages;
drop policy if exists "Authenticated users can read messages"     on public.contact_messages;

-- Public (anon + authenticated) can insert.
create policy "Anyone can submit a contact message"
  on public.contact_messages
  for insert
  to anon, authenticated
  with check (true);

-- Only signed-in users can read.
create policy "Authenticated users can read messages"
  on public.contact_messages
  for select
  to authenticated
  using (true);

-- No update / delete policies = blocked for anon + authenticated roles.
-- service_role (used server-side) bypasses RLS entirely.
