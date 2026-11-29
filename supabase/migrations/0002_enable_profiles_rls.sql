-- VITALYX security hardening: protect profile rows with row-level security.
-- The initial schema created an owner policy but did not enable RLS on profiles.
-- This migration is safe to apply to databases where 0001_initial_schema.sql
-- has already been executed.

alter table public.profiles enable row level security;

-- Keep the existing owner policy from 0001_initial_schema.sql:
-- auth.uid() = id for both reads/writes.
