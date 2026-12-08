-- Staff password on the employee row, so the edit form can show it again.
-- Run once in the Supabase SQL editor on a database that already has employees.

alter table public.employees
  add column if not exists portal_password text not null default '';
