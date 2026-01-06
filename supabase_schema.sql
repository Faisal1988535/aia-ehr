-- Create patients table
create table public.patients (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  phone text,
  age int,
  gender text check (gender in ('Male', 'Female', 'Other')),
  uhid text unique,
  address text,
  condition text,
  tag text,
  last_visit timestamp with time zone,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  user_id uuid references auth.users not null
);

-- Enable Row Level Security (RLS)
alter table public.patients enable row level security;

-- Create policies
create policy "Users can view their own patients" 
on public.patients for select 
using (auth.uid() = user_id);

create policy "Users can insert their own patients" 
on public.patients for insert 
with check (auth.uid() = user_id);

create policy "Users can update their own patients" 
on public.patients for update 
using (auth.uid() = user_id);

-- Create appointments table
create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references public.patients(id) not null,
  doctor_id uuid references auth.users(id) not null,
  date_time timestamp with time zone not null,
  status text check (status in ('upcoming', 'completed', 'cancelled', 'in-progress', 'waiting')) default 'upcoming',
  type text check (type in ('Consultation', 'Follow-up', 'Checkup', 'Lab Review')) default 'Consultation',
  notes text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.appointments enable row level security;

-- Policies
create policy "Users can view their own appointments" on public.appointments for select using (auth.uid() = doctor_id);
create policy "Users can insert their own appointments" on public.appointments for insert with check (auth.uid() = doctor_id);
create policy "Users can update their own appointments" on public.appointments for update using (auth.uid() = doctor_id);

