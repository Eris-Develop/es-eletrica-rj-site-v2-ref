-- Align the database with the current site and restrict admin operations.
create extension if not exists pgcrypto;

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  texto text not null,
  nota int default 5 check (nota between 1 and 5),
  foto_url text,
  publicado boolean default false,
  created_at timestamptz default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  titulo text not null,
  slug text unique not null,
  resumo text,
  conteudo text,
  imagem_url text,
  publicado boolean default false,
  created_at timestamptz default now()
);

create table if not exists public.site_config (
  id int primary key default 1 check (id = 1),
  nome_empresa text default 'ES Elétrica RJ',
  cnpj text default '47.002.069/0001-18',
  telefone text default '(21) 99841-5889',
  whatsapp text default '5521998415889',
  email text default 'eletroinformaticaltda@gmail.com',
  endereco text,
  logo_url text,
  updated_at timestamptz default now()
);

insert into public.site_config (id)
values (1)
on conflict (id) do nothing;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
drop policy if exists "Admin le proprio cadastro" on public.admin_users;
create policy "Admin le proprio cadastro"
on public.admin_users
for select
to authenticated
using (user_id = (select auth.uid()));

alter table public.leads add column if not exists interesse text;
alter table public.leads add column if not exists mensagem text;
alter table public.leads add column if not exists conta_luz numeric;
alter table public.leads add column if not exists consentimento_lgpd boolean default true;
alter table public.leads add column if not exists telhado text;
alter table public.leads add column if not exists concessionaria text;
alter table public.leads add column if not exists quando date;
alter table public.leads add column if not exists consumo_estimado numeric;
alter table public.leads add column if not exists sistema_kwp numeric;
alter table public.leads add column if not exists geracao_estimada numeric;
alter table public.leads add column if not exists investimento_estimado numeric;

create table if not exists public.site_settings (
  id integer primary key default 1 check (id = 1),
  logo_url text,
  home_banner_url text,
  home_banner_position text default 'center',
  hero_card_image_url text,
  background_home text default '#001f3f',
  background_stories text default '#ffffff',
  background_reviews text default '#ffffff'
);

alter table public.site_settings add column if not exists logo_url text;
alter table public.site_settings add column if not exists home_banner_url text;
alter table public.site_settings add column if not exists home_banner_position text default 'center';
alter table public.site_settings add column if not exists hero_card_image_url text;
alter table public.site_settings add column if not exists background_home text default '#001f3f';
alter table public.site_settings add column if not exists background_stories text default '#ffffff';
alter table public.site_settings add column if not exists background_reviews text default '#ffffff';

insert into public.site_settings (id)
values (1)
on conflict (id) do nothing;

alter table public.site_settings enable row level security;
drop policy if exists "Publico le configuracoes do site" on public.site_settings;
drop policy if exists "Admin gerencia configuracoes do site" on public.site_settings;
create policy "Publico le configuracoes do site"
on public.site_settings
for select
to anon, authenticated
using (true);
create policy "Admin gerencia configuracoes do site"
on public.site_settings
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.leads enable row level security;
drop policy if exists "visitante insere lead" on public.leads;
drop policy if exists "admin le leads" on public.leads;
drop policy if exists "Permitir insert publico em leads" on public.leads;
drop policy if exists "Permitir leitura de leads autenticado" on public.leads;
drop policy if exists "Permitir atualizar leads autenticado" on public.leads;
drop policy if exists "Visitante envia lead" on public.leads;
drop policy if exists "Admin gerencia leads" on public.leads;
create policy "Visitante envia lead"
on public.leads
for insert
to anon, authenticated
with check (status is null or status in ('novo', 'new'));
create policy "Admin gerencia leads"
on public.leads
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.avaliacoes enable row level security;
drop policy if exists "Cliente envia avaliacao publica" on public.avaliacoes;
drop policy if exists "Publico le apenas avaliacoes aprovadas" on public.avaliacoes;
drop policy if exists "Publico le avaliacoes aprovadas" on public.avaliacoes;
drop policy if exists "Admin gerencia avaliacoes" on public.avaliacoes;
create policy "Cliente envia avaliacao publica"
on public.avaliacoes
for insert
to anon, authenticated
with check (aprovado = false and status = 'pendente' and consentimento_lgpd = true);
create policy "Publico le avaliacoes aprovadas"
on public.avaliacoes
for select
to anon, authenticated
using (aprovado = true and status = 'aprovado');
create policy "Admin gerencia avaliacoes"
on public.avaliacoes
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.site_stories enable row level security;
drop policy if exists "Leitura publica stories" on public.site_stories;
drop policy if exists "Publico le stories publicados" on public.site_stories;
drop policy if exists "Admin gerencia stories" on public.site_stories;
create policy "Publico le stories publicados"
on public.site_stories
for select
to anon, authenticated
using (ativo = true and publicado = true);
create policy "Admin gerencia stories"
on public.site_stories
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.site_banners enable row level security;
drop policy if exists "Leitura publica banners" on public.site_banners;
drop policy if exists "Publico le banners publicados" on public.site_banners;
drop policy if exists "Admin gerencia banners" on public.site_banners;
create policy "Publico le banners publicados"
on public.site_banners
for select
to anon, authenticated
using (ativo = true and publicado = true);
create policy "Admin gerencia banners"
on public.site_banners
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.site_visits add column if not exists visitor_id text;
alter table public.site_visits add column if not exists path text;
alter table public.site_visits add column if not exists url text;
alter table public.site_visits add column if not exists referrer text;
alter table public.site_visits add column if not exists user_agent text;
alter table public.site_visits add column if not exists online_until timestamptz;
alter table public.site_visits enable row level security;
drop policy if exists "Visitante registra acesso" on public.site_visits;
drop policy if exists "Admin le acessos" on public.site_visits;
create policy "Visitante registra acesso"
on public.site_visits
for insert
to anon, authenticated
with check (true);
create policy "Admin le acessos"
on public.site_visits
for select
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.api_settings enable row level security;
drop policy if exists "Admin gerencia api settings" on public.api_settings;
create policy "Admin gerencia api settings"
on public.api_settings
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

do $$
begin
  if to_regclass('public.site_updates') is not null then
    execute 'alter table public.site_updates enable row level security';
    execute 'drop policy if exists "Leitura publica updates" on public.site_updates';
    execute 'drop policy if exists "Admin gerencia updates" on public.site_updates';
    execute 'create policy "Leitura publica updates" on public.site_updates for select to anon, authenticated using (ativo = true)';
    execute 'create policy "Admin gerencia updates" on public.site_updates for all to authenticated using (exists (select 1 from public.admin_users where user_id = (select auth.uid()))) with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())))';
  end if;

  if to_regclass('public.site_events') is not null then
    execute 'alter table public.site_events enable row level security';
    execute 'drop policy if exists "Admin le analytics" on public.site_events';
    execute 'create policy "Admin le analytics" on public.site_events for select to authenticated using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))';
  end if;

  if to_regclass('public.checkout_config') is not null then
    execute 'alter table public.checkout_config enable row level security';
    execute 'drop policy if exists "Leitura publica checkout ativo" on public.checkout_config';
    execute 'drop policy if exists "Admin gerencia checkout" on public.checkout_config';
    execute 'create policy "Leitura publica checkout ativo" on public.checkout_config for select to anon, authenticated using (ativo = true)';
    execute 'create policy "Admin gerencia checkout" on public.checkout_config for all to authenticated using (exists (select 1 from public.admin_users where user_id = (select auth.uid()))) with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())))';
  end if;
end
$$;

alter table public.reviews enable row level security;
drop policy if exists "publico le reviews publicados" on public.reviews;
drop policy if exists "admin gerencia reviews" on public.reviews;
drop policy if exists "Publico le reviews publicados" on public.reviews;
drop policy if exists "Admin gerencia reviews" on public.reviews;
create policy "Publico le reviews publicados"
on public.reviews
for select
to anon, authenticated
using (publicado = true);
create policy "Admin gerencia reviews"
on public.reviews
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.posts enable row level security;
drop policy if exists "publico le posts publicados" on public.posts;
drop policy if exists "admin gerencia posts" on public.posts;
drop policy if exists "Publico le posts publicados" on public.posts;
drop policy if exists "Admin gerencia posts" on public.posts;
create policy "Publico le posts publicados"
on public.posts
for select
to anon, authenticated
using (publicado = true);
create policy "Admin gerencia posts"
on public.posts
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

alter table public.site_config enable row level security;
drop policy if exists "publico le config" on public.site_config;
drop policy if exists "admin atualiza config" on public.site_config;
drop policy if exists "Publico le config" on public.site_config;
drop policy if exists "Admin gerencia config" on public.site_config;
create policy "Publico le config"
on public.site_config
for select
to anon, authenticated
using (true);
create policy "Admin gerencia config"
on public.site_config
for all
to authenticated
using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

drop policy if exists "Upload publico avaliacoes" on storage.objects;
drop policy if exists "Leitura publica avaliacoes storage" on storage.objects;
drop policy if exists "Admin gerencia arquivos avaliacoes" on storage.objects;
drop policy if exists "Visitante envia midia de avaliacao" on storage.objects;
drop policy if exists "Publico le midia de avaliacao" on storage.objects;
drop policy if exists "Admin gerencia midia de avaliacao" on storage.objects;
create policy "Visitante envia midia de avaliacao"
on storage.objects
for insert
to anon, authenticated
with check (bucket_id = 'avaliacoes');
create policy "Publico le midia de avaliacao"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'avaliacoes');
create policy "Admin gerencia midia de avaliacao"
on storage.objects
for all
to authenticated
using (bucket_id = 'avaliacoes' and exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (bucket_id = 'avaliacoes' and exists (select 1 from public.admin_users where user_id = (select auth.uid())));

drop policy if exists "Leitura publica site media" on storage.objects;
drop policy if exists "Admin upload site media" on storage.objects;
drop policy if exists "Admin gerencia site media" on storage.objects;
drop policy if exists "Publico le midia do site" on storage.objects;
drop policy if exists "Admin gerencia midia do site" on storage.objects;
create policy "Publico le midia do site"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'site-media');
create policy "Admin gerencia midia do site"
on storage.objects
for all
to authenticated
using (bucket_id = 'site-media' and exists (select 1 from public.admin_users where user_id = (select auth.uid())))
with check (bucket_id = 'site-media' and exists (select 1 from public.admin_users where user_id = (select auth.uid())));
