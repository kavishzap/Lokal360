-- Who created each order. Run once in the Supabase SQL editor.
-- Existing orders stay blank; new ones can store the employee id.

alter table public.orders
  add column if not exists created_by uuid;

alter table public.orders
  drop constraint if exists orders_created_by_fkey;

alter table public.orders
  add constraint orders_created_by_fkey
  foreign key (created_by) references public.employees (id) on delete set null;

create index if not exists orders_created_by_idx on public.orders (created_by);
