-- Use este arquivo SE VOCÊ JÁ RODOU o schema.sql antes (não apaga nada).
-- Se ainda não rodou o schema.sql, ignore este arquivo: o schema.sql já inclui estas colunas.
--
-- Rode no Supabase: SQL Editor > New query > Run

alter table public.tarefas
  add column if not exists inicio date,
  add column if not exists uso_unico boolean not null default false;
