-- Execute este script no SQL Editor do seu projeto Supabase.
-- Cada conta autenticada terá uma cópia privada e sincronizada das finanças.

create table if not exists public.finance_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"despesas": [], "receitas": []}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.finance_state enable row level security;

drop policy if exists "Usuário lê suas finanças" on public.finance_state;
create policy "Usuário lê suas finanças"
on public.finance_state for select
to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "Usuário grava suas finanças" on public.finance_state;
create policy "Usuário grava suas finanças"
on public.finance_state for insert
to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "Usuário atualiza suas finanças" on public.finance_state;
create policy "Usuário atualiza suas finanças"
on public.finance_state for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);
