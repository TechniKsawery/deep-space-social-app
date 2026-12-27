-- Schemat bazy dla Deep Space. Uruchom w Supabase: SQL Editor -> New query.
-- Nadaje się do pustego projektu; istniejące tabele zostawia bez zmian.

create table if not exists public.posts (
  id           uuid primary key default gen_random_uuid(),
  title        text not null check (length(title) between 1 and 200),
  subtitle     text not null default '',
  icon_code    integer not null,
  font_family  text not null default 'MaterialIcons',
  color_value  bigint not null,
  author_id    uuid not null references auth.users (id) on delete cascade,
  author_email text not null,
  image_url    text,
  created_at   timestamptz not null default now()
);

create table if not exists public.likes (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts (id) on delete cascade,
  user_id    uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (post_id, user_id)
);

create index if not exists posts_created_at_idx on public.posts (created_at desc);

-- Zalogowani widzą wszystko, ale zmieniają tylko to, co należy do nich.
alter table public.posts enable row level security;
alter table public.likes enable row level security;

create policy "posty: odczyt" on public.posts
  for select to authenticated using (true);
create policy "posty: dodawanie własnych" on public.posts
  for insert to authenticated
  with check (author_id = (select auth.uid()) and author_email = (select auth.jwt() ->> 'email'));
create policy "posty: usuwanie własnych" on public.posts
  for delete to authenticated using (author_id = (select auth.uid()));

create policy "polubienia: odczyt" on public.likes
  for select to authenticated using (true);
create policy "polubienia: dodawanie własnych" on public.likes
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "polubienia: usuwanie własnych" on public.likes
  for delete to authenticated using (user_id = (select auth.uid()));

-- Lista postów i liczniki polubień odświeżają się na żywo.
alter publication supabase_realtime add table public.posts, public.likes;

-- Zdjęcia do postów i awatary: publiczny odczyt, do 5 MB.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('posts', 'posts', true, 5242880, array['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
on conflict (id) do nothing;

create policy "zdjęcia: wysyłanie" on storage.objects
  for insert to authenticated with check (bucket_id = 'posts');
create policy "zdjęcia: odczyt własnych" on storage.objects
  for select to authenticated using (bucket_id = 'posts' and owner_id = (select auth.uid())::text);
create policy "zdjęcia: usuwanie własnych" on storage.objects
  for delete to authenticated using (bucket_id = 'posts' and owner_id = (select auth.uid())::text);
