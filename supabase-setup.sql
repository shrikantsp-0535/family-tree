-- वंशवृक्ष: database setup for Supabase.
-- 1) Replace PUT-YOUR-FAMILY-PASSWORD-HERE below with the password your family will use.
-- 2) Paste this whole file into Supabase > SQL Editor and press Run.
-- Anyone can READ the names. Adding, changing a photo and deleting need the family password.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.people (
  id uuid primary key default gen_random_uuid(),
  parent text not null check (char_length(parent) between 1 and 100),
  name text not null check (char_length(name) between 1 and 60),
  surname text not null default '' check (char_length(surname) <= 40),
  photo text check (photo is null or (photo like 'data:image/jpeg;base64,%' and char_length(photo) <= 90000)),
  has_photo boolean generated always as (photo is not null) stored,
  rev integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.people enable row level security;
drop policy if exists "everyone can read people" on public.people;
create policy "everyone can read people" on public.people for select to anon using (true);
grant select on public.people to anon;
revoke insert, update, delete on public.people from anon, authenticated;

create table if not exists public.base_photos (
  node_id text primary key check (char_length(node_id) between 1 and 100),
  photo text check (photo is null or (photo like 'data:image/jpeg;base64,%' and char_length(photo) <= 90000)),
  rev integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.base_photos enable row level security;
drop policy if exists "everyone can read base_photos" on public.base_photos;
create policy "everyone can read base_photos" on public.base_photos for select to anon using (true);
grant select on public.base_photos to anon;
revoke insert, update, delete on public.base_photos from anon, authenticated;

create table if not exists public.family_secret (pw_hash text not null);
alter table public.family_secret enable row level security;
revoke all on public.family_secret from anon, authenticated;
delete from public.family_secret;
insert into public.family_secret (pw_hash)
values (extensions.crypt('PUT-YOUR-FAMILY-PASSWORD-HERE', extensions.gen_salt('bf')));

create or replace function public.check_family_pw(p_pw text) returns boolean
language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from public.family_secret where pw_hash = crypt(coalesce(p_pw, ''), pw_hash));
$$;
revoke all on function public.check_family_pw(text) from public, anon, authenticated;

create or replace function public.add_person(p_pw text, p_parent text, p_name text, p_surname text, p_photo text)
returns uuid language plpgsql security definer set search_path = public, extensions as $$
declare new_id uuid;
begin
  if not public.check_family_pw(p_pw) then
    perform pg_sleep(1);
    raise exception 'wrong_password';
  end if;
  insert into public.people (parent, name, surname, photo)
  values (p_parent, btrim(p_name), btrim(coalesce(p_surname, '')), p_photo)
  returning id into new_id;
  return new_id;
end $$;

create or replace function public.set_photo(p_pw text, p_id uuid, p_photo text)
returns void language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.check_family_pw(p_pw) then
    perform pg_sleep(1);
    raise exception 'wrong_password';
  end if;
  update public.people set photo = p_photo, rev = rev + 1 where id = p_id;
end $$;

create or replace function public.set_base_photo(p_pw text, p_node_id text, p_photo text)
returns void language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.check_family_pw(p_pw) then
    perform pg_sleep(1);
    raise exception 'wrong_password';
  end if;
  insert into public.base_photos (node_id, photo, rev, updated_at)
  values (p_node_id, p_photo, 1, now())
  on conflict (node_id) do update
  set photo = excluded.photo, rev = public.base_photos.rev + 1, updated_at = now();
end $$;

create or replace function public.delete_person(p_pw text, p_id uuid)
returns void language plpgsql security definer set search_path = public, extensions as $$
begin
  if not public.check_family_pw(p_pw) then
    perform pg_sleep(1);
    raise exception 'wrong_password';
  end if;
  with recursive branch as (
    select id from public.people where id = p_id
    union all
    select c.id from public.people c join branch b on c.parent = b.id::text
  )
  delete from public.people where id in (select id from branch);
end $$;

revoke all on function public.add_person(text, text, text, text, text) from public;
revoke all on function public.set_photo(text, uuid, text) from public;
revoke all on function public.set_base_photo(text, text, text) from public;
revoke all on function public.delete_person(text, uuid) from public;
grant execute on function public.add_person(text, text, text, text, text) to anon;
grant execute on function public.set_photo(text, uuid, text) to anon;
grant execute on function public.set_base_photo(text, text, text) to anon;
grant execute on function public.delete_person(text, uuid) to anon;
