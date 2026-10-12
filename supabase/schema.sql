-- =====================================================================
--  BUFFET BORA BORA — Sistema de Controle de Cozinha
--  SQL completo para o Supabase (Postgres)
--
--  Como usar: Supabase → SQL Editor → New query → cole TUDO → Run.
--  Pode rodar de novo sem problema (o script é "idempotente" nas
--  funções e políticas; as tabelas só são criadas se não existirem).
-- =====================================================================

set client_min_messages = warning;

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------
-- 1. PESSOAS E ACESSO
-- ---------------------------------------------------------------------

create table if not exists public.funcionarios (
  id            uuid primary key default gen_random_uuid(),
  nome          text not null,
  apelido       text,
  funcao        text,                                   -- cozinheira, auxiliar, copeiro, garçom...
  perfil        text not null default 'funcionario'
                check (perfil in ('funcionario','lider','gerente')),
  cor           text not null default '#FF7A00',
  avatar        text not null default '🙂',
  telefone      text,
  ativo         boolean not null default true,
  auth_user_id  uuid unique references auth.users(id) on delete set null,
  criado_em     timestamptz not null default now()
);

-- PINs ficam numa tabela separada e SEM nenhuma política de leitura:
-- ninguém consegue ler, só as funções do banco.
create table if not exists public.funcionario_pins (
  funcionario_id uuid primary key references public.funcionarios(id) on delete cascade,
  pin_hash       text not null,          -- bcrypt
  verificador    text not null,          -- sha256 usado só para conferência offline no tablet
  atualizado_em  timestamptz not null default now()
);

-- Contas de login que são TABLETS (aparelho fixo da cozinha)
create table if not exists public.dispositivos (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  nome       text not null default 'Tablet da cozinha',
  criado_em  timestamptz not null default now()
);

-- Sessões curtas criadas quando alguém digita o PIN no tablet
create table if not exists public.sessoes_pin (
  token          uuid primary key default gen_random_uuid(),
  funcionario_id uuid not null references public.funcionarios(id) on delete cascade,
  user_id        uuid not null,
  criado_em      timestamptz not null default now(),
  expira_em      timestamptz not null default now() + interval '18 hours'
);

create table if not exists public.pin_tentativas (
  id             bigserial primary key,
  funcionario_id uuid,
  user_id        uuid,
  ok             boolean not null,
  em             timestamptz not null default now()
);

create table if not exists public.turnos (
  id             uuid primary key default gen_random_uuid(),
  funcionario_id uuid not null references public.funcionarios(id) on delete cascade,
  entrada        timestamptz not null default now(),
  saida          timestamptz,
  criado_em      timestamptz not null default now()
);

create table if not exists public.configuracoes (
  chave  text primary key,
  valor  jsonb not null
);

-- ---------------------------------------------------------------------
-- 2. CADASTROS DA COZINHA
-- ---------------------------------------------------------------------

create table if not exists public.fornecedores (
  id           uuid primary key default gen_random_uuid(),
  nome         text not null,
  whatsapp     text,                    -- só números com DDD, ex.: 11999990000
  contato      text,
  dias_entrega text,
  obs          text,
  ativo        boolean not null default true,
  criado_em    timestamptz not null default now()
);

create table if not exists public.ingredientes (
  id              uuid primary key default gen_random_uuid(),
  nome            text not null,
  categoria       text not null default 'Mercearia',
  unidade         text not null default 'kg' check (unidade in ('kg','g','L','ml','un','cx','pct','dz','lata','maço','fardo')),
  estoque_atual   numeric(12,3) not null default 0,
  estoque_minimo  numeric(12,3) not null default 0,
  estoque_ideal   numeric(12,3),
  custo_unitario  numeric(12,2),
  fornecedor_id   uuid references public.fornecedores(id) on delete set null,
  ativo           boolean not null default true,
  atualizado_em   timestamptz not null default now(),
  criado_em       timestamptz not null default now()
);

create table if not exists public.equipamentos (
  id                   uuid primary key default gen_random_uuid(),
  nome                 text not null,
  categoria            text not null default 'Outros',
  local                text,
  marca                text,
  modelo               text,
  numero_serie         text,
  data_compra          date,
  garantia_ate         date,
  foto_url             text,
  status               text not null default 'funcionando'
                       check (status in ('funcionando','defeito','conserto','fora_uso')),
  controla_temperatura boolean not null default false,
  tipo_temperatura     text check (tipo_temperatura in ('geladeira','freezer','camara_fria','estufa','banho_maria','outro')),
  temp_min             numeric(5,1),
  temp_max             numeric(5,1),
  obs                  text,
  ativo                boolean not null default true,
  criado_em            timestamptz not null default now()
);

create table if not exists public.utensilios (
  id                  uuid primary key default gen_random_uuid(),
  nome                text not null,
  categoria           text not null default 'Louça',
  quantidade_esperada integer not null default 0,
  custo_unitario      numeric(12,2),
  ativo               boolean not null default true,
  criado_em           timestamptz not null default now()
);

create table if not exists public.receitas (
  id                   uuid primary key default gen_random_uuid(),
  nome                 text not null,
  categoria            text not null default 'Salgados',
  unidade_porcao       text not null default 'unidade',   -- "unidade", "fatia", "100 g", "copo"...
  porcoes_padrao       numeric(10,2) not null default 100,
  porcoes_por_adulto   numeric(10,2) not null default 1,
  porcoes_por_crianca  numeric(10,2) not null default 1,
  tempo_preparo_min    integer,
  modo_preparo         text,
  foto_url             text,
  ativo                boolean not null default true,
  criado_em            timestamptz not null default now()
);

create table if not exists public.receita_ingredientes (
  id                    uuid primary key default gen_random_uuid(),
  receita_id            uuid not null references public.receitas(id) on delete cascade,
  ingrediente_id        uuid not null references public.ingredientes(id) on delete restrict,
  quantidade_por_porcao numeric(12,5) not null,
  obs                   text,
  criado_em             timestamptz not null default now()
);

create table if not exists public.opcoes_rapidas (
  id        uuid primary key default gen_random_uuid(),
  tipo      text not null,             -- mesmo valor de ocorrencias.tipo
  texto     text not null,
  ordem     integer not null default 0,
  ativo     boolean not null default true,
  criado_em timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 3. FESTAS
-- ---------------------------------------------------------------------

create table if not exists public.festas (
  id             uuid primary key default gen_random_uuid(),
  data           date not null,
  hora_inicio    time not null,
  hora_fim       time,
  cliente        text not null,
  aniversariante text,
  idade          text,
  tema           text,
  salao          text,
  adultos        integer not null default 0,
  criancas       integer not null default 0,
  alergias       text,              -- alergias e restrições: aparecem em VERMELHO
  bolo           text,
  pedidos        text,              -- pedidos especiais do cliente
  observacoes    text,
  status         text not null default 'confirmada' check (status in ('confirmada','realizada','cancelada')),
  criado_em      timestamptz not null default now()
);

create table if not exists public.festa_cardapio (
  id             uuid primary key default gen_random_uuid(),
  festa_id       uuid not null references public.festas(id) on delete cascade,
  receita_id     uuid not null references public.receitas(id) on delete restrict,
  porcoes_ajuste numeric(10,2),     -- se preenchido, substitui o cálculo automático
  obs            text,
  criado_em      timestamptz not null default now()
);

create table if not exists public.festa_cronograma (
  id             uuid primary key default gen_random_uuid(),
  festa_id       uuid not null references public.festas(id) on delete cascade,
  tarefa         text not null,
  inicio         timestamptz not null,
  responsavel_id uuid references public.funcionarios(id) on delete set null,
  feito_em       timestamptz,
  feito_por      uuid references public.funcionarios(id) on delete set null,
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 4. OCORRÊNCIAS
-- ---------------------------------------------------------------------

create table if not exists public.ocorrencias (
  id              uuid primary key default gen_random_uuid(),
  tipo            text not null check (tipo in ('ingrediente','equip_falta','equip_quebrado','utensilio','estrutura','limpeza','acidente','outro')),
  item            text not null,
  ingrediente_id  uuid references public.ingredientes(id) on delete set null,
  equipamento_id  uuid references public.equipamentos(id) on delete set null,
  utensilio_id    uuid references public.utensilios(id) on delete set null,
  quantidade      numeric(12,3),
  urgencia        text not null default 'hoje' check (urgencia in ('pode_esperar','hoje','agora')),
  foto_url        text,
  observacao      text,
  festa_id        uuid references public.festas(id) on delete set null,
  status          text not null default 'aberta' check (status in ('aberta','andamento','resolvida')),
  criado_por      uuid not null references public.funcionarios(id),
  criado_em       timestamptz not null default now(),
  assumido_por    uuid references public.funcionarios(id),
  assumido_em     timestamptz,
  resolvido_por   uuid references public.funcionarios(id),
  resolvido_em    timestamptz,
  solucao         text
);

-- ---------------------------------------------------------------------
-- 5. ESTOQUE
-- ---------------------------------------------------------------------

create table if not exists public.estoque_movimentos (
  id             uuid primary key default gen_random_uuid(),
  ingrediente_id uuid not null references public.ingredientes(id) on delete cascade,
  tipo           text not null check (tipo in ('entrada','saida','ajuste')),
  quantidade     numeric(12,3) not null,   -- no ajuste = quantidade contada (novo saldo)
  saldo_apos     numeric(12,3),
  festa_id       uuid references public.festas(id) on delete set null,
  obs            text,
  funcionario_id uuid not null references public.funcionarios(id),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 6. VALIDADES E DESCARTE
-- ---------------------------------------------------------------------

create table if not exists public.validades (
  id             uuid primary key default gen_random_uuid(),
  descricao      text not null,
  tipo           text not null default 'preparo' check (tipo in ('preparo','aberto','descongelado','outro')),
  ingrediente_id uuid references public.ingredientes(id) on delete set null,
  receita_id     uuid references public.receitas(id) on delete set null,
  quantidade     numeric(12,3),
  unidade        text,
  produzido_em   timestamptz not null default now(),
  validade       date not null,
  local          text,
  status         text not null default 'ativo' check (status in ('ativo','usado','descartado')),
  criado_por     uuid not null references public.funcionarios(id),
  criado_em      timestamptz not null default now(),
  baixa_por      uuid references public.funcionarios(id),
  baixa_em       timestamptz
);

create table if not exists public.descartes (
  id             uuid primary key default gen_random_uuid(),
  validade_id    uuid references public.validades(id) on delete set null,
  item           text not null,
  ingrediente_id uuid references public.ingredientes(id) on delete set null,
  receita_id     uuid references public.receitas(id) on delete set null,
  quantidade     numeric(12,3),
  unidade        text,
  motivo         text not null check (motivo in ('vencido','estragou','sobra_festa','caiu_contaminou','queimou','outro')),
  custo_estimado numeric(12,2),
  festa_id       uuid references public.festas(id) on delete set null,
  obs            text,
  funcionario_id uuid not null references public.funcionarios(id),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 7. TEMPERATURAS
-- ---------------------------------------------------------------------

create table if not exists public.temperatura_horarios (
  id             uuid primary key default gen_random_uuid(),
  nome           text not null,           -- Abertura, Tarde, Fechamento...
  hora           time not null,
  tolerancia_min integer not null default 60,
  ativo          boolean not null default true,
  criado_em      timestamptz not null default now()
);

create table if not exists public.temperaturas (
  id             uuid primary key default gen_random_uuid(),
  equipamento_id uuid not null references public.equipamentos(id) on delete cascade,
  horario_id     uuid references public.temperatura_horarios(id) on delete set null,
  data_ref       date not null,
  valor          numeric(5,1) not null,
  fora_faixa     boolean not null default false,
  acao_corretiva text,
  funcionario_id uuid not null references public.funcionarios(id),
  registrado_em  timestamptz not null default now(),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 8. MANUTENÇÃO
-- ---------------------------------------------------------------------

create table if not exists public.manutencao_planos (
  id             uuid primary key default gen_random_uuid(),
  equipamento_id uuid references public.equipamentos(id) on delete cascade,
  tarefa         text not null,
  intervalo_dias integer not null default 30,
  ultima_em      date,
  proxima_em     date,
  aviso_dias     integer not null default 7,
  responsavel    text,                -- empresa/técnico que costuma fazer
  ativo          boolean not null default true,
  criado_em      timestamptz not null default now()
);

create table if not exists public.manutencoes (
  id             uuid primary key default gen_random_uuid(),
  equipamento_id uuid references public.equipamentos(id) on delete cascade,
  tipo           text not null default 'corretiva' check (tipo in ('corretiva','preventiva')),
  plano_id       uuid references public.manutencao_planos(id) on delete set null,
  ocorrencia_id  uuid references public.ocorrencias(id) on delete set null,
  descricao      text not null,
  tecnico        text,
  empresa        text,
  telefone       text,
  custo          numeric(12,2),
  status         text not null default 'aberta' check (status in ('aberta','em_conserto','concluida')),
  aberta_em      timestamptz not null default now(),
  concluida_em   timestamptz,
  solucao        text,
  funcionario_id uuid not null references public.funcionarios(id),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 9. UTENSÍLIOS (CONTAGENS)
-- ---------------------------------------------------------------------

create table if not exists public.contagens (
  id             uuid primary key default gen_random_uuid(),
  tipo           text not null check (tipo in ('pre_festa','pos_festa','geral')),
  festa_id       uuid references public.festas(id) on delete set null,
  obs            text,
  funcionario_id uuid not null references public.funcionarios(id),
  conferida_por  uuid references public.funcionarios(id),
  conferida_em   timestamptz,
  criado_em      timestamptz not null default now()
);

create table if not exists public.contagem_itens (
  id           uuid primary key default gen_random_uuid(),
  contagem_id  uuid not null references public.contagens(id) on delete cascade,
  utensilio_id uuid not null references public.utensilios(id) on delete cascade,
  contados     integer not null default 0,
  quebrados    integer not null default 0,
  perdidos     integer not null default 0,
  criado_em    timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 10. CHECKLISTS
-- ---------------------------------------------------------------------

create table if not exists public.checklists (
  id          uuid primary key default gen_random_uuid(),
  nome        text not null,
  tipo        text not null check (tipo in ('abertura','fechamento','limpeza_diaria','limpeza_semanal','pre_festa','pos_festa','outro')),
  frequencia  text not null default 'diaria' check (frequencia in ('diaria','semanal','festa')),
  dias_semana integer[] not null default '{0,1,2,3,4,5,6}',  -- 0 = domingo
  hora_limite time,
  icone       text not null default '✅',
  ordem       integer not null default 0,
  ativo       boolean not null default true,
  criado_em   timestamptz not null default now()
);

create table if not exists public.checklist_itens (
  id           uuid primary key default gen_random_uuid(),
  checklist_id uuid not null references public.checklists(id) on delete cascade,
  texto        text not null,
  ordem        integer not null default 0,
  obrigatorio  boolean not null default true,
  ativo        boolean not null default true,
  criado_em    timestamptz not null default now()
);

-- Os IDs de execução e marcação são gerados de forma determinística no
-- aparelho (checklist + data + festa), assim dois aparelhos offline não
-- criam a mesma execução duas vezes.
create table if not exists public.checklist_execucoes (
  id            uuid primary key,
  checklist_id  uuid not null references public.checklists(id) on delete cascade,
  data_ref      date not null,
  festa_id      uuid references public.festas(id) on delete cascade,
  iniciado_por  uuid references public.funcionarios(id),
  concluido_em  timestamptz,
  concluido_por uuid references public.funcionarios(id),
  criado_em     timestamptz not null default now()
);

create table if not exists public.checklist_marcacoes (
  id             uuid primary key,
  execucao_id    uuid not null references public.checklist_execucoes(id) on delete cascade,
  item_id        uuid not null references public.checklist_itens(id) on delete cascade,
  feito          boolean not null default true,
  obs            text,
  funcionario_id uuid not null references public.funcionarios(id),
  marcado_em     timestamptz not null default now(),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 11. MURAL DE RECADOS
-- ---------------------------------------------------------------------

create table if not exists public.recados (
  id        uuid primary key default gen_random_uuid(),
  texto     text not null,
  autor_id  uuid not null references public.funcionarios(id),
  para      text not null default 'cozinha' check (para in ('cozinha','gerencia','todos')),
  fixado    boolean not null default false,
  urgente   boolean not null default false,
  expira_em date,
  arquivado boolean not null default false,
  criado_em timestamptz not null default now()
);

create table if not exists public.recado_leituras (
  id             uuid primary key,   -- determinístico: recado + funcionário
  recado_id      uuid not null references public.recados(id) on delete cascade,
  funcionario_id uuid not null references public.funcionarios(id) on delete cascade,
  lido_em        timestamptz not null default now(),
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 12. LINHA DO TEMPO
-- ---------------------------------------------------------------------

create table if not exists public.eventos (
  id             uuid primary key default gen_random_uuid(),
  modulo         text not null,
  nivel          text not null default 'info' check (nivel in ('info','ok','atencao','urgente')),
  texto          text not null,
  ref_tabela     text,
  ref_id         uuid,
  funcionario_id uuid references public.funcionarios(id) on delete set null,
  criado_em      timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 13. ÍNDICES
-- ---------------------------------------------------------------------

create index if not exists ix_turnos_func          on public.turnos (funcionario_id, entrada desc);
create index if not exists ix_turnos_abertos       on public.turnos (funcionario_id) where saida is null;
create index if not exists ix_ingred_forn          on public.ingredientes (fornecedor_id);
create index if not exists ix_receita_ing          on public.receita_ingredientes (receita_id);
create index if not exists ix_receita_ing_ing      on public.receita_ingredientes (ingrediente_id);
create index if not exists ix_festas_data          on public.festas (data);
create index if not exists ix_festa_cardapio       on public.festa_cardapio (festa_id);
create index if not exists ix_festa_crono          on public.festa_cronograma (festa_id, inicio);
create index if not exists ix_ocor_status          on public.ocorrencias (status, urgencia);
create index if not exists ix_ocor_criado          on public.ocorrencias (criado_em desc);
create index if not exists ix_ocor_tipo            on public.ocorrencias (tipo, criado_em desc);
create index if not exists ix_ocor_equip           on public.ocorrencias (equipamento_id);
create index if not exists ix_ocor_festa           on public.ocorrencias (festa_id);
create index if not exists ix_mov_ing              on public.estoque_movimentos (ingrediente_id, criado_em desc);
create index if not exists ix_mov_criado           on public.estoque_movimentos (criado_em desc);
create index if not exists ix_val_status           on public.validades (status, validade);
create index if not exists ix_desc_criado          on public.descartes (criado_em desc);
create index if not exists ix_temp_data            on public.temperaturas (data_ref, equipamento_id);
create index if not exists ix_manut_equip          on public.manutencoes (equipamento_id, aberta_em desc);
create index if not exists ix_planos_prox          on public.manutencao_planos (proxima_em);
create index if not exists ix_contagem_festa       on public.contagens (festa_id, tipo);
create index if not exists ix_contagem_itens       on public.contagem_itens (contagem_id);
create index if not exists ix_check_itens          on public.checklist_itens (checklist_id, ordem);
create index if not exists ix_check_exec           on public.checklist_execucoes (data_ref, checklist_id);
create index if not exists ix_check_marc           on public.checklist_marcacoes (execucao_id);
create index if not exists ix_recados_criado       on public.recados (criado_em desc);
create index if not exists ix_leituras_recado      on public.recado_leituras (recado_id);
create index if not exists ix_eventos_criado       on public.eventos (criado_em desc);
create index if not exists ix_sessoes_exp          on public.sessoes_pin (expira_em);
create index if not exists ix_pin_tent             on public.pin_tentativas (funcionario_id, em desc);

-- ---------------------------------------------------------------------
-- 14. FUNÇÕES DE PERMISSÃO
-- ---------------------------------------------------------------------

-- 'tablet' = conta de aparelho da cozinha; 'pessoa' = funcionário com login próprio
create or replace function public.fn_papel() returns text
language sql stable security definer set search_path = public as $$
  select case
    when auth.uid() is null then null
    when exists (select 1 from dispositivos where user_id = auth.uid()) then 'tablet'
    when exists (select 1 from funcionarios where auth_user_id = auth.uid() and ativo) then 'pessoa'
    else null end
$$;

create or replace function public.fn_e_membro() returns boolean
language sql stable security definer set search_path = public as $$
  select public.fn_papel() is not null
$$;

-- Quem está fazendo a ação agora:
--  * login pessoal → o funcionário ligado à conta
--  * tablet        → o funcionário da sessão de PIN enviada no cabeçalho x-pin-token
create or replace function public.fn_ator() returns uuid
language plpgsql stable security definer set search_path = public as $$
declare
  v_id  uuid;
  v_tok text;
begin
  if auth.uid() is null then return null; end if;

  select id into v_id from funcionarios where auth_user_id = auth.uid() and ativo;
  if v_id is not null then return v_id; end if;

  if not exists (select 1 from dispositivos where user_id = auth.uid()) then return null; end if;

  begin
    v_tok := current_setting('request.headers', true)::json ->> 'x-pin-token';
  exception when others then
    v_tok := null;
  end;
  if v_tok is null or v_tok !~* '^[0-9a-f-]{36}$' then return null; end if;

  select s.funcionario_id into v_id
    from sessoes_pin s join funcionarios f on f.id = s.funcionario_id
   where s.token = v_tok::uuid and s.user_id = auth.uid()
     and s.expira_em > now() and f.ativo;
  return v_id;
end $$;

create or replace function public.fn_ator_perfil() returns text
language sql stable security definer set search_path = public as $$
  select perfil from funcionarios where id = public.fn_ator()
$$;

-- fn_pode('lider') → líder ou gerente;  fn_pode('gerente') → só gerente
create or replace function public.fn_pode(p_nivel text) returns boolean
language sql stable security definer set search_path = public as $$
  select case p_nivel
    when 'funcionario' then public.fn_ator() is not null
    when 'lider'       then coalesce(public.fn_ator_perfil() in ('lider','gerente'), false)
    when 'gerente'     then coalesce(public.fn_ator_perfil() = 'gerente', false)
    else false end
$$;

-- ---------------------------------------------------------------------
-- 15. PIN: login no tablet, cadastro e conferência offline
-- ---------------------------------------------------------------------

create or replace function public.fn_login_pin(p_funcionario uuid, p_pin text) returns json
language plpgsql volatile security definer set search_path = public, extensions as $$
declare
  v_hash  text;
  v_falhas int;
  v_tok   uuid;
  v_exp   timestamptz;
begin
  if public.fn_papel() is null then
    raise exception 'Aparelho sem permissão' using errcode = '42501';
  end if;

  select count(*) into v_falhas from pin_tentativas
   where funcionario_id = p_funcionario and not ok and em > now() - interval '5 minutes';
  -- (devolve o erro em vez de "raise" para a tentativa errada ficar gravada)
  if v_falhas >= 5 then
    return json_build_object('erro', 'Muitas tentativas erradas. Espere 5 minutos.');
  end if;

  select p.pin_hash into v_hash
    from funcionario_pins p join funcionarios f on f.id = p.funcionario_id
   where p.funcionario_id = p_funcionario and f.ativo;

  if v_hash is null or crypt(p_pin, v_hash) <> v_hash then
    insert into pin_tentativas (funcionario_id, user_id, ok) values (p_funcionario, auth.uid(), false);
    return json_build_object('erro', 'PIN errado');
  end if;

  insert into pin_tentativas (funcionario_id, user_id, ok) values (p_funcionario, auth.uid(), true);
  delete from sessoes_pin where expira_em < now() - interval '1 day';
  delete from pin_tentativas where em < now() - interval '30 days';

  insert into sessoes_pin (funcionario_id, user_id) values (p_funcionario, auth.uid())
  returning token, expira_em into v_tok, v_exp;

  return json_build_object('token', v_tok, 'expira_em', v_exp);
end $$;

create or replace function public.fn_definir_pin(p_funcionario uuid, p_pin text) returns void
language plpgsql volatile security definer set search_path = public, extensions as $$
begin
  if not public.fn_pode('gerente') then
    raise exception 'Só o gerente pode mudar PIN' using errcode = '42501';
  end if;
  if p_pin !~ '^[0-9]{4}$' then
    raise exception 'O PIN precisa ter 4 números' using errcode = 'P0001';
  end if;
  insert into funcionario_pins (funcionario_id, pin_hash, verificador, atualizado_em)
  values (p_funcionario, crypt(p_pin, gen_salt('bf')),
          encode(digest(p_funcionario::text || ':' || p_pin || ':borabora', 'sha256'), 'hex'), now())
  on conflict (funcionario_id) do update
     set pin_hash = excluded.pin_hash, verificador = excluded.verificador, atualizado_em = now();
  delete from sessoes_pin where funcionario_id = p_funcionario;
end $$;

-- Para o tablet conseguir conferir PIN quando a internet cair
create or replace function public.fn_verificadores_offline()
returns table (funcionario_id uuid, verificador text)
language sql stable security definer set search_path = public as $$
  select p.funcionario_id, p.verificador
    from funcionario_pins p join funcionarios f on f.id = p.funcionario_id
   where f.ativo and public.fn_papel() = 'tablet'
$$;

-- Diz ao app quem é a conta logada
create or replace function public.fn_quem_sou() returns json
language sql stable security definer set search_path = public as $$
  select json_build_object(
    'papel', public.fn_papel(),
    'funcionario_id', (select id from funcionarios where auth_user_id = auth.uid() and ativo),
    'dispositivo', (select nome from dispositivos where user_id = auth.uid())
  )
$$;

-- ---------------------------------------------------------------------
-- 16. GATILHOS (regras automáticas)
-- ---------------------------------------------------------------------

-- Movimento de estoque atualiza o saldo do ingrediente
create or replace function public.fn_aplica_movimento() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_saldo numeric;
begin
  if tg_op = 'INSERT' then
    update ingredientes
       set estoque_atual = case new.tipo
             when 'ajuste'  then new.quantidade
             when 'entrada' then estoque_atual + new.quantidade
             else greatest(estoque_atual - new.quantidade, 0) end,
           atualizado_em = now()
     where id = new.ingrediente_id
     returning estoque_atual into v_saldo;
    new.saldo_apos := v_saldo;
    return new;
  elsif tg_op = 'DELETE' then
    if old.tipo <> 'ajuste' then
      update ingredientes
         set estoque_atual = greatest(estoque_atual + case old.tipo when 'entrada' then -old.quantidade else old.quantidade end, 0),
             atualizado_em = now()
       where id = old.ingrediente_id;
    end if;
    return old;
  end if;
  return null;
end $$;

drop trigger if exists tg_mov_ins on public.estoque_movimentos;
create trigger tg_mov_ins before insert on public.estoque_movimentos
  for each row execute function public.fn_aplica_movimento();
drop trigger if exists tg_mov_del on public.estoque_movimentos;
create trigger tg_mov_del after delete on public.estoque_movimentos
  for each row execute function public.fn_aplica_movimento();

-- Temperatura: marca automaticamente se está fora da faixa
create or replace function public.fn_temp_faixa() returns trigger
language plpgsql security definer set search_path = public as $$
declare e record;
begin
  select temp_min, temp_max into e from equipamentos where id = new.equipamento_id;
  new.fora_faixa := (e.temp_min is not null and new.valor < e.temp_min)
                 or (e.temp_max is not null and new.valor > e.temp_max);
  return new;
end $$;

drop trigger if exists tg_temp_faixa on public.temperaturas;
create trigger tg_temp_faixa before insert or update of valor on public.temperaturas
  for each row execute function public.fn_temp_faixa();

-- Ocorrência de "equipamento quebrado" muda o status do equipamento
create or replace function public.fn_ocor_equip() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.tipo = 'equip_quebrado' and new.equipamento_id is not null then
    update equipamentos set status = 'defeito'
     where id = new.equipamento_id and status = 'funcionando';
  end if;
  return new;
end $$;

drop trigger if exists tg_ocor_equip on public.ocorrencias;
create trigger tg_ocor_equip after insert on public.ocorrencias
  for each row execute function public.fn_ocor_equip();

-- Manutenção preventiva feita → atualiza a próxima data do plano
create or replace function public.fn_manut_plano() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_dia date;
begin
  if new.plano_id is not null and new.status = 'concluida' then
    v_dia := (coalesce(new.concluida_em, new.aberta_em) at time zone 'America/Sao_Paulo')::date;
    update manutencao_planos
       set ultima_em = v_dia, proxima_em = v_dia + intervalo_dias
     where id = new.plano_id and (ultima_em is null or ultima_em <= v_dia);
  end if;
  return new;
end $$;

drop trigger if exists tg_manut_plano on public.manutencoes;
create trigger tg_manut_plano after insert or update of status on public.manutencoes
  for each row execute function public.fn_manut_plano();

-- Funcionário comum só pode mexer em algumas colunas de registros dos outros.
-- Argumentos: 1) coluna de autor (ou '-'), 2) colunas liberadas separadas por vírgula
create or replace function public.fn_guarda_edicao() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_autor_col text := tg_argv[0];
  v_livres    text[] := string_to_array(coalesce(tg_argv[1], ''), ',');
  v_old jsonb := to_jsonb(old);
  v_new jsonb := to_jsonb(new);
  c text;
begin
  -- gatilhos internos (sem usuário) passam
  if auth.uid() is null then return new; end if;
  if public.fn_pode('lider') then return new; end if;

  if tg_table_name = 'ocorrencias' and v_old->>'status' = 'resolvida' and v_new->>'status' <> 'resolvida' then
    raise exception 'Só líder ou gerente pode reabrir ocorrência' using errcode = '42501';
  end if;

  -- autor pode corrigir o próprio registro nos primeiros 30 minutos
  if v_autor_col <> '-' and (v_old->>v_autor_col)::uuid = public.fn_ator()
     and (v_old->>'criado_em')::timestamptz > now() - interval '30 minutes' then
    return new;
  end if;

  foreach c in array v_livres loop
    if c <> '' then
      v_old := v_old - c;
      v_new := v_new - c;
    end if;
  end loop;
  if v_old is distinct from v_new then
    raise exception 'Só líder ou gerente pode editar este registro' using errcode = '42501';
  end if;
  return new;
end $$;

drop trigger if exists tg_guarda on public.ocorrencias;
create trigger tg_guarda before update on public.ocorrencias for each row
  execute function public.fn_guarda_edicao('criado_por', 'status,assumido_por,assumido_em,resolvido_por,resolvido_em,solucao');
drop trigger if exists tg_guarda on public.validades;
create trigger tg_guarda before update on public.validades for each row
  execute function public.fn_guarda_edicao('criado_por', 'status,baixa_por,baixa_em');
drop trigger if exists tg_guarda on public.festa_cronograma;
create trigger tg_guarda before update on public.festa_cronograma for each row
  execute function public.fn_guarda_edicao('-', 'feito_em,feito_por');
drop trigger if exists tg_guarda on public.checklist_execucoes;
create trigger tg_guarda before update on public.checklist_execucoes for each row
  execute function public.fn_guarda_edicao('iniciado_por', 'concluido_em,concluido_por');
drop trigger if exists tg_guarda on public.contagens;
create trigger tg_guarda before update on public.contagens for each row
  execute function public.fn_guarda_edicao('funcionario_id', '');
drop trigger if exists tg_guarda on public.recados;
create trigger tg_guarda before update on public.recados for each row
  execute function public.fn_guarda_edicao('autor_id', '');
drop trigger if exists tg_guarda on public.turnos;
create trigger tg_guarda before update on public.turnos for each row
  execute function public.fn_guarda_edicao('funcionario_id', 'saida');

-- ---------------------------------------------------------------------
-- 17. LISTA DE COMPRAS (view de apoio — o app também calcula sozinho)
-- ---------------------------------------------------------------------

create or replace view public.vw_lista_compras with (security_invoker = true) as
select coalesce(f.nome, 'Sem fornecedor') as fornecedor,
       f.whatsapp,
       i.nome as item,
       i.unidade,
       i.estoque_atual,
       i.estoque_minimo,
       greatest(coalesce(i.estoque_ideal, i.estoque_minimo * 2) - i.estoque_atual, 0) as comprar,
       'abaixo do mínimo'::text as motivo
  from ingredientes i left join fornecedores f on f.id = i.fornecedor_id
 where i.ativo and i.estoque_atual < i.estoque_minimo
union all
select coalesce(f.nome, 'Sem fornecedor'), f.whatsapp, o.item, i.unidade,
       i.estoque_atual, i.estoque_minimo, o.quantidade, 'ocorrência de falta'
  from ocorrencias o
  left join ingredientes i on i.id = o.ingrediente_id
  left join fornecedores f on f.id = i.fornecedor_id
 where o.tipo = 'ingrediente' and o.status <> 'resolvida'
   and (i.id is null or i.estoque_atual >= i.estoque_minimo);

-- ---------------------------------------------------------------------
-- 18. PERMISSÕES (GRANTS) E RLS
-- ---------------------------------------------------------------------

revoke all on all tables in schema public from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant select on public.vw_lista_compras to authenticated;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.fn_papel(), public.fn_e_membro(), public.fn_ator(),
  public.fn_ator_perfil(), public.fn_pode(text), public.fn_login_pin(uuid, text),
  public.fn_definir_pin(uuid, text), public.fn_verificadores_offline(), public.fn_quem_sou()
  to authenticated;

-- Liga o RLS em todas as tabelas e libera LEITURA para quem é da equipe
do $$
declare t text;
begin
  foreach t in array array[
    'funcionarios','funcionario_pins','dispositivos','sessoes_pin','pin_tentativas','turnos','configuracoes',
    'fornecedores','ingredientes','equipamentos','utensilios','receitas','receita_ingredientes','opcoes_rapidas',
    'festas','festa_cardapio','festa_cronograma','ocorrencias','estoque_movimentos','validades','descartes',
    'temperatura_horarios','temperaturas','manutencao_planos','manutencoes','contagens','contagem_itens',
    'checklists','checklist_itens','checklist_execucoes','checklist_marcacoes','recados','recado_leituras','eventos']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists ler on public.%I', t);
    execute format('drop policy if exists inserir on public.%I', t);
    execute format('drop policy if exists alterar on public.%I', t);
    execute format('drop policy if exists apagar on public.%I', t);
  end loop;

  -- Tabelas sensíveis: sem nenhuma política = ninguém lê pelo app
  --   funcionario_pins, sessoes_pin, pin_tentativas
  foreach t in array array[
    'funcionarios','dispositivos','turnos','configuracoes',
    'fornecedores','ingredientes','equipamentos','utensilios','receitas','receita_ingredientes','opcoes_rapidas',
    'festas','festa_cardapio','festa_cronograma','ocorrencias','estoque_movimentos','validades','descartes',
    'temperatura_horarios','temperaturas','manutencao_planos','manutencoes','contagens','contagem_itens',
    'checklists','checklist_itens','checklist_execucoes','checklist_marcacoes','recados','recado_leituras','eventos']
  loop
    execute format('create policy ler on public.%I for select to authenticated using ((select public.fn_e_membro()))', t);
  end loop;

  -- A) Só GERENTE cadastra/edita/apaga
  foreach t in array array['funcionarios','checklists','checklist_itens','temperatura_horarios',
                           'configuracoes','festas','festa_cardapio','opcoes_rapidas']
  loop
    execute format('create policy inserir on public.%I for insert to authenticated with check ((select public.fn_pode(''gerente'')))', t);
    execute format('create policy alterar on public.%I for update to authenticated using ((select public.fn_pode(''gerente''))) with check ((select public.fn_pode(''gerente'')))', t);
    execute format('create policy apagar  on public.%I for delete to authenticated using ((select public.fn_pode(''gerente'')))', t);
  end loop;

  -- B) LÍDER ou gerente cadastra/edita/apaga
  foreach t in array array['fornecedores','ingredientes','receitas','receita_ingredientes',
                           'equipamentos','manutencao_planos','utensilios']
  loop
    execute format('create policy inserir on public.%I for insert to authenticated with check ((select public.fn_pode(''lider'')))', t);
    execute format('create policy alterar on public.%I for update to authenticated using ((select public.fn_pode(''lider''))) with check ((select public.fn_pode(''lider'')))', t);
    execute format('create policy apagar  on public.%I for delete to authenticated using ((select public.fn_pode(''lider'')))', t);
  end loop;
end $$;

-- C) Registros do dia a dia: qualquer funcionário identificado (PIN) registra,
--    sempre em nome dele mesmo. Apagar = líder ou gerente.

-- ocorrências
create policy inserir on public.ocorrencias for insert to authenticated
  with check (criado_por = (select public.fn_ator()));
create policy alterar on public.ocorrencias for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.ocorrencias for delete to authenticated
  using ((select public.fn_pode('lider')));

-- estoque
create policy inserir on public.estoque_movimentos for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()) and (tipo <> 'ajuste' or (select public.fn_pode('lider'))));
create policy alterar on public.estoque_movimentos for update to authenticated
  using ((select public.fn_pode('lider'))) with check ((select public.fn_pode('lider')));
create policy apagar on public.estoque_movimentos for delete to authenticated
  using ((select public.fn_pode('lider')));

-- validades
create policy inserir on public.validades for insert to authenticated
  with check (criado_por = (select public.fn_ator()));
create policy alterar on public.validades for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.validades for delete to authenticated
  using ((select public.fn_pode('lider')));

-- descartes, temperaturas, manutenções, contagens (mesma regra: registra em seu nome; edita líder)
do $$
declare t text;
begin
  foreach t in array array['descartes','temperaturas','manutencoes']
  loop
    execute format('create policy inserir on public.%I for insert to authenticated with check (funcionario_id = (select public.fn_ator()))', t);
    execute format('create policy alterar on public.%I for update to authenticated using ((select public.fn_pode(''lider''))) with check ((select public.fn_pode(''lider'')))', t);
    execute format('create policy apagar  on public.%I for delete to authenticated using ((select public.fn_pode(''lider'')))', t);
  end loop;
end $$;

create policy inserir on public.contagens for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()));
create policy alterar on public.contagens for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.contagens for delete to authenticated
  using ((select public.fn_pode('lider')));

create policy inserir on public.contagem_itens for insert to authenticated
  with check ((select public.fn_ator()) is not null);
create policy alterar on public.contagem_itens for update to authenticated
  using ((select public.fn_pode('lider'))) with check ((select public.fn_pode('lider')));
create policy apagar on public.contagem_itens for delete to authenticated
  using ((select public.fn_pode('lider')));

-- cronograma da festa: líder monta, qualquer um marca "feito"
create policy inserir on public.festa_cronograma for insert to authenticated
  with check ((select public.fn_pode('lider')));
create policy alterar on public.festa_cronograma for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.festa_cronograma for delete to authenticated
  using ((select public.fn_pode('lider')));

-- checklists do dia
create policy inserir on public.checklist_execucoes for insert to authenticated
  with check ((select public.fn_ator()) is not null);
create policy alterar on public.checklist_execucoes for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.checklist_execucoes for delete to authenticated
  using ((select public.fn_pode('gerente')));

create policy inserir on public.checklist_marcacoes for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()));
create policy alterar on public.checklist_marcacoes for update to authenticated
  using ((select public.fn_ator()) is not null) with check (funcionario_id = (select public.fn_ator()));
create policy apagar on public.checklist_marcacoes for delete to authenticated
  using ((select public.fn_pode('lider')));

-- recados
create policy inserir on public.recados for insert to authenticated
  with check (autor_id = (select public.fn_ator()));
create policy alterar on public.recados for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.recados for delete to authenticated
  using ((select public.fn_pode('lider')) or autor_id = (select public.fn_ator()));

create policy inserir on public.recado_leituras for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()));
create policy alterar on public.recado_leituras for update to authenticated
  using (funcionario_id = (select public.fn_ator())) with check (funcionario_id = (select public.fn_ator()));
create policy apagar on public.recado_leituras for delete to authenticated
  using ((select public.fn_pode('gerente')));

-- turnos (entrada/saída com o próprio PIN; líder pode corrigir)
create policy inserir on public.turnos for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()) or (select public.fn_pode('lider')));
create policy alterar on public.turnos for update to authenticated
  using ((select public.fn_ator()) is not null) with check ((select public.fn_ator()) is not null);
create policy apagar on public.turnos for delete to authenticated
  using ((select public.fn_pode('gerente')));

-- linha do tempo
create policy inserir on public.eventos for insert to authenticated
  with check (funcionario_id = (select public.fn_ator()));
create policy apagar on public.eventos for delete to authenticated
  using ((select public.fn_pode('gerente')));

-- dispositivos: só leitura pelo app (cadastro é feito no SQL, ver instruções)

-- ---------------------------------------------------------------------
-- 19. FOTOS (Supabase Storage)
-- ---------------------------------------------------------------------

insert into storage.buckets (id, name, public)
values ('fotos', 'fotos', true)
on conflict (id) do nothing;

drop policy if exists "fotos ler"     on storage.objects;
drop policy if exists "fotos enviar"  on storage.objects;
drop policy if exists "fotos alterar" on storage.objects;
drop policy if exists "fotos apagar"  on storage.objects;
create policy "fotos ler"     on storage.objects for select to authenticated
  using (bucket_id = 'fotos' and (select public.fn_e_membro()));
create policy "fotos enviar"  on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and (select public.fn_e_membro()));
create policy "fotos alterar" on storage.objects for update to authenticated
  using (bucket_id = 'fotos' and (select public.fn_e_membro()));
create policy "fotos apagar"  on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and (select public.fn_e_membro()));

-- ---------------------------------------------------------------------
-- 20. TEMPO REAL (Realtime)
-- ---------------------------------------------------------------------

do $$
declare t text;
begin
  foreach t in array array[
    'funcionarios','turnos','configuracoes','fornecedores','ingredientes','equipamentos','utensilios',
    'receitas','receita_ingredientes','opcoes_rapidas','festas','festa_cardapio','festa_cronograma',
    'ocorrencias','estoque_movimentos','validades','descartes','temperatura_horarios','temperaturas',
    'manutencao_planos','manutencoes','contagens','contagem_itens','checklists','checklist_itens',
    'checklist_execucoes','checklist_marcacoes','recados','recado_leituras','eventos']
  loop
    if not exists (select 1 from pg_publication_tables
                    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

-- ---------------------------------------------------------------------
-- 21. CONFIGURAÇÕES PADRÃO
-- ---------------------------------------------------------------------

insert into public.configuracoes (chave, valor) values
  ('nome_buffet',        '"Buffet Bora Bora"'),
  ('descanso_minutos',   '3'),
  ('identificacao_seg',  '90'),
  ('dias_alerta_validade','1')
on conflict (chave) do nothing;

-- FIM ✔
