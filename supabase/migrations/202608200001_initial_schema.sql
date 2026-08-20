create extension if not exists pg_trgm;

create type public.app_role as enum ('employee', 'manager', 'admin');
create type public.vendor_status as enum ('active', 'inactive', 'under_review', 'do_not_use');
create type public.project_status as enum ('planning', 'preconstruction', 'under_construction', 'completed', 'on_hold', 'cancelled');

create table public.organizations (
  id uuid primary key default gen_random_uuid(), name text not null,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  organization_id uuid not null references public.organizations(id), full_name text not null,
  role public.app_role not null default 'employee', is_active boolean not null default true,
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.vendor_types (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  name text not null, is_active boolean not null default true, created_at timestamptz not null default now(),
  unique(organization_id, name)
);
create table public.trades (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  name text not null, is_active boolean not null default true, created_at timestamptz not null default now(),
  unique(organization_id, name)
);
create table public.vendors (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  vendor_type_id uuid references public.vendor_types(id), company_name text not null, legal_name text,
  normalized_name text generated always as (lower(regexp_replace(company_name, '[^a-z0-9]+', '', 'g'))) stored,
  status public.vendor_status not null default 'active', status_reason text,
  approved boolean not null default false, preferred boolean not null default false,
  phone text, email text, website text, address_line_1 text, city text, region text, postal_code text, country_code text not null default 'CA',
  archived_at timestamptz, created_by uuid not null references public.profiles(id), updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  constraint do_not_use_reason check (status <> 'do_not_use' or length(trim(status_reason)) > 0)
);
create table public.vendor_trades (
  vendor_id uuid not null references public.vendors(id) on delete cascade, trade_id uuid not null references public.trades(id),
  is_primary boolean not null default false, created_at timestamptz not null default now(), primary key(vendor_id, trade_id)
);
create unique index one_primary_trade_per_vendor on public.vendor_trades(vendor_id) where is_primary;
create table public.vendor_contacts (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  vendor_id uuid not null references public.vendors(id) on delete cascade, first_name text not null, last_name text,
  job_title text, email text, mobile_phone text, office_phone text, extension text, notes text,
  is_primary boolean not null default false, is_active boolean not null default true,
  created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create unique index one_primary_contact_per_vendor on public.vendor_contacts(vendor_id) where is_primary and is_active;
create table public.projects (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  name text not null, project_number text, address text, city text, region text, status public.project_status not null default 'planning',
  start_date date, estimated_completion date, actual_completion date, description text,
  created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(organization_id, project_number)
);
create table public.project_vendors (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  project_id uuid not null references public.projects(id) on delete cascade, vendor_id uuid not null references public.vendors(id),
  trade_id uuid references public.trades(id), scope_description text, contract_amount numeric(14,2), start_date date, completion_date date,
  status text, performance_notes text, created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(),
  unique(project_id, vendor_id, trade_id)
);
create table public.vendor_notes (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  vendor_id uuid not null references public.vendors(id) on delete cascade, project_id uuid references public.projects(id),
  category text not null default 'general', body text not null, is_pinned boolean not null default false,
  created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.vendor_ratings (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  vendor_id uuid not null references public.vendors(id) on delete cascade, project_id uuid references public.projects(id),
  overall smallint not null check(overall between 1 and 5), quality smallint check(quality between 1 and 5), price smallint check(price between 1 and 5),
  reliability smallint check(reliability between 1 and 5), schedule smallint check(schedule between 1 and 5), communication smallint check(communication between 1 and 5), safety smallint check(safety between 1 and 5),
  comment text, created_by uuid not null references public.profiles(id), created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create unique index one_general_rating_per_user on public.vendor_ratings(vendor_id, created_by) where project_id is null;
create unique index one_project_rating_per_user on public.vendor_ratings(vendor_id, project_id, created_by) where project_id is not null;
create table public.vendor_documents (
  id uuid primary key default gen_random_uuid(), organization_id uuid not null references public.organizations(id),
  vendor_id uuid not null references public.vendors(id) on delete cascade, project_id uuid references public.projects(id),
  category text not null, display_name text not null, storage_path text not null unique, mime_type text not null, size_bytes bigint not null check(size_bytes > 0),
  description text, expires_on date, supersedes_id uuid references public.vendor_documents(id),
  created_by uuid not null references public.profiles(id), created_at timestamptz not null default now()
);
create table public.vendor_favourites (
  profile_id uuid not null references public.profiles(id) on delete cascade, vendor_id uuid not null references public.vendors(id) on delete cascade,
  created_at timestamptz not null default now(), primary key(profile_id, vendor_id)
);
create table public.audit_events (
  id bigint generated always as identity primary key, organization_id uuid not null references public.organizations(id), actor_id uuid references public.profiles(id),
  event_type text not null, entity_type text not null, entity_id uuid not null, metadata jsonb not null default '{}', created_at timestamptz not null default now()
);

create index vendors_org_status on public.vendors(organization_id, status) where archived_at is null;
create index vendors_name_trgm on public.vendors using gin(company_name gin_trgm_ops);
create index contacts_vendor on public.vendor_contacts(vendor_id);
create index contacts_email on public.vendor_contacts(lower(email));
create index project_vendors_vendor on public.project_vendors(vendor_id);
create index documents_expiration on public.vendor_documents(organization_id, expires_on) where expires_on is not null;
create index notes_vendor_date on public.vendor_notes(vendor_id, created_at desc);

create function public.requesting_org_id() returns uuid language sql stable security definer set search_path='' as $$
  select organization_id from public.profiles where id = auth.uid() and is_active;
$$;
create function public.requesting_role() returns public.app_role language sql stable security definer set search_path='' as $$
  select role from public.profiles where id = auth.uid() and is_active;
$$;
revoke all on function public.requesting_org_id() from public; grant execute on function public.requesting_org_id() to authenticated;
revoke all on function public.requesting_role() from public; grant execute on function public.requesting_role() to authenticated;

create function public.seed_organization_taxonomy() returns trigger language plpgsql security definer set search_path='' as $$
begin
  insert into public.vendor_types(organization_id, name) select new.id, unnest(array['Subcontractor','Supplier','Consultant','Architect','Engineer','Broker','Lawyer','Property Manager','Service Provider','Government','Utility','Other']);
  insert into public.trades(organization_id, name) select new.id, unnest(array['General Labour','Excavation','Demolition','Concrete','Formwork','Rebar','Structural Steel','Masonry','Framing','Drywall','Insulation','Roofing','Windows and Doors','Glazing','Electrical','Plumbing','HVAC','Fire Protection','Elevators','Flooring','Tile','Millwork','Painting','Landscaping','Paving','Surveying','Civil Engineering','Structural Engineering','Architecture','Environmental','Geotechnical','Testing and Inspection','Equipment Rental','Material Supplier','Other']);
  return new;
end $$;
create trigger seed_taxonomy_after_organization after insert on public.organizations for each row execute function public.seed_organization_taxonomy();

create function public.protect_vendor_decisions() returns trigger language plpgsql security definer set search_path='' as $$
begin
  if auth.uid() is not null and (old.approved, old.preferred, old.status) is distinct from (new.approved, new.preferred, new.status)
    and public.requesting_role() not in ('manager', 'admin') then
    raise exception 'Manager role required to change approval, preference, or vendor status';
  end if;
  new.updated_at = now();
  new.updated_by = coalesce(auth.uid(), new.updated_by);
  return new;
end $$;
create trigger protect_vendor_decisions_before_update before update on public.vendors for each row execute function public.protect_vendor_decisions();

alter table public.organizations enable row level security;
alter table public.profiles enable row level security;
alter table public.vendor_types enable row level security;
alter table public.trades enable row level security;
alter table public.vendors enable row level security;
alter table public.vendor_trades enable row level security;
alter table public.vendor_contacts enable row level security;
alter table public.projects enable row level security;
alter table public.project_vendors enable row level security;
alter table public.vendor_notes enable row level security;
alter table public.vendor_ratings enable row level security;
alter table public.vendor_documents enable row level security;
alter table public.vendor_favourites enable row level security;
alter table public.audit_events enable row level security;

create policy "members read own org" on public.organizations for select using(id=public.requesting_org_id());
create policy "members read profiles" on public.profiles for select using(organization_id=public.requesting_org_id());
create policy "admins manage profiles" on public.profiles for all using(organization_id=public.requesting_org_id() and public.requesting_role()='admin') with check(organization_id=public.requesting_org_id() and public.requesting_role()='admin');
create policy "org members read vendor types" on public.vendor_types for select using(organization_id=public.requesting_org_id());
create policy "admins manage vendor types" on public.vendor_types for all using(organization_id=public.requesting_org_id() and public.requesting_role()='admin') with check(organization_id=public.requesting_org_id() and public.requesting_role()='admin');
create policy "org members read trades" on public.trades for select using(organization_id=public.requesting_org_id());
create policy "admins manage trades" on public.trades for all using(organization_id=public.requesting_org_id() and public.requesting_role()='admin') with check(organization_id=public.requesting_org_id() and public.requesting_role()='admin');

-- Organization-scoped reference and business data. Sensitive operations still require server-side role checks.
do $$ declare t text; begin
  foreach t in array array['vendors','vendor_contacts','projects','project_vendors','vendor_notes','vendor_ratings','vendor_documents'] loop
    execute format('create policy "org members read" on public.%I for select using (organization_id=public.requesting_org_id())', t);
    execute format('create policy "org members create" on public.%I for insert with check (organization_id=public.requesting_org_id() and created_by=auth.uid())', t);
    execute format('create policy "org members update" on public.%I for update using (organization_id=public.requesting_org_id()) with check (organization_id=public.requesting_org_id())', t);
  end loop;
end $$;
create policy "org members read vendor trades" on public.vendor_trades for select using(exists(select 1 from public.vendors v where v.id=vendor_id and v.organization_id=public.requesting_org_id()));
create policy "org members manage vendor trades" on public.vendor_trades for all using(exists(select 1 from public.vendors v where v.id=vendor_id and v.organization_id=public.requesting_org_id())) with check(exists(select 1 from public.vendors v where v.id=vendor_id and v.organization_id=public.requesting_org_id()));
create policy "users own favourites" on public.vendor_favourites for all using(profile_id=auth.uid()) with check(profile_id=auth.uid() and exists(select 1 from public.vendors v where v.id=vendor_id and v.organization_id=public.requesting_org_id()));
create policy "org members read audit" on public.audit_events for select using(organization_id=public.requesting_org_id());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('vendor-documents','vendor-documents',false,10485760,array['application/pdf','image/jpeg','image/png','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']) on conflict(id) do nothing;
create policy "org members read vendor files" on storage.objects for select using(bucket_id='vendor-documents' and (storage.foldername(name))[1]=public.requesting_org_id()::text);
create policy "org members upload vendor files" on storage.objects for insert with check(bucket_id='vendor-documents' and (storage.foldername(name))[1]=public.requesting_org_id()::text);
