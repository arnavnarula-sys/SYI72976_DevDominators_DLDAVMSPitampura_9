-- Core schema for Artisan Heritage platform (Bolt/Postgres compatible)

-- 1. Core reference tables

create table if not exists artisans (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  full_name text not null,
  short_name text,
  bio text,
  craft_primary_id uuid,
  location_city text,
  location_region text,
  location_country text,
  latitude double precision,
  longitude double precision,
  rating numeric(2,1),
  profile_image_url text,
  contact_email text,
  contact_phone text,
  website_url text,
  instagram_url text,
  facebook_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists crafts (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  category text,
  region_origin text,
  summary text,
  techniques text,
  history text,
  materials text,
  hero_image_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Many-to-many between artisans and crafts
create table if not exists artisan_crafts (
  artisan_id uuid references artisans(id) on delete cascade,
  craft_id uuid references crafts(id) on delete cascade,
  primary key (artisan_id, craft_id)
);

-- 2. Media (stored in Bolt Storage, referenced by URL / path)

create table if not exists artisan_media (
  id uuid primary key default gen_random_uuid(),
  artisan_id uuid not null references artisans(id) on delete cascade,
  craft_id uuid references crafts(id) on delete set null,
  media_type text not null check (media_type in ('image','video')),
  storage_path text not null, -- path/key in Bolt storage bucket
  title text,
  description text,
  sort_order int default 0,
  is_featured boolean default false,
  created_at timestamptz default now()
);

-- 3. AR Heritage Walks

create table if not exists heritage_walks (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  summary text,
  city text,
  region text,
  country text,
  total_distance_km numeric(5,2),
  estimated_duration_min int,
  hero_image_url text,
  is_published boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists ar_stops (
  id uuid primary key default gen_random_uuid(),
  walk_id uuid not null references heritage_walks(id) on delete cascade,
  artisan_id uuid references artisans(id) on delete set null,
  craft_id uuid references crafts(id) on delete set null,
  slug text,
  title text not null,
  description text,
  latitude double precision not null,
  longitude double precision not null,
  altitude_m double precision,
  trigger_radius_m int default 25,
  heading_deg numeric(5,2), -- for compass alignment
  overlay_media_url text, -- image/video overlay
  overlay_type text check (overlay_type in ('image','video','text','mixed')),
  stop_order int not null,
  support_option_id uuid,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 4. Support options (visit / buy / donate)

create table if not exists support_options (
  id uuid primary key default gen_random_uuid(),
  artisan_id uuid references artisans(id) on delete cascade,
  label text not null, -- e.g. Visit studio, Buy products, Donate
  type text not null check (type in ('visit','buy','donate','other')),
  description text,
  url text, -- external shop, donation page, maps link, etc.
  location_address text,
  is_primary boolean default false,
  created_at timestamptz default now()
);

alter table artisans
  add constraint artisans_craft_primary_fk
  foreign key (craft_primary_id) references crafts(id) on delete set null;

alter table ar_stops
  add constraint ar_stops_support_fk
  foreign key (support_option_id) references support_options(id) on delete set null;

-- 5. Simple analytics for walks and artisan interactions

create table if not exists walk_interactions (
  id bigserial primary key,
  walk_id uuid references heritage_walks(id) on delete cascade,
  ar_stop_id uuid references ar_stops(id) on delete cascade,
  artisan_id uuid references artisans(id) on delete set null,
  event_type text not null check (event_type in ('start_walk','end_walk','view_stop','support_click')),
  user_agent text,
  created_at timestamptz default now()
);

create table if not exists artisan_interactions (
  id bigserial primary key,
  artisan_id uuid references artisans(id) on delete cascade,
  event_type text not null check (event_type in ('profile_view','support_click','booking_request')),
  referrer text,
  created_at timestamptz default now()
);

-- 6. Basic admin/auth tables (Bolt usually provides auth.users; this is for roles)

create table if not exists admin_profiles (
  id uuid primary key, -- matches auth.users.id in Bolt
  email text unique not null,
  role text not null default 'admin', -- future-proof roles
  created_at timestamptz default now()
);

-- 7. Row Level Security (public read, admin write)

-- Enable RLS on all main content tables
alter table artisans enable row level security;
alter table crafts enable row level security;
alter table artisan_crafts enable row level security;
alter table artisan_media enable row level security;
alter table heritage_walks enable row level security;
alter table ar_stops enable row level security;
alter table support_options enable row level security;
alter table walk_interactions enable row level security;
alter table artisan_interactions enable row level security;

-- Helper: function to check if current user is admin
create or replace function is_admin()
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from admin_profiles ap
    where ap.id = auth.uid()
      and ap.role = 'admin'
  );
$$;

-- PUBLIC READ policies

create policy "Public read artisans"
  on artisans
  for select
  using (true);

create policy "Public read crafts"
  on crafts
  for select
  using (true);

create policy "Public read artisan_media"
  on artisan_media
  for select
  using (true);

create policy "Public read artisan_crafts"
  on artisan_crafts
  for select
  using (true);

create policy "Public read heritage_walks"
  on heritage_walks
  for select
  using (is_published = true or is_admin());

create policy "Public read ar_stops"
  on ar_stops
  for select
  using (true);

create policy "Public read support_options"
  on support_options
  for select
  using (true);

create policy "Public insert analytics"
  on walk_interactions
  for insert
  with check (true);

create policy "Public insert artisan analytics"
  on artisan_interactions
  for insert
  with check (true);

-- ADMIN WRITE policies (insert/update/delete)

create policy "Admin write artisans"
  on artisans
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write crafts"
  on crafts
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write artisan_media"
  on artisan_media
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write artisan_crafts"
  on artisan_crafts
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write heritage_walks"
  on heritage_walks
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write ar_stops"
  on ar_stops
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write support_options"
  on support_options
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write analytics"
  on walk_interactions
  for all
  using (is_admin())
  with check (is_admin());

create policy "Admin write artisan analytics"
  on artisan_interactions
  for all
  using (is_admin())
  with check (is_admin());


