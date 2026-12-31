-- Aba Níveis: gráfico do nível estimado de testosterona a partir dos dias em que uma tarefa
-- (a aplicação) foi marcada. Não apaga nada: pode ser aplicada mais de uma vez.
-- dose_mg: miligramas por aplicação. basal: produção própria antes do uso, em ng/dL (0 = não conta).

create table if not exists public.niveis (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  tarefa_id uuid not null references public.tarefas(id) on delete cascade,
  dose_mg numeric not null check (dose_mg > 0 and dose_mg <= 5000),
  basal numeric not null default 0 check (basal >= 0 and basal <= 3000),
  criada_em timestamptz not null default now()
);

alter table public.niveis enable row level security;

drop policy if exists "ver proprios niveis" on public.niveis;
create policy "ver proprios niveis" on public.niveis
  for select to authenticated using (user_id = (select auth.uid()));
drop policy if exists "criar proprios niveis" on public.niveis;
create policy "criar proprios niveis" on public.niveis
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.tarefas t where t.id = tarefa_id and t.user_id = (select auth.uid()))
  );
drop policy if exists "editar proprios niveis" on public.niveis;
create policy "editar proprios niveis" on public.niveis
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.tarefas t where t.id = tarefa_id and t.user_id = (select auth.uid()))
  );
drop policy if exists "apagar proprios niveis" on public.niveis;
create policy "apagar proprios niveis" on public.niveis
  for delete to authenticated using (user_id = (select auth.uid()));
