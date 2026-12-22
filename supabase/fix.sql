-- Fix script: Create all tables and seed data
-- Run in Supabase SQL Editor

-- 1. Profiles table
CREATE TABLE IF NOT EXISTS public.profiles (
  id         uuid primary key references auth.users (id) on delete cascade,
  name       text,
  role       text default 'customer' check (role in ('admin', 'customer')),
  created_at timestamptz not null default now()
);

-- 2. Products table
CREATE TABLE IF NOT EXISTS public.products (
  id                  uuid primary key default gen_random_uuid(),
  slug                text unique not null,
  name                text not null,
  price               numeric not null default 0,
  short_description   text,
  description         text,
  main_image          text,
  visible             boolean not null default true,
  light_requirement   text,
  water_requirement   text,
  care_instructions   text,
  suitable_location   text,
  temperature         text,
  humidity            text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

-- 3. Product Images table
CREATE TABLE IF NOT EXISTS public.product_images (
  id          uuid primary key default gen_random_uuid(),
  product_id  uuid not null references public.products (id) on delete cascade,
  image_url   text not null,
  public_id   text,
  created_at  timestamptz not null default now()
);

-- 4. Indexes
CREATE INDEX IF NOT EXISTS products_slug_idx ON public.products (slug);
CREATE INDEX IF NOT EXISTS products_visible_idx ON public.products (visible);
CREATE INDEX IF NOT EXISTS product_images_product_id_idx ON public.product_images (product_id);

-- 5. updated_at trigger
CREATE OR REPLACE FUNCTION public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

DROP TRIGGER IF EXISTS products_set_updated_at ON public.products;
CREATE TRIGGER products_set_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

-- 6. is_admin() function
CREATE OR REPLACE FUNCTION public.is_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

-- 7. RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_images ENABLE ROW LEVEL SECURITY;

-- 8. Policies
DROP POLICY IF EXISTS profiles_select ON public.profiles;
CREATE POLICY profiles_select ON public.profiles FOR SELECT
  USING (id = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS profiles_insert ON public.profiles;
CREATE POLICY profiles_insert ON public.profiles FOR INSERT
  WITH CHECK (id = auth.uid());

DROP POLICY IF EXISTS profiles_update ON public.profiles;
CREATE POLICY profiles_update ON public.profiles FOR UPDATE
  USING (id = auth.uid() OR public.is_admin())
  WITH CHECK (id = auth.uid() OR public.is_admin());

DROP POLICY IF EXISTS profiles_delete ON public.profiles;
CREATE POLICY profiles_delete ON public.profiles FOR DELETE
  USING (public.is_admin());

DROP POLICY IF EXISTS products_select ON public.products;
CREATE POLICY products_select ON public.products FOR SELECT
  USING (visible = true OR public.is_admin());

DROP POLICY IF EXISTS products_insert ON public.products;
CREATE POLICY products_insert ON public.products FOR INSERT
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS products_update ON public.products;
CREATE POLICY products_update ON public.products FOR UPDATE
  USING (public.is_admin()) WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS products_delete ON public.products;
CREATE POLICY products_delete ON public.products FOR DELETE
  USING (public.is_admin());

DROP POLICY IF EXISTS product_images_select ON public.product_images;
CREATE POLICY product_images_select ON public.product_images FOR SELECT
  USING (public.is_admin() OR EXISTS (
    select 1 from public.products p
    where p.id = product_images.product_id and p.visible = true
  ));

DROP POLICY IF EXISTS product_images_all ON public.product_images;
CREATE POLICY product_images_all ON public.product_images FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- 9. Admin profile for existing auth user
-- Replace 'b194c4f0-b64a-44a1-9cd7-69e7b4821328' if your admin user ID is different
INSERT INTO public.profiles (id, role)
VALUES ('b194c4f0-b64a-44a1-9cd7-69e7b4821328', 'admin')
ON CONFLICT (id) DO UPDATE SET role = 'admin';

-- Verify
SELECT 'profiles' as table_name, count(*) FROM public.profiles
UNION ALL SELECT 'products', count(*) FROM public.products
UNION ALL SELECT 'product_images', count(*) FROM public.product_images;
