create table public.foods (
    id bigint generated always as identity primary key,
    name text not null,
    taste text not null,
    created_at timestamptz not null default now ()
);