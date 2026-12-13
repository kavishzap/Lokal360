-- Clock in and clock out on each attendance day.
-- Run once in the Supabase SQL editor. Safe if the columns are already there.

alter table public.attendance_records
  add column if not exists clock_in time;

alter table public.attendance_records
  add column if not exists clock_out time;
