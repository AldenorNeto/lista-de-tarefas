-- Início e uso único das tarefas. Não apaga nada: pode ser aplicada mais de uma vez.
-- inicio: a tarefa só aparece em "A fazer" a partir desse dia (nulo = já vale desde o cadastro).
-- uso_unico: fica em "A fazer" até ser marcada uma vez; depois sai da lista.

alter table public.tarefas
  add column if not exists inicio date,
  add column if not exists uso_unico boolean not null default false;
