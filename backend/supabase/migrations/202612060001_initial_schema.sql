create extension if not exists pgcrypto;

create type public.app_role as enum ('user', 'support', 'admin');
create type public.account_state as enum ('active', 'suspended');
create type public.store_state as enum ('active', 'inactive');
create type public.subscription_state as enum ('active', 'cancelled', 'expired', 'past_due');
create type public.order_state as enum (
  'pending', 'confirmed', 'processing', 'shipped', 'delivered', 'undelivered', 'cancelled'
);
create type public.conversation_kind as enum ('supplier', 'support');
create type public.ai_generation_state as enum ('draft', 'script_ready', 'queued', 'processing', 'completed', 'failed');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  first_name text not null default '',
  last_name text not null default '',
  avatar_url text,
  role public.app_role not null default 'user',
  account_status public.account_state not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.subscription_plans (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+$'),
  name text not null,
  description text not null default '',
  price_xof bigint check (price_xof is null or price_xof >= 0),
  billing_period text,
  is_active boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.subscription_features (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.subscription_plans(id) on delete cascade,
  feature_key text not null check (feature_key ~ '^[a-z][a-z0-9_.-]*$'),
  enabled boolean not null default false,
  quota bigint check (quota is null or quota >= 0),
  configuration jsonb not null default '{}'::jsonb,
  unique (plan_id, feature_key)
);

create table public.user_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id uuid not null references public.subscription_plans(id),
  status public.subscription_state not null default 'active',
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  provider text,
  provider_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at is null or ends_at > starts_at)
);
create unique index user_subscriptions_one_current
  on public.user_subscriptions(user_id) where status = 'active';

insert into public.subscription_plans (slug, name, description, is_active, sort_order)
values ('free', 'Free', 'Accès de base à DropCENI.', true, 0)
on conflict (slug) do nothing;

insert into public.subscription_features (plan_id, feature_key, enabled)
select id, feature_key, enabled
from public.subscription_plans
cross join (values
  ('catalog_access', true),
  ('store_creation', true),
  ('supplier_messaging', true),
  ('winning_products', false),
  ('ai_video_generation', false)
) as defaults(feature_key, enabled)
where slug = 'free'
on conflict (plan_id, feature_key) do nothing;

create table public.user_onboarding (
  user_id uuid primary key references auth.users(id) on delete cascade,
  discovery_source text not null check (discovery_source in ('TikTok', 'Instagram', 'Facebook', 'YouTube', 'Snapchat', 'Un ami', 'Autre')),
  monthly_goal bigint not null check (monthly_goal in (100000, 300000, 1000000)),
  sales_channel text not null check (sales_channel in ('online_store', 'whatsapp_phone')),
  completed_at timestamptz not null default now()
);

create table public.product_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  description text not null default '',
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  name text not null,
  slug text not null unique,
  description text not null default '',
  logo_url text,
  contact_email text,
  contact_phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  supplier_id uuid references public.suppliers(id) on delete set null,
  category_id uuid references public.product_categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  description text not null default '',
  features jsonb not null default '[]'::jsonb,
  images text[] not null default '{}',
  price bigint not null check (price >= 0),
  recommended_price bigint check (recommended_price is null or recommended_price >= price),
  stock_quantity integer check (stock_quantity is null or stock_quantity >= 0),
  winning_product boolean not null default false,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.supplier_products (
  supplier_id uuid not null references public.suppliers(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  supplier_sku text,
  supplier_cost bigint check (supplier_cost is null or supplier_cost >= 0),
  created_at timestamptz not null default now(),
  primary key (supplier_id, product_id)
);

create table public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (length(name) between 2 and 80),
  slug text not null unique check (
    slug ~ '^[a-z0-9]([a-z0-9-]*[a-z0-9])?$'
    and length(slug) between 3 and 48
    and slug not in ('www', 'admin', 'api', 'mail', 'dropceni')
  ),
  logo_url text,
  banner_url text,
  primary_color text not null default '#0755F5' check (primary_color ~ '^#[0-9A-Fa-f]{6}$'),
  status public.store_state not null default 'inactive',
  contact_email text,
  contact_phone text,
  seo_title text,
  seo_description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id)
);

create table public.user_products (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  store_id uuid not null references public.stores(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete restrict,
  selling_price bigint check (selling_price is null or selling_price >= 0),
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (store_id, product_id)
);

create table public.store_pages (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  title text not null,
  slug text not null,
  content jsonb not null default '{}'::jsonb,
  is_published boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id, slug)
);

create table public.store_settings (
  store_id uuid primary key references public.stores(id) on delete cascade,
  theme jsonb not null default '{}'::jsonb,
  categories jsonb not null default '[]'::jsonb,
  domain_settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  full_name text not null,
  phone text not null,
  email text,
  address text not null,
  city text not null,
  region text,
  delivery_notes text,
  created_at timestamptz not null default now()
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  store_id uuid not null references public.stores(id) on delete restrict,
  customer_id uuid not null references public.customers(id) on delete restrict,
  status public.order_state not null default 'pending',
  total_amount bigint not null check (total_amount >= 0),
  currency text not null default 'XOF' check (currency = 'XOF'),
  estimated_delivery_at timestamptz,
  tracking_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price bigint not null check (unit_price >= 0),
  created_at timestamptz not null default now()
);

create table public.order_status_history (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  changed_by uuid references auth.users(id) on delete set null,
  status public.order_state not null,
  note text not null default '',
  estimated_delivery_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  kind public.conversation_kind not null,
  owner_id uuid not null references auth.users(id) on delete cascade,
  supplier_id uuid references public.suppliers(id) on delete set null,
  subject text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((kind = 'supplier' and supplier_id is not null) or (kind = 'support' and supplier_id is null))
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (length(body) between 1 and 10000),
  shared_product_id uuid references public.products(id) on delete set null,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null default '',
  kind text not null default 'general',
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  order_id uuid references public.orders(id) on delete set null,
  subscription_id uuid references public.user_subscriptions(id) on delete set null,
  provider text not null check (provider in ('wave', 'orange_money', 'manual')),
  provider_reference text,
  amount bigint not null check (amount >= 0),
  currency text not null default 'XOF' check (currency = 'XOF'),
  status text not null default 'pending' check (status in ('pending', 'succeeded', 'failed', 'refunded')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.payment_settings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  provider text not null check (provider in ('wave', 'orange_money')),
  enabled boolean not null default false,
  public_configuration jsonb not null default '{}'::jsonb,
  secret_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, provider)
);

create table public.ai_ad_generations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  provider text not null default 'unconfigured',
  state public.ai_generation_state not null default 'draft',
  input jsonb not null default '{}'::jsonb,
  script text,
  video_storage_path text,
  provider_reference text,
  error_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.ai_generation_usage (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  generation_id uuid references public.ai_ad_generations(id) on delete set null,
  feature_key text not null default 'ai_video_generation',
  units bigint not null default 1 check (units > 0),
  created_at timestamptz not null default now()
);

create table public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  status text not null default 'open' check (status in ('open', 'in_progress', 'resolved', 'closed')),
  conversation_id uuid references public.conversations(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.admin_activity_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.store_visits (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  path text not null default '/',
  visited_at timestamptz not null default now()
);

create index products_category_active_idx on public.products(category_id, created_at desc) where is_active;
create index products_supplier_idx on public.products(supplier_id);
create index user_products_owner_idx on public.user_products(user_id, created_at desc);
create index orders_owner_idx on public.orders(user_id, created_at desc);
create index orders_store_idx on public.orders(store_id, created_at desc);
create index orders_status_idx on public.orders(status, created_at desc);
create index messages_conversation_idx on public.messages(conversation_id, created_at);
create index notifications_user_idx on public.notifications(user_id, created_at desc);
create index conversations_owner_idx on public.conversations(owner_id, updated_at desc);
create index ai_generations_owner_idx on public.ai_ad_generations(user_id, created_at desc);
create index store_visits_store_idx on public.store_visits(store_id, visited_at desc);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin' and p.account_status = 'active'
  );
$$;

create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.account_status = 'active'
  );
$$;

create or replace function public.has_feature(feature text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_subscriptions us
    join public.subscription_plans sp on sp.id = us.plan_id and sp.is_active
    join public.subscription_features sf on sf.plan_id = sp.id
    where us.user_id = (select auth.uid())
      and us.status = 'active'
      and (us.ends_at is null or us.ends_at > now())
      and sf.feature_key = feature
      and sf.enabled
  );
$$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  free_plan_id uuid;
begin
  insert into public.profiles (id, first_name, last_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'first_name', ''),
    coalesce(new.raw_user_meta_data ->> 'last_name', '')
  );
  select id into free_plan_id from public.subscription_plans where slug = 'free' and is_active limit 1;
  if free_plan_id is not null then
    insert into public.user_subscriptions (user_id, plan_id, status)
    values (new.id, free_plan_id, 'active');
  end if;
  return new;
end;
$$;

create or replace function public.admin_update_order_status(
  target_order_id uuid,
  next_status public.order_state,
  admin_note text default '',
  estimated_arrival timestamptz default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  order_owner uuid;
begin
  if not public.is_admin() then
    raise exception 'admin permission required' using errcode = '42501';
  end if;

  update public.orders
  set status = next_status,
      estimated_delivery_at = estimated_arrival,
      updated_at = now()
  where id = target_order_id
  returning user_id into order_owner;

  if order_owner is null then
    raise exception 'order not found' using errcode = 'P0002';
  end if;

  insert into public.order_status_history (order_id, changed_by, status, note, estimated_delivery_at)
  values (target_order_id, auth.uid(), next_status, coalesce(admin_note, ''), estimated_arrival);

  insert into public.notifications (user_id, title, body, kind, payload)
  values (
    order_owner,
    'Mise à jour de votre commande',
    'Le statut de votre commande a été mis à jour.',
    'order_status',
    jsonb_build_object('order_id', target_order_id, 'status', next_status)
  );

  insert into public.admin_activity_logs (actor_id, action, entity_type, entity_id, details)
  values (
    auth.uid(),
    'order.status.updated',
    'order',
    target_order_id,
    jsonb_build_object('status', next_status, 'estimated_arrival', estimated_arrival)
  );
end;
$$;

create or replace function public.admin_set_account_status(
  target_user_id uuid,
  next_status public.account_state,
  admin_note text default ''
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'admin permission required' using errcode = '42501';
  end if;

  update public.profiles
  set account_status = next_status,
      updated_at = now()
  where id = target_user_id;

  if not found then
    raise exception 'user not found' using errcode = 'P0002';
  end if;

  insert into public.admin_activity_logs (actor_id, action, entity_type, entity_id, details)
  values (
    auth.uid(),
    'user.account_status.updated',
    'profile',
    target_user_id,
    jsonb_build_object('status', next_status, 'note', coalesce(admin_note, ''))
  );
end;
$$;

create or replace function public.storefront_products(store_slug text)
returns table (
  store_id uuid,
  store_name text,
  store_slug text,
  primary_color text,
  product_id uuid,
  product_name text,
  product_description text,
  product_price bigint,
  product_images text[]
)
language sql
stable
security definer
set search_path = ''
as $$
  select s.id, s.name, s.slug, s.primary_color, p.id, p.name, p.description,
         coalesce(up.selling_price, p.recommended_price, p.price), p.images
  from public.stores s
  join public.user_products up on up.store_id = s.id and up.is_published
  join public.products p on p.id = up.product_id and p.is_active
  where s.slug = store_slug and s.status = 'active'
    and up.user_id = s.owner_id
    and (not p.winning_product or exists (
      select 1 from public.user_subscriptions us
      join public.subscription_features sf on sf.plan_id = us.plan_id
      where us.user_id = s.owner_id and us.status = 'active'
        and (us.ends_at is null or us.ends_at > now())
        and sf.feature_key = 'winning_products' and sf.enabled
    ))
  order by up.created_at desc;
$$;

create or replace function public.user_dashboard_metrics()
returns table (order_count bigint, delivered_value_xof numeric, product_count bigint)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not public.is_active_user() then
    raise exception 'active authenticated user required' using errcode = '42501';
  end if;
  return query
    select
      (select count(*) from public.orders o where o.user_id = auth.uid()),
      (select coalesce(sum(o.total_amount), 0)::numeric from public.orders o where o.user_id = auth.uid() and o.status = 'delivered'),
      (select count(*) from public.user_products up where up.user_id = auth.uid());
end;
$$;

create or replace function public.begin_ai_ad_generation(
  target_product_id uuid,
  generation_input jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_user_id uuid := auth.uid();
  feature_enabled boolean;
  feature_quota bigint;
  quota_period text;
  subscription_start timestamptz;
  period_start timestamptz;
  used_units bigint;
  generation_id uuid;
begin
  if current_user_id is null or not public.is_active_user() then
    raise exception 'active authenticated user required' using errcode = '42501';
  end if;
  if generation_input is null or jsonb_typeof(generation_input) <> 'object'
    or octet_length(generation_input::text) > 32768 then
    raise exception 'invalid generation input' using errcode = '22023';
  end if;

  select sf.enabled, sf.quota, sf.configuration ->> 'quota_period', us.starts_at
  into feature_enabled, feature_quota, quota_period, subscription_start
  from public.user_subscriptions us
  join public.subscription_plans sp on sp.id = us.plan_id and sp.is_active
  join public.subscription_features sf on sf.plan_id = sp.id and sf.feature_key = 'ai_video_generation'
  where us.user_id = current_user_id and us.status = 'active'
    and us.starts_at <= now() and (us.ends_at is null or us.ends_at > now())
  order by us.starts_at desc
  limit 1;

  if not found or not feature_enabled then
    raise exception 'AI video feature is not included in this subscription' using errcode = '42501';
  end if;
  if feature_quota is null or quota_period is null or quota_period not in ('month', 'subscription') then
    raise exception 'AI quota is not configured for this plan' using errcode = '55000';
  end if;
  if target_product_id is not null and not exists (
    select 1 from public.products p
    where p.id = target_product_id and p.is_active
      and (not p.winning_product or public.has_feature('winning_products'))
  ) then
    raise exception 'product is unavailable to this user' using errcode = '42501';
  end if;

  period_start := case
    when quota_period = 'month' then date_trunc('month', now())
    else subscription_start
  end;
  select coalesce(sum(u.units), 0) into used_units
  from public.ai_generation_usage u
  where u.user_id = current_user_id
    and u.feature_key = 'ai_video_generation'
    and u.created_at >= period_start;

  if used_units >= feature_quota then
    raise exception 'AI generation quota exhausted' using errcode = '54000';
  end if;

  insert into public.ai_ad_generations (user_id, product_id, input, state)
  values (current_user_id, target_product_id, generation_input, 'draft')
  returning id into generation_id;

  insert into public.ai_generation_usage (user_id, generation_id, feature_key, units)
  values (current_user_id, generation_id, 'ai_video_generation', 1);

  return generation_id;
end;
$$;

create trigger auth_user_profile_created
  after insert on auth.users
  for each row execute function public.create_profile_for_new_user();

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'profiles', 'subscription_plans', 'user_subscriptions', 'suppliers', 'products',
    'stores', 'store_pages', 'store_settings', 'orders', 'transactions',
    'payment_settings', 'ai_ad_generations', 'support_tickets', 'conversations'
  ] loop
    execute format('create trigger %I_updated_at before update on public.%I for each row execute function public.set_updated_at()', table_name, table_name);
  end loop;
end $$;

alter table public.profiles enable row level security;
alter table public.user_onboarding enable row level security;
alter table public.subscription_plans enable row level security;
alter table public.subscription_features enable row level security;
alter table public.user_subscriptions enable row level security;
alter table public.product_categories enable row level security;
alter table public.suppliers enable row level security;
alter table public.products enable row level security;
alter table public.supplier_products enable row level security;
alter table public.user_products enable row level security;
alter table public.stores enable row level security;
alter table public.store_pages enable row level security;
alter table public.store_settings enable row level security;
alter table public.customers enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.order_status_history enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;
alter table public.transactions enable row level security;
alter table public.payment_settings enable row level security;
alter table public.ai_ad_generations enable row level security;
alter table public.ai_generation_usage enable row level security;
alter table public.support_tickets enable row level security;
alter table public.admin_activity_logs enable row level security;
alter table public.store_visits enable row level security;

create policy "profiles_read_own_or_admin" on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));
revoke update on public.profiles from authenticated;
grant update (first_name, last_name, avatar_url) on public.profiles to authenticated;
create policy "profiles_update_own" on public.profiles for update to authenticated
  using (id = (select auth.uid()) and (select public.is_active_user()))
  with check (id = (select auth.uid()) and (select public.is_active_user()));

create policy "onboarding_manage_own" on public.user_onboarding for all to authenticated
  using (user_id = (select auth.uid()) and (select public.is_active_user()))
  with check (user_id = (select auth.uid()) and (select public.is_active_user()));

create policy "plans_read_active" on public.subscription_plans for select to anon, authenticated
  using (is_active);
create policy "plans_admin_all" on public.subscription_plans for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "features_read_active" on public.subscription_features for select to anon, authenticated
  using (exists (select 1 from public.subscription_plans p where p.id = plan_id and p.is_active));
create policy "features_admin_all" on public.subscription_features for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "subscriptions_read_own" on public.user_subscriptions for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "subscriptions_admin_manage" on public.user_subscriptions for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "categories_read_active" on public.product_categories for select to anon, authenticated
  using (is_active or (select public.is_admin()));
create policy "categories_admin_manage" on public.product_categories for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "suppliers_read_active" on public.suppliers for select to anon, authenticated
  using (is_active or user_id = (select auth.uid()) or (select public.is_admin()));
create policy "suppliers_admin_manage" on public.suppliers for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "products_read_published_with_entitlement" on public.products for select to anon, authenticated
  using (
    (is_active and not winning_product)
    or (is_active and winning_product and (select public.has_feature('winning_products')))
    or (select public.is_admin())
  );
create policy "products_admin_manage" on public.products for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "supplier_products_read_catalog" on public.supplier_products for select to anon, authenticated
  using (exists (select 1 from public.products p where p.id = product_id and p.is_active));
create policy "supplier_products_admin_manage" on public.supplier_products for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "stores_read_public_or_owner" on public.stores for select to anon, authenticated
  using ((status = 'active') or (owner_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "stores_owner_insert" on public.stores for insert to authenticated
  with check (owner_id = (select auth.uid()) and (select public.is_active_user()) and (select public.has_feature('store_creation')));
create policy "stores_owner_update" on public.stores for update to authenticated
  using (owner_id = (select auth.uid()) and (select public.is_active_user()))
  with check (owner_id = (select auth.uid()) and (select public.is_active_user()));
create policy "stores_admin_manage" on public.stores for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "user_products_owner_select" on public.user_products for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "user_products_owner_insert" on public.user_products for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and (select public.is_active_user())
    and exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()))
    and exists (select 1 from public.products p where p.id = product_id and p.is_active
      and (not p.winning_product or (select public.has_feature('winning_products'))))
  );
create policy "user_products_owner_update" on public.user_products for update to authenticated
  using (user_id = (select auth.uid()) and (select public.is_active_user()))
  with check (user_id = (select auth.uid()) and (select public.is_active_user()));
create policy "user_products_owner_delete" on public.user_products for delete to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));

create policy "store_pages_public_or_owner" on public.store_pages for select to anon, authenticated
  using (
    is_published and exists (select 1 from public.stores s where s.id = store_id and s.status = 'active')
    or exists (select 1 from public.stores s where s.id = store_id and ((s.owner_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin())))
  );
create policy "store_pages_owner_manage" on public.store_pages for all to authenticated
  using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()))
  with check (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));
create policy "store_settings_public_or_owner" on public.store_settings for select to anon, authenticated
  using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));
create policy "store_settings_owner_manage" on public.store_settings for all to authenticated
  using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()))
  with check (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));

create policy "customers_store_owner_read" on public.customers for select to authenticated
  using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));
create policy "customers_admin_manage" on public.customers for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "orders_owner_read" on public.orders for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "orders_admin_manage" on public.orders for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "order_items_owner_read" on public.order_items for select to authenticated
  using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));
create policy "order_items_admin_manage" on public.order_items for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "order_history_owner_read" on public.order_status_history for select to authenticated
  using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));
create policy "order_history_admin_manage" on public.order_status_history for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
revoke insert, update, delete on public.orders, public.order_items, public.order_status_history from anon, authenticated;

create policy "conversations_participant_read" on public.conversations for select to authenticated
  using (owner_id = (select auth.uid())
    and (select public.is_active_user())
    or (select public.is_admin())
    or (exists (select 1 from public.suppliers s where s.id = supplier_id and s.user_id = (select auth.uid()))
      and (select public.is_active_user())));
create policy "conversations_owner_create" on public.conversations for insert to authenticated
  with check (
    owner_id = (select auth.uid())
    and (select public.is_active_user())
    and (kind = 'support' or (
      kind = 'supplier'
      and (select public.has_feature('supplier_messaging'))
      and exists (select 1 from public.suppliers s where s.id = supplier_id and s.is_active)
    ))
  );
create policy "conversations_admin_manage" on public.conversations for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "messages_participant_read" on public.messages for select to authenticated
  using (exists (select 1 from public.conversations c where c.id = conversation_id
    and ((c.owner_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin())
      or (exists (select 1 from public.suppliers s where s.id = c.supplier_id and s.user_id = (select auth.uid()))
        and (select public.is_active_user())))));
create policy "messages_participant_send" on public.messages for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and exists (select 1 from public.conversations c where c.id = conversation_id
      and ((c.owner_id = (select auth.uid()) and (select public.is_active_user()))
        or (select public.is_admin())
        or (exists (select 1 from public.suppliers s where s.id = c.supplier_id and s.user_id = (select auth.uid()))
          and (select public.is_active_user()))))
  );
create policy "messages_admin_manage" on public.messages for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
revoke update, delete on public.messages from anon, authenticated;

create policy "notifications_read_own" on public.notifications for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "notifications_mark_own" on public.notifications for update to authenticated
  using (user_id = (select auth.uid()) and (select public.is_active_user()))
  with check (user_id = (select auth.uid()) and (select public.is_active_user()));
create policy "notifications_admin_manage" on public.notifications for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "transactions_read_own" on public.transactions for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "transactions_admin_manage" on public.transactions for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "payment_settings_owner_read" on public.payment_settings for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));
create policy "payment_settings_owner_manage" on public.payment_settings for all to authenticated
  using (user_id = (select auth.uid()) and (select public.is_active_user()))
  with check (user_id = (select auth.uid()) and (select public.is_active_user()));
revoke insert, update, delete on public.transactions from anon, authenticated;
revoke insert, update, delete on public.payment_settings from anon, authenticated;

create policy "ai_generations_read_own" on public.ai_ad_generations for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "ai_generations_create_with_entitlement" on public.ai_ad_generations for insert to authenticated
  with check (user_id = (select auth.uid()) and (select public.has_feature('ai_video_generation')));
create policy "ai_generations_admin_manage" on public.ai_ad_generations for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "ai_usage_read_own" on public.ai_generation_usage for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "ai_usage_admin_manage" on public.ai_generation_usage for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
revoke insert, update, delete on public.ai_ad_generations, public.ai_generation_usage from anon, authenticated;

create policy "support_tickets_read_own" on public.support_tickets for select to authenticated
  using ((user_id = (select auth.uid()) and (select public.is_active_user())) or (select public.is_admin()));
create policy "support_tickets_create_own" on public.support_tickets for insert to authenticated
  with check (user_id = (select auth.uid()) and (select public.is_active_user()));
create policy "support_tickets_admin_manage" on public.support_tickets for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "admin_logs_admin_read" on public.admin_activity_logs for select to authenticated
  using ((select public.is_admin()));
create policy "store_visits_owner_read" on public.store_visits for select to authenticated
  using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = (select auth.uid()) and (select public.is_active_user()))
    or (select public.is_admin()));

grant execute on function public.is_admin() to authenticated;
grant execute on function public.is_active_user() to authenticated;
grant execute on function public.has_feature(text) to authenticated;
grant execute on function public.admin_update_order_status(uuid, public.order_state, text, timestamptz) to authenticated;
grant execute on function public.admin_set_account_status(uuid, public.account_state, text) to authenticated;
grant execute on function public.storefront_products(text) to anon, authenticated;
revoke all on function public.admin_update_order_status(uuid, public.order_state, text, timestamptz) from public, anon;
grant execute on function public.admin_update_order_status(uuid, public.order_state, text, timestamptz) to authenticated;
revoke all on function public.admin_set_account_status(uuid, public.account_state, text) from public, anon;
grant execute on function public.admin_set_account_status(uuid, public.account_state, text) to authenticated;
revoke all on function public.user_dashboard_metrics() from public, anon;
grant execute on function public.user_dashboard_metrics() to authenticated;
revoke all on function public.begin_ai_ad_generation(uuid, jsonb) from public, anon;
grant execute on function public.begin_ai_ad_generation(uuid, jsonb) to authenticated;
grant select on public.subscription_plans, public.subscription_features,
  public.product_categories, public.store_pages to anon, authenticated;
grant select on public.suppliers, public.products, public.supplier_products,
  public.stores, public.store_settings to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
revoke insert, update, delete on public.orders, public.order_items, public.order_status_history,
  public.transactions, public.payment_settings, public.ai_ad_generations,
  public.ai_generation_usage from anon, authenticated;
revoke update on public.profiles from authenticated;
grant update (first_name, last_name, avatar_url) on public.profiles to authenticated;
revoke update, delete on public.messages from authenticated;
revoke insert, update, delete on public.admin_activity_logs from authenticated;
revoke insert on public.store_visits from anon, authenticated;
revoke update on public.notifications from authenticated;
grant update (read_at) on public.notifications to authenticated;
revoke update on public.user_products from authenticated;
grant update (selling_price, is_published) on public.user_products to authenticated;
grant update, delete on public.messages to authenticated;
grant select on public.user_subscriptions, public.customers, public.orders,
  public.order_items, public.order_status_history, public.transactions,
  public.payment_settings, public.ai_ad_generations, public.ai_generation_usage,
  public.admin_activity_logs, public.store_visits to authenticated;
grant execute on function public.is_admin() to anon;
grant execute on function public.is_active_user() to anon;
grant execute on function public.has_feature(text) to anon;

insert into storage.buckets (id, name, public)
values
  ('product-images', 'product-images', true),
  ('ai-uploads', 'ai-uploads', false),
  ('ai-videos', 'ai-videos', false)
on conflict (id) do nothing;

create policy "product_images_public_read" on storage.objects for select to anon, authenticated
  using (bucket_id = 'product-images');
create policy "product_images_admin_write" on storage.objects for insert to authenticated
  with check (bucket_id = 'product-images' and (select public.is_admin()));
create policy "ai_uploads_owner_all" on storage.objects for all to authenticated
  using (bucket_id = 'ai-uploads' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'ai-uploads' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "ai_videos_owner_read" on storage.objects for select to authenticated
  using (bucket_id = 'ai-videos' and (storage.foldername(name))[1] = (select auth.uid())::text);

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages'
    ) then
      alter publication supabase_realtime add table public.messages;
    end if;
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'
    ) then
      alter publication supabase_realtime add table public.notifications;
    end if;
  end if;
end $$;
