-- Aba Memórias da Central de ferramentas. Não toca nas tabelas do app de tarefas e pode ser
-- aplicada mais de uma vez.
--
-- Ler: só o dono, logado (RLS). Escrever: ninguém pela API; só a função publicar_memorias, que
-- o PC chama com um segredo próprio. O segredo permite trocar as memórias do dono e mais nada:
-- não lê, não apaga e não alcança outra tabela.

create table if not exists public.memorias (
  user_id uuid primary key references auth.users(id) on delete cascade,
  dados jsonb not null,
  publicado_em timestamptz not null default now()
);

alter table public.memorias enable row level security;
revoke all on public.memorias from public, anon, authenticated;
grant select on public.memorias to authenticated;

drop policy if exists "ver proprias memorias" on public.memorias;
create policy "ver proprias memorias" on public.memorias
  for select to authenticated using (user_id = (select auth.uid()));

-- Fora do schema public: a API do Supabase não enxerga.
create schema if not exists privado;
revoke all on schema privado from public, anon, authenticated;

-- Guarda só o hash do segredo. Um por pessoa: cadastrar outro cancela o anterior.
create table if not exists privado.publicadores (
  user_id uuid primary key references auth.users(id) on delete cascade,
  segredo_hash text not null unique check (segredo_hash ~ '^[0-9a-f]{64}$')
);
alter table privado.publicadores enable row level security;
revoke all on privado.publicadores from public, anon, authenticated;

-- Devolve false em vez de erro quando o segredo não vale: não diz o motivo a quem tenta.
create or replace function public.publicar_memorias(p_segredo text, p_dados jsonb)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  dono uuid;
begin
  if p_segredo is null or length(p_segredo) <> 64 then return false; end if;
  select user_id into dono from privado.publicadores
    where segredo_hash = encode(sha256(convert_to(p_segredo, 'UTF8')), 'hex');
  if dono is null then return false; end if;

  if p_dados is null
     or jsonb_typeof(p_dados -> 'nodes') is distinct from 'array'
     or jsonb_typeof(p_dados -> 'links') is distinct from 'array'
     or octet_length(p_dados::text) > 8000000 then
    raise exception 'formato inesperado';
  end if;

  insert into public.memorias as m (user_id, dados, publicado_em) values (dono, p_dados, now())
    on conflict (user_id) do update set dados = excluded.dados, publicado_em = excluded.publicado_em;
  return true;
end;
$$;

revoke all on function public.publicar_memorias(text, jsonb) from public, anon, authenticated;
grant execute on function public.publicar_memorias(text, jsonb) to anon;
