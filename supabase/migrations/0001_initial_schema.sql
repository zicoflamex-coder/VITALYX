-- VITALYX initial schema. Execute in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_preferences (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  language text not null default 'fa' check (language in ('fa','en')),
  theme text not null default 'dark' check (theme in ('dark','light','system')),
  notifications_enabled boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.health_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  birth_date date,
  height_cm numeric(5,2),
  current_weight_kg numeric(5,2),
  activity_level text,
  sex_for_calculations text,
  onboarding_completed boolean not null default false,
  updated_at timestamptz not null default now(),
  check (height_cm is null or (height_cm > 0 and height_cm < 260)),
  check (current_weight_kg is null or (current_weight_kg > 0 and current_weight_kg < 500))
);

create table if not exists public.health_conditions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  category text not null,
  description text,
  user_confirmed boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.fitness_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  goal_type text not null,
  target_weight_kg numeric(5,2),
  target_description text,
  status text not null default 'draft' check (status in ('draft','active','paused','completed','rejected')),
  safety_review_status text not null default 'pending',
  starts_on date,
  ends_on date,
  created_at timestamptz not null default now()
);

create table if not exists public.onboarding_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'in_progress',
  current_stage text,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);

create table if not exists public.onboarding_answers (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.onboarding_sessions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  question_key text not null,
  answer jsonb not null,
  answer_status text not null default 'answered',
  created_at timestamptz not null default now(),
  unique(session_id, question_key)
);

create table if not exists public.weight_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  weight_kg numeric(5,2) not null check (weight_kg > 0 and weight_kg < 500),
  measured_at timestamptz not null default now(),
  source text not null default 'manual'
);

create table if not exists public.daily_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  activity_date date not null,
  steps integer not null default 0 check (steps >= 0),
  distance_m numeric(10,2),
  active_minutes integer not null default 0,
  estimated_calories numeric(10,2),
  source text not null,
  source_record_id text,
  created_at timestamptz not null default now(),
  unique(user_id, activity_date, source)
);

create table if not exists public.workout_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  plan_json jsonb not null,
  status text not null default 'proposed' check (status in ('proposed','active','paused','completed','rejected')),
  safety_review jsonb,
  approved_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.workout_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  plan_id uuid references public.workout_plans(id) on delete set null,
  activity_type text not null,
  duration_seconds integer,
  started_at timestamptz,
  completed_at timestamptz,
  notes text
);

create table if not exists public.water_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  amount_ml integer not null check (amount_ml > 0 and amount_ml <= 5000),
  consumed_at timestamptz not null default now()
);

create table if not exists public.food_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  meal_type text not null,
  description text not null,
  estimated_calories numeric(10,2),
  protein_g numeric(10,2),
  carbs_g numeric(10,2),
  fat_g numeric(10,2),
  estimation_source text,
  consumed_at timestamptz not null default now()
);

create table if not exists public.ai_conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text,
  created_at timestamptz not null default now()
);

create table if not exists public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('user','assistant','system')),
  content text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.ai_recommendations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  recommendation_type text not null,
  payload jsonb not null,
  safety_status text not null default 'pending',
  user_status text not null default 'pending',
  created_at timestamptz not null default now()
);

create table if not exists public.avatar_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  base_model_id text not null default 'human_base_01',
  appearance jsonb not null default '{}'::jsonb,
  evolution_level integer not null default 1 check (evolution_level >= 1),
  experience_points integer not null default 0 check (experience_points >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.avatar_unlocks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  item_id text not null,
  unlocked_at timestamptz not null default now(),
  unique(user_id, item_id)
);

create table if not exists public.achievements (
  id text primary key,
  title_fa text not null,
  title_en text not null,
  description_fa text,
  description_en text,
  xp_reward integer not null default 0
);

create table if not exists public.user_achievements (
  user_id uuid not null references public.profiles(id) on delete cascade,
  achievement_id text not null references public.achievements(id) on delete cascade,
  earned_at timestamptz not null default now(),
  primary key(user_id, achievement_id)
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  reminder_type text not null,
  title text not null,
  local_time time not null,
  weekdays integer[] not null default '{1,2,3,4,5,6,7}',
  enabled boolean not null default true,
  use_alarm boolean not null default false,
  sound_id text,
  created_at timestamptz not null default now()
);

create table if not exists public.consent_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  consent_type text not null,
  policy_version text not null,
  granted boolean not null,
  recorded_at timestamptz not null default now()
);

create table if not exists public.device_sync_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  source text not null,
  status text not null,
  details jsonb,
  created_at timestamptz not null default now()
);

-- Enable RLS on all user-owned tables.
do $$
declare t text;
begin
  foreach t in array array[
    'user_preferences','health_profiles','health_conditions',
    'fitness_goals','onboarding_sessions','onboarding_answers','weight_logs',
    'daily_activity','workout_plans','workout_sessions','water_logs','food_logs',
    'ai_conversations','ai_messages','ai_recommendations','avatar_profiles',
    'avatar_unlocks','user_achievements','reminders','consent_records','device_sync_logs'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create policy %I on public.%I for all using (auth.uid() = user_id) with check (auth.uid() = user_id)',
      t || '_owner_policy', t
    );
  end loop;
end $$;

-- profiles has id rather than user_id
create policy profiles_owner_policy on public.profiles
  for all using (auth.uid() = id) with check (auth.uid() = id);

-- Public catalog: achievements can be read by authenticated users.
alter table public.achievements enable row level security;
create policy achievements_read_authenticated on public.achievements
  for select to authenticated using (true);

-- Create profile rows automatically for new auth users.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', ''));
  insert into public.user_preferences(user_id) values (new.id);
  insert into public.avatar_profiles(user_id) values (new.id);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
