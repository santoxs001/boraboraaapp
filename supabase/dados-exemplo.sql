-- =====================================================================
--  BUFFET BORA BORA — DADOS DE EXEMPLO (para testar)
--  Rode DEPOIS do schema.sql. As datas são relativas ao dia de hoje.
--  Gerado por scripts/gerar-dados-exemplo.mjs — não edite à mão.
--
--  PINs de teste:
--    Ricardo    1000  (gerente)
--    Dona Cida  2000  (lider)
--    Marlene    3001  (funcionario)
--    Zefa       3002  (funcionario)
--    Bruno      3003  (funcionario)
--    Thiago     3004  (funcionario)
--    Kátia      3005  (funcionario)
--    Well       3006  (funcionario)
--    Rô         3007  (funcionario)
--
--  Para APAGAR tudo e começar do zero (sem exemplos), rode antes:
--    truncate public.funcionarios, public.fornecedores, public.ingredientes, public.equipamentos,
--      public.utensilios, public.receitas, public.opcoes_rapidas, public.festas, public.temperatura_horarios,
--      public.checklists, public.eventos cascade;
-- =====================================================================

set client_min_messages = warning;
set search_path = public, extensions;

create or replace function pg_temp.d(n int) returns date language sql as
$$ select (now() at time zone 'America/Sao_Paulo')::date + n $$;
create or replace function pg_temp.ts(n int, h text) returns timestamptz language sql as
$$ select (((now() at time zone 'America/Sao_Paulo')::date + n) + h::time) at time zone 'America/Sao_Paulo' $$;

-- o saldo do estoque já vem pronto; não reaplicar os movimentos de exemplo
alter table public.estoque_movimentos disable trigger tg_mov_ins;

insert into public.funcionarios (id, nome, apelido, funcao, perfil, avatar, cor, ativo) values
  ('589c3a72-eb66-4f6b-bb42-241efec39830', 'Ricardo Almeida', 'Ricardo', 'Gerente de festas', 'gerente', '💼', '#3B82F6', true),
  ('712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'Aparecida Souza', 'Dona Cida', 'Líder de cozinha', 'lider', '👩‍🍳', '#D946EF', true),
  ('31c084a3-7cf8-49d0-99f0-8402312e71ad', 'Marlene Ferreira', 'Marlene', 'Cozinheira', 'funcionario', '👩‍🦱', '#FF7A00', true),
  ('adabccfc-1620-45e8-84c1-9b2df9e80164', 'Josefa Lima', 'Zefa', 'Auxiliar de cozinha', 'funcionario', '👵', '#00A6A6', true),
  ('eef049b2-8165-4556-9247-f767d623496c', 'Bruno Santos', 'Bruno', 'Copeiro', 'funcionario', '🧔', '#7C4DFF', true),
  ('97984266-cc0f-4cbb-a109-f65b017d0993', 'Thiago Oliveira', 'Thiago', 'Garçom', 'funcionario', '👨', '#8D6E63', true),
  ('dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', 'Kátia Ramos', 'Kátia', 'Auxiliar de cozinha', 'funcionario', '👩‍🦰', '#EC4899', true),
  ('dcb1356d-0cae-4053-af1a-c5987cf7d0ea', 'Wellington Costa', 'Well', 'Garçom', 'funcionario', '👨‍🦱', '#FFC21A', true),
  ('16b81cfd-150e-47f7-bd73-2a08357e1540', 'Rosângela Dias', 'Rô', 'Confeiteira', 'funcionario', '🧁', '#9CA3AF', true)
on conflict do nothing;

insert into public.fornecedores (id, nome, whatsapp, contato, dias_entrega, ativo) values
  ('6c42809b-0237-4b69-bd04-d12a976456d8', 'Atacadão Pirituba', '11900000001', 'Sr. Jorge', 'Seg, Qua e Sex', true),
  ('d6b43ecd-6223-4ee2-8ec0-95eda867fac3', 'Hortifruti Jaraguá', '11900000002', 'Dona Neide', 'Todo dia de manhã', true),
  ('fc90d467-fc04-4c4d-864b-aa4e00f80d6d', 'Açougue Boi de Ouro', '11900000003', 'Valdir', 'Ter e Sex', true),
  ('219c7655-14d7-4f2e-87e7-c7b7d7bcce80', 'Frios & Laticínios Freguesia', '11900000004', 'Patrícia', 'Qua e Sáb', true),
  ('d2e6a411-636d-474c-812f-814d26e64a14', 'Distribuidora de Bebidas Pirituba', '11900000005', 'Marcão', 'Sexta', true),
  ('45fa3ffb-5823-477c-8129-e40c8315aaf5', 'Embalagens Lapa', '11900000006', 'Fernanda', 'Terça', true),
  ('159f62dd-c039-4b1d-bdb3-46618287e4cf', 'Padaria Estrela de Pirituba', '11900000007', 'Seu Manoel', 'Todo dia', true)
on conflict do nothing;

insert into public.ingredientes (id, nome, categoria, unidade, estoque_atual, estoque_minimo, estoque_ideal, custo_unitario, fornecedor_id, ativo) values
  ('2ab472b3-beb3-4528-989b-2f062eb95aea', 'Farinha de trigo', 'Mercearia', 'kg', 32, 25, 50, 4.5, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('d681643f-49de-462e-aca5-1d9c0fc69dbd', 'Óleo de soja', 'Mercearia', 'L', 12, 20, 40, 7.9, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('84ba8cdd-8511-4402-bcc9-f171687ff3bb', 'Peito de frango', 'Carnes', 'kg', 18, 15, 30, 19.9, 'fc90d467-fc04-4c4d-864b-aa4e00f80d6d', true),
  ('b0b77c2e-2f3c-47f0-b933-6fcd1b44d9ab', 'Carne moída', 'Carnes', 'kg', 6, 8, 15, 36.9, 'fc90d467-fc04-4c4d-864b-aa4e00f80d6d', true),
  ('5d8d371c-791b-4b09-aea0-262072caa459', 'Salsicha', 'Carnes', 'kg', 10, 8, 15, 14.9, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('9f495a44-290f-4370-b1d2-1df943127387', 'Calabresa', 'Carnes', 'kg', 4, 3, 6, 24.9, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('bbaa39c1-db0f-4ee6-92a9-f26196d0af05', 'Queijo muçarela', 'Frios e laticínios', 'kg', 7, 6, 12, 39.9, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('4571463c-e835-4846-9233-37104e737a7c', 'Presunto', 'Frios e laticínios', 'kg', 5, 4, 8, 29.9, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('51909bf1-61ae-450f-9a0d-ca024448216f', 'Requeijão cremoso 1,5 kg', 'Frios e laticínios', 'un', 3, 4, 8, 32, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('b73ba15d-57d3-450e-9fbc-31dc5325586d', 'Manteiga', 'Frios e laticínios', 'kg', 3, 2, 5, 42, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('ce5ff49a-3e41-4667-ac50-ffe89dae56cc', 'Leite integral', 'Frios e laticínios', 'L', 24, 12, 36, 5.2, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('fe929dd9-3728-42ec-ab06-e59e01e831e6', 'Batata palito congelada', 'Congelados', 'kg', 20, 10, 30, 16.9, '219c7655-14d7-4f2e-87e7-c7b7d7bcce80', true),
  ('0099ae59-e775-46c3-aeba-8c339aac84a1', 'Leite condensado 395 g', 'Confeitaria', 'un', 18, 48, 96, 6.5, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('5acac46c-cb63-4838-af71-1d5d0f160628', 'Creme de leite 200 g', 'Confeitaria', 'un', 30, 24, 48, 3.2, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('06c849f3-d4b1-4d2c-9a17-7c44885a1bc3', 'Chocolate em pó 50%', 'Confeitaria', 'kg', 2.5, 2, 5, 32, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('47493f7d-b5af-4c3e-9b65-3e99ce9da477', 'Chocolate meio amargo (barra)', 'Confeitaria', 'kg', 3, 2, 5, 48, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('53ae55b9-9e3a-448b-917c-96fece61896f', 'Granulado de chocolate', 'Confeitaria', 'kg', 1.2, 2, 4, 24, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('b457a5bb-14f5-4452-b324-800f91b9706f', 'Coco ralado', 'Confeitaria', 'kg', 1.5, 1, 3, 38, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('2a4433fe-eec7-4757-b5b9-04f1fcf916dd', 'Fermento em pó', 'Confeitaria', 'kg', 0.5, 0.3, 1, 30, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('bdc70bbe-1658-479b-b3a7-8b30fee2cfca', 'Açúcar refinado', 'Mercearia', 'kg', 15, 10, 25, 4.8, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('9536ddee-0aae-4203-8ad6-994de5353005', 'Sal', 'Mercearia', 'kg', 5, 2, 5, 2.5, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('4d31397f-85c1-446e-b2fe-d693e4c63f2d', 'Farinha de rosca', 'Mercearia', 'kg', 0, 3, 6, 9.9, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('472ccbba-0a6d-4c55-ae81-7081f3c6384d', 'Molho de tomate pronto', 'Mercearia', 'kg', 8, 6, 12, 9.9, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('e2b49285-e653-4951-a93e-96af8f60ad32', 'Macarrão penne', 'Mercearia', 'kg', 10, 6, 12, 8.9, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('affacce4-1dee-421d-86ed-ff8b4f30eba5', 'Orégano', 'Mercearia', 'kg', 0.3, 0.2, 0.5, 60, '6c42809b-0237-4b69-bd04-d12a976456d8', true),
  ('d490fb26-7707-4ff2-add5-26a602ab9817', 'Ovos (bandeja com 30)', 'Hortifruti', 'cx', 4, 3, 8, 22, 'd6b43ecd-6223-4ee2-8ec0-95eda867fac3', true),
  ('19c3c011-9aeb-4b57-9667-f7dec1e0c113', 'Cebola', 'Hortifruti', 'kg', 6, 5, 10, 5.5, 'd6b43ecd-6223-4ee2-8ec0-95eda867fac3', true),
  ('e9241a2a-6ba3-45cf-b85d-aa3ecf9165e1', 'Alho', 'Hortifruti', 'kg', 1, 0.5, 2, 28, 'd6b43ecd-6223-4ee2-8ec0-95eda867fac3', true),
  ('2b91a712-16d0-4b1b-9cb7-0e6aa18dd2af', 'Tomate', 'Hortifruti', 'kg', 4, 5, 10, 7.9, 'd6b43ecd-6223-4ee2-8ec0-95eda867fac3', true),
  ('2ecd14fd-70b3-4f77-ae55-b2c2a898ea7a', 'Cheiro-verde', 'Hortifruti', 'maço', 6, 4, 10, 3, 'd6b43ecd-6223-4ee2-8ec0-95eda867fac3', true),
  ('37962fb4-68d0-401c-8e32-a0e741fc39ea', 'Pão de hot dog', 'Padaria', 'un', 120, 100, 200, 0.6, '159f62dd-c039-4b1d-bdb3-46618287e4cf', true),
  ('2c42fa84-8683-42e6-ba90-6ea92ad75692', 'Disco de mini pizza', 'Padaria', 'un', 80, 100, 250, 0.45, '159f62dd-c039-4b1d-bdb3-46618287e4cf', true),
  ('78cebe42-0dfd-406f-a2d3-dbe60dd1198e', 'Refrigerante cola 2 L', 'Bebidas', 'un', 36, 24, 60, 8.5, 'd2e6a411-636d-474c-812f-814d26e64a14', true),
  ('bc250e18-c06f-453d-8a26-4c09260f3535', 'Guaraná 2 L', 'Bebidas', 'un', 30, 24, 60, 7.5, 'd2e6a411-636d-474c-812f-814d26e64a14', true),
  ('9ac2661d-551c-4d1b-ae01-694785b84a2d', 'Suco de laranja integral', 'Bebidas', 'L', 20, 15, 40, 9.9, 'd2e6a411-636d-474c-812f-814d26e64a14', true),
  ('8331895f-4d13-4bc8-965b-28339b6a551b', 'Água mineral 500 ml (fardo 12)', 'Bebidas', 'fardo', 6, 5, 12, 14, 'd2e6a411-636d-474c-812f-814d26e64a14', true),
  ('b1dda7cb-c996-4e12-aeb7-4dfd23d21aef', 'Gelo (saco 5 kg)', 'Bebidas', 'pct', 4, 6, 15, 12, 'd2e6a411-636d-474c-812f-814d26e64a14', true),
  ('03a2535e-af0c-4bec-88cf-c860c135a8a5', 'Forminha nº 4 (pacote 100)', 'Descartáveis', 'pct', 3, 10, 20, 4.5, '45fa3ffb-5823-477c-8129-e40c8315aaf5', true),
  ('382af3b6-ecef-4dd9-aa47-6e6c0ab06c3a', 'Guardanapo (pacote 50)', 'Descartáveis', 'pct', 40, 30, 80, 2.9, '45fa3ffb-5823-477c-8129-e40c8315aaf5', true),
  ('716fb91f-0d13-43a8-9738-7c629558515f', 'Papel toalha', 'Limpeza', 'pct', 8, 6, 12, 7.9, '45fa3ffb-5823-477c-8129-e40c8315aaf5', true),
  ('1404c937-fa38-4b3f-8eb1-a2f4f8146a89', 'Detergente neutro 5 L', 'Limpeza', 'un', 2, 2, 4, 24, '45fa3ffb-5823-477c-8129-e40c8315aaf5', true)
on conflict do nothing;

insert into public.equipamentos (id, nome, categoria, local, marca, modelo, data_compra, garantia_ate, status, controla_temperatura, ativo, tipo_temperatura, temp_min, temp_max) values
  ('8aea23ca-ff9e-4ffd-9d8c-cf1c6f518f83', 'Fogão industrial 6 bocas', 'Cocção', 'Cozinha quente', 'Venâncio', 'FI-6', pg_temp.d(-900), pg_temp.d(-535), 'funcionando', false, true, null, null, null),
  ('dde27614-af71-4361-b99e-ad95baf9e731', 'Forno industrial a gás', 'Cocção', 'Cozinha quente', 'Progás', 'PRP-900', pg_temp.d(-700), pg_temp.d(-335), 'funcionando', false, true, null, null, null),
  ('bd178bc6-a7ad-44e2-b2fd-0f13df9e5901', 'Fritadeira elétrica 1', 'Cocção', 'Cozinha quente', 'Croydon', 'FZ2', pg_temp.d(-400), pg_temp.d(-35), 'funcionando', false, true, null, null, null),
  ('bf774b41-37a7-40b8-aab8-c0f0ce89590a', 'Fritadeira elétrica 2', 'Cocção', 'Cozinha quente', 'Croydon', 'FZ2', pg_temp.d(-400), pg_temp.d(-35), 'defeito', false, true, null, null, null),
  ('14935e49-f1f6-4e44-91d9-c44fbff9654f', 'Chapa bifeteira', 'Cocção', 'Cozinha quente', 'Metalcubas', 'CH-80', pg_temp.d(-600), null, 'funcionando', false, true, null, null, null),
  ('b557e40f-51ba-4edf-afea-0c840fad02b4', 'Liquidificador industrial 6 L', 'Preparo', 'Bancada de preparo', 'Skymsen', 'TA-6', pg_temp.d(-300), pg_temp.d(65), 'conserto', false, true, null, null, null),
  ('5c2823f5-28a2-4673-a583-85124f346754', 'Batedeira planetária 12 L', 'Preparo', 'Confeitaria', 'G.Paniz', 'BP-12', pg_temp.d(-500), null, 'funcionando', false, true, null, null, null),
  ('73905660-2d25-4920-bdeb-dcd13aa16ccb', 'Coifa / exaustor', 'Exaustão', 'Cozinha quente', 'Tramontina', null, pg_temp.d(-1200), null, 'funcionando', false, true, null, null, null),
  ('f5664575-cd4a-4cb5-a11c-192b9ce507a6', 'Micro-ondas 30 L', 'Aquecimento', 'Copa', 'Panasonic', null, pg_temp.d(-200), pg_temp.d(165), 'funcionando', false, true, null, null, null),
  ('5da7dc94-d1cd-4f27-848b-26c2438eaffa', 'Máquina de lavar louça', 'Lavagem', 'Área de lavagem', 'Hobart', 'AM-15', pg_temp.d(-800), null, 'funcionando', false, true, null, null, null),
  ('19b9db72-0a22-4745-bded-fa4b0a9d0905', 'Geladeira 4 portas', 'Refrigeração', 'Cozinha fria', 'Gelopar', null, pg_temp.d(-650), null, 'funcionando', true, true, 'geladeira', 0, 5),
  ('058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'Geladeira de bebidas', 'Refrigeração', 'Copa', 'Metalfrio', null, pg_temp.d(-650), null, 'funcionando', true, true, 'geladeira', 0, 7),
  ('438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'Freezer horizontal 1', 'Refrigeração', 'Estoque', 'Fricon', null, pg_temp.d(-650), null, 'funcionando', true, true, 'freezer', -25, -18),
  ('ed708f90-5434-4cba-a658-bdc882d0a02a', 'Freezer horizontal 2', 'Refrigeração', 'Estoque', 'Fricon', null, pg_temp.d(-650), null, 'funcionando', true, true, 'freezer', -25, -18),
  ('bc23b56e-efe7-49da-a86f-98b782436451', 'Câmara fria', 'Refrigeração', 'Estoque', 'Refrimate', null, pg_temp.d(-650), null, 'funcionando', true, true, 'camara_fria', 0, 4),
  ('d1191dec-8970-4678-90e6-3436b4f9de97', 'Estufa de salgados', 'Aquecimento', 'Copa', 'Marchesoni', null, pg_temp.d(-650), null, 'funcionando', true, true, 'estufa', 60, 85),
  ('09356c7e-e2cd-46a9-9b6e-d1a49a6f2fd8', 'Banho-maria', 'Aquecimento', 'Copa', 'Marchesoni', null, pg_temp.d(-650), null, 'funcionando', true, true, 'banho_maria', 60, 90)
on conflict do nothing;

insert into public.utensilios (id, nome, categoria, quantidade_esperada, custo_unitario, ativo) values
  ('0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 'Prato raso branco', 'Louça', 300, 12, true),
  ('47603200-183c-4f6a-acfc-4588999c8762', 'Prato de sobremesa', 'Louça', 300, 8, true),
  ('4957c18f-ec92-42af-83f2-a3db7d407de7', 'Garfo', 'Talheres', 350, 4, true),
  ('c82bce37-688e-482b-bf0f-2d79873b2148', 'Faca', 'Talheres', 300, 4, true),
  ('5ac18b85-af57-4328-bd34-862c1a33d184', 'Colher de sobremesa', 'Talheres', 300, 3.5, true),
  ('f93d752d-99ee-402b-a0da-7a5fad765887', 'Copo americano', 'Copos e taças', 400, 3, true),
  ('594f7b16-50c5-42cd-9688-7d8f31329899', 'Taça de vidro', 'Copos e taças', 150, 9, true),
  ('a01ba1c7-cff4-484b-a117-6eba2802ac9b', 'Travessa inox grande', 'Travessas', 40, 65, true),
  ('a31913ba-5d7a-4586-9350-c3a6fd0a2002', 'Travessa de vidro', 'Travessas', 30, 45, true),
  ('2a683413-22cd-432d-abdb-6860a74ed501', 'Réchaud', 'Réchauds', 12, 280, true),
  ('5d937e43-6141-4e41-ab0e-a46608b23ecf', 'Bandeja inox', 'Bandejas', 50, 55, true),
  ('f3e30c8a-5878-4581-a9af-aa053e1703d3', 'Jarra de suco', 'Outros', 25, 28, true),
  ('84511ce3-d0e9-4c8c-9dd8-ebec5d64d21b', 'Pegador de salgado', 'Outros', 40, 12, true),
  ('fcabb9d4-76eb-40c5-8817-67a9b061e17e', 'Concha', 'Outros', 15, 25, true)
on conflict do nothing;

insert into public.receitas (id, nome, categoria, unidade_porcao, porcoes_padrao, porcoes_por_adulto, porcoes_por_crianca, tempo_preparo_min, modo_preparo, ativo) values
  ('e42905a1-4bed-494d-b061-7b7d1541cbbb', 'Coxinha de frango', 'Salgados', 'unidade', 300, 6, 4, 150, '1. Cozinhe o frango com cebola, alho e sal. Desfie e misture com o requeijão.
2. Ferva o caldo do frango com manteiga, junte a farinha de uma vez e mexa até soltar da panela.
3. Deixe a massa amornar e sove.
4. Pegue 25 g de massa, abra na mão, recheie e modele a coxinha.
5. Passe no leite e na farinha de rosca.
6. Frite em óleo a 180 °C até dourar. Guarde na estufa a 65 °C.', true),
  ('84d8cad0-c8ce-41dc-82fd-673f3b4ce101', 'Bolinha de queijo', 'Salgados', 'unidade', 300, 4, 3, 120, '1. Faça a massa com leite, manteiga e farinha.
2. Corte a muçarela em cubinhos de 8 g.
3. Envolva cada cubinho com a massa e feche bem para não vazar.
4. Empane e frite em óleo a 180 °C.', true),
  ('436ba6f5-c8de-4ea5-a088-aeb06ee77e28', 'Risole de presunto e queijo', 'Salgados', 'unidade', 200, 4, 2, 120, '1. Faça a massa com leite e farinha, abra com o rolo.
2. Corte círculos, coloque presunto e queijo, feche em meia-lua.
3. Empane e frite.', true),
  ('3292ad9d-d973-4f1d-b071-6861b5ca375d', 'Mini pizza', 'Salgados', 'unidade', 200, 2, 2, 40, '1. Espalhe uma colher de molho no disco.
2. Coloque a muçarela e a calabresa fatiada.
3. Polvilhe orégano.
4. Forno a 220 °C por 8 a 10 minutos.', true),
  ('f71bea47-4f36-4ecd-89ad-a65bb39c455b', 'Cachorro-quente', 'Lanches', 'unidade', 100, 0.5, 1, 40, '1. Refogue cebola e tomate, junte o molho.
2. Cozinhe as salsichas no molho por 10 minutos.
3. Monte na hora de servir. Manter no banho-maria acima de 60 °C.', true),
  ('bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', 'Batata frita', 'Salgados', '100 g', 50, 0.8, 1, 20, '1. Frite a batata ainda congelada em óleo a 180 °C.
2. Escorra bem e salgue na hora de servir.
3. Não deixe na estufa mais de 30 minutos.', true),
  ('24c7e015-51fb-4c2d-b26e-96823e85d8b3', 'Penne ao sugo', 'Pratos quentes', '100 g', 80, 1.5, 0.5, 40, '1. Cozinhe o penne em água fervente com sal (al dente).
2. Refogue alho e cebola no óleo, junte o molho e deixe apurar 15 minutos.
3. Misture o macarrão no molho e finalize com cheiro-verde.
4. Servir no réchaud.', true),
  ('3cf5ba48-4568-4878-952a-a28281f5e3c1', 'Brigadeiro', 'Doces', 'unidade', 300, 3, 4, 60, '1. Leve ao fogo baixo o leite condensado, o chocolate e a manteiga.
2. Mexa sem parar até desgrudar do fundo da panela.
3. Deixe esfriar, enrole bolinhas de 15 g e passe no granulado.
4. Coloque nas forminhas.', true),
  ('3aac02c2-c75f-45c1-9d18-89d6fa85f96e', 'Beijinho', 'Doces', 'unidade', 200, 2, 3, 60, '1. Cozinhe o leite condensado com a manteiga e metade do coco até desgrudar.
2. Esfrie, enrole e passe no açúcar com o resto do coco.', true),
  ('7bf2af99-4907-4bef-933a-5d5bfbda85c0', 'Bolo de chocolate do buffet', 'Bolos', 'fatia', 80, 1, 1, 180, '1. Bata ovos, açúcar e óleo. Junte farinha, chocolate e leite. Por último o fermento.
2. Asse a 180 °C por 40 minutos.
3. Recheio: brigadeiro mole com creme de leite.
4. Cobertura: ganache com chocolate meio amargo e creme de leite.', true),
  ('1312e33d-4d4e-44e5-8ab4-a9986f2478b9', 'Refrigerante', 'Bebidas', 'copo 250 ml', 200, 3, 2, null, 'Servir bem gelado. Repor as jarras a cada 30 minutos.', true),
  ('41958623-37cc-40ad-89f8-d4f7f47eeb00', 'Suco de laranja', 'Bebidas', 'copo 200 ml', 100, 1, 1.5, 10, 'Servir gelado em jarras. Não deixar fora da geladeira por mais de 2 horas.', true)
on conflict do nothing;

insert into public.receita_ingredientes (id, receita_id, ingrediente_id, quantidade_por_porcao) values
  ('d1a74ed6-71ce-4488-82ff-c4770eb0e954', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '2ab472b3-beb3-4528-989b-2f062eb95aea', 0.009),
  ('b80faafe-fe03-440d-9a81-b234ed385de4', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '84ba8cdd-8511-4402-bcc9-f171687ff3bb', 0.01),
  ('f5cac739-f278-435c-83f0-65310b875e96', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.006),
  ('6d16af2c-0f3b-4a03-984a-46dcb66354a0', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '4d31397f-85c1-446e-b2fe-d693e4c63f2d', 0.002),
  ('38d7dc05-6933-460d-9cf2-4b276f56f8d0', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '19c3c011-9aeb-4b57-9667-f7dec1e0c113', 0.001),
  ('81681fd8-8369-4ea5-a96a-56a83cb9bb07', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '51909bf1-61ae-450f-9a0d-ca024448216f', 0.0007),
  ('ccf21af3-edec-48d4-939a-e0089b9aa00f', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', 'b73ba15d-57d3-450e-9fbc-31dc5325586d', 0.0005),
  ('afd7ccbe-6cd7-4231-9bc1-90b4038917cd', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', '9536ddee-0aae-4203-8ad6-994de5353005', 0.0002),
  ('43b81eb7-e0d6-4a3d-b2cc-fd6371d4a3cc', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', '2ab472b3-beb3-4528-989b-2f062eb95aea', 0.008),
  ('37c5a066-4935-43ad-9d93-6f910165a632', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', 'bbaa39c1-db0f-4ee6-92a9-f26196d0af05', 0.008),
  ('b511facf-80c6-419c-9786-f6140c2a2648', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.005),
  ('ee8e9cef-84b8-4da9-9baa-8d417daa41b3', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', '4d31397f-85c1-446e-b2fe-d693e4c63f2d', 0.002),
  ('2afd6595-bc96-4529-9190-e34daa427ff4', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', 'ce5ff49a-3e41-4667-ac50-ffe89dae56cc', 0.006),
  ('c4369d05-a3bf-4ffb-95fe-1f72ba1b8fbb', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', '9536ddee-0aae-4203-8ad6-994de5353005', 0.0002),
  ('6370e554-6e17-4895-ac3f-fd4ffe332edd', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', '2ab472b3-beb3-4528-989b-2f062eb95aea', 0.008),
  ('37a6bd16-fd4b-4bb1-9a42-d15ea8a2ac2c', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', '4571463c-e835-4846-9233-37104e737a7c', 0.005),
  ('569903d4-0d32-4a60-b95f-9752e2ef122e', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', 'bbaa39c1-db0f-4ee6-92a9-f26196d0af05', 0.005),
  ('02d95906-963c-4777-a525-eea500b35357', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.005),
  ('a3caf79c-56e5-4543-865f-4aadd1be1bc7', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', '4d31397f-85c1-446e-b2fe-d693e4c63f2d', 0.002),
  ('8cb0c3d4-6ba4-4310-a576-afeab9e317d8', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', 'ce5ff49a-3e41-4667-ac50-ffe89dae56cc', 0.006),
  ('4131f4a5-7c80-4b90-b6d3-84d390acdbd0', '3292ad9d-d973-4f1d-b071-6861b5ca375d', '2c42fa84-8683-42e6-ba90-6ea92ad75692', 1),
  ('46b387a6-5693-4af2-8547-307dd14c060d', '3292ad9d-d973-4f1d-b071-6861b5ca375d', '472ccbba-0a6d-4c55-ae81-7081f3c6384d', 0.015),
  ('20685f50-a9b3-48f8-9284-d6846629fce2', '3292ad9d-d973-4f1d-b071-6861b5ca375d', 'bbaa39c1-db0f-4ee6-92a9-f26196d0af05', 0.015),
  ('800ea11a-dd15-4ff0-ac66-0050bc38f226', '3292ad9d-d973-4f1d-b071-6861b5ca375d', '9f495a44-290f-4370-b1d2-1df943127387', 0.006),
  ('efc2b4f9-a582-43da-85cd-1b87ac8cde2f', '3292ad9d-d973-4f1d-b071-6861b5ca375d', 'affacce4-1dee-421d-86ed-ff8b4f30eba5', 0.0002),
  ('0cfa3b7b-03bd-48ee-9026-74eef3df5717', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', '37962fb4-68d0-401c-8e32-a0e741fc39ea', 1),
  ('5f792c9b-54f2-4da5-9bc9-d017e51c4c8d', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', '5d8d371c-791b-4b09-aea0-262072caa459', 0.05),
  ('b983e927-6c75-4e83-8484-653addc68f05', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', '472ccbba-0a6d-4c55-ae81-7081f3c6384d', 0.03),
  ('44f69f19-f49f-40a7-a94e-e0c0aba67bff', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', '19c3c011-9aeb-4b57-9667-f7dec1e0c113', 0.005),
  ('d0fc0783-30a0-495a-8847-d8b25cb14749', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', '2b91a712-16d0-4b1b-9cb7-0e6aa18dd2af', 0.01),
  ('ff83620f-66a5-49d4-b922-e8c68361b2b5', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', 'fe929dd9-3728-42ec-ab06-e59e01e831e6', 0.1),
  ('7f1c4984-bcc8-4c43-82b7-ce6aaf1a716e', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.01),
  ('fa65f407-4afc-428c-aeb8-3ec3b097487e', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', '9536ddee-0aae-4203-8ad6-994de5353005', 0.001),
  ('71505580-d9b8-429a-90d3-2a2caf568652', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', 'e2b49285-e653-4951-a93e-96af8f60ad32', 0.035),
  ('1705dd80-eaed-4807-bd10-e45d0e98389e', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', '472ccbba-0a6d-4c55-ae81-7081f3c6384d', 0.04),
  ('cc7b00f5-3c04-4de1-9453-9391a48b6969', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', '19c3c011-9aeb-4b57-9667-f7dec1e0c113', 0.005),
  ('78bec5b8-d2a8-483f-b024-cc6f55ab2173', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', 'e9241a2a-6ba3-45cf-b85d-aa3ecf9165e1', 0.001),
  ('3d820081-4ea7-4eb2-8495-f5ef2080192f', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.003),
  ('97cafa15-bec1-430a-ad69-d1a5e9e055eb', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', '2ecd14fd-70b3-4f77-ae55-b2c2a898ea7a', 0.02),
  ('c27aaae5-ead2-41dd-9d6a-6942b80b5482', '3cf5ba48-4568-4878-952a-a28281f5e3c1', '0099ae59-e775-46c3-aeba-8c339aac84a1', 0.04),
  ('cad19a01-c6df-4c8e-acf6-9c534ad51365', '3cf5ba48-4568-4878-952a-a28281f5e3c1', '06c849f3-d4b1-4d2c-9a17-7c44885a1bc3', 0.0012),
  ('132fe61c-9b24-4aef-a4aa-ee0b3587cafc', '3cf5ba48-4568-4878-952a-a28281f5e3c1', 'b73ba15d-57d3-450e-9fbc-31dc5325586d', 0.0006),
  ('2013882d-2b26-423c-8cb8-afea97687614', '3cf5ba48-4568-4878-952a-a28281f5e3c1', '53ae55b9-9e3a-448b-917c-96fece61896f', 0.003),
  ('9c07b425-2cf9-44b6-af79-95b8d9bb2795', '3cf5ba48-4568-4878-952a-a28281f5e3c1', '03a2535e-af0c-4bec-88cf-c860c135a8a5', 0.01),
  ('a1cc416c-2e0e-4eb0-824f-e8a64ad2d5c5', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', '0099ae59-e775-46c3-aeba-8c339aac84a1', 0.04),
  ('b527caed-f9d0-430c-8325-a060b9ebd5fb', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', 'b457a5bb-14f5-4452-b324-800f91b9706f', 0.003),
  ('931c6495-99f1-47c1-8a2b-ecbd9e92575f', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', 'b73ba15d-57d3-450e-9fbc-31dc5325586d', 0.0006),
  ('ba52e993-b58c-4a3f-ae26-f2f666f8cc4f', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', 'bdc70bbe-1658-479b-b3a7-8b30fee2cfca', 0.002),
  ('018eed67-9662-4fdd-8ce7-237536c3fb0e', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', '03a2535e-af0c-4bec-88cf-c860c135a8a5', 0.01),
  ('82a482aa-214c-42ed-b912-3a3fdcf704b1', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '2ab472b3-beb3-4528-989b-2f062eb95aea', 0.02),
  ('5dd95981-897d-46dd-afc4-3bd8f42bec8b', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', 'bdc70bbe-1658-479b-b3a7-8b30fee2cfca', 0.02),
  ('d2f53e47-5d64-4628-a78f-1fd1c3d7e19a', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', 'd490fb26-7707-4ff2-add5-26a602ab9817', 0.007),
  ('5ba3a606-b515-483c-b988-7395efa3be08', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '06c849f3-d4b1-4d2c-9a17-7c44885a1bc3', 0.006),
  ('d8c0625f-b5b8-41ac-99f8-2f6ff16bf945', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', 'ce5ff49a-3e41-4667-ac50-ffe89dae56cc', 0.015),
  ('3ab0b6f2-b28e-4f8f-8c71-20eff0b80d37', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 0.008),
  ('dcc5bd0c-9ee6-46bd-8f74-d4c695fcc4eb', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '2a4433fe-eec7-4757-b5b9-04f1fcf916dd', 0.0008),
  ('b1137de4-a86f-408e-8755-ca846990d1e8', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '0099ae59-e775-46c3-aeba-8c339aac84a1', 0.05),
  ('a46490ce-6c41-4bd8-8f31-a4fcb83c78d9', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '5acac46c-cb63-4838-af71-1d5d0f160628', 0.05),
  ('6cc56c73-8028-4d2f-85a1-a6a1e7edcaf6', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', '47493f7d-b5af-4c3e-9b65-3e99ce9da477', 0.008),
  ('cb3201b2-690e-4eb4-a0d1-58adf5c023e3', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', '78cebe42-0dfd-406f-a2d3-dbe60dd1198e', 0.0625),
  ('6ea82beb-34ea-4937-9ff2-d6006381f973', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', 'bc250e18-c06f-453d-8a26-4c09260f3535', 0.0625),
  ('c5c6c57f-e35a-47b1-8cd6-23286e163bd1', '41958623-37cc-40ad-89f8-d4f7f47eeb00', '9ac2661d-551c-4d1b-ae01-694785b84a2d', 0.2),
  ('e4d55fc3-0e41-470b-b5f9-0088720e11d4', '41958623-37cc-40ad-89f8-d4f7f47eeb00', 'b1dda7cb-c996-4e12-aeb7-4dfd23d21aef', 0.004)
on conflict do nothing;

insert into public.opcoes_rapidas (id, tipo, texto, ordem, ativo) values
  ('ce71bbff-7679-4c33-ab87-19147424f014', 'estrutura', 'Lâmpada queimada', 1, true),
  ('4aa02945-4864-4929-b299-f7f0a751a61e', 'estrutura', 'Vazamento de água', 2, true),
  ('2d2e5fbc-2a6e-4630-a3ea-b79c55a35f03', 'estrutura', 'Pia entupida', 3, true),
  ('00303342-5309-4496-a7a6-09e078d9712d', 'estrutura', 'Cheiro de gás', 4, true),
  ('e9da617a-9251-4a47-86e9-7f7a0776f166', 'estrutura', 'Tomada sem energia / dando choque', 5, true),
  ('ddd18199-1b24-43ac-a9b0-995e803c6a35', 'estrutura', 'Ralo entupido', 6, true),
  ('9458aeb3-0b50-447e-9675-d7a96580a853', 'estrutura', 'Porta ou fechadura quebrada', 7, true),
  ('b0b2face-52e4-4893-af0f-9a60f70e8aad', 'estrutura', 'Goteira', 8, true),
  ('9e074b10-4c5d-4bc5-963b-41951792f2fe', 'estrutura', 'Azulejo ou piso quebrado', 9, true),
  ('cc104f58-61da-427f-99b8-1ef3f85d6809', 'limpeza', 'Barata', 1, true),
  ('455707be-80d4-4c79-a4bb-9cdf2091830f', 'limpeza', 'Rato ou sinal de rato', 2, true),
  ('dbc70f56-cae1-4081-bc4e-4a62105d7efa', 'limpeza', 'Formigas', 3, true),
  ('2e692e91-2212-49b5-8650-91fb3e2eb1bb', 'limpeza', 'Moscas', 4, true),
  ('f19f9578-8085-409e-8d8c-073cb6f5d327', 'limpeza', 'Lixo acumulado', 5, true),
  ('a8146d56-29af-4aa8-8b1a-5b01eb080528', 'limpeza', 'Ralo com mau cheiro', 6, true),
  ('df30ed9f-9b77-4750-ba61-cb4647ae3f57', 'limpeza', 'Falta produto de limpeza', 7, true),
  ('22de4206-535c-4739-99f8-bec1938014bd', 'limpeza', 'Câmara fria suja', 8, true),
  ('1107025d-3ab0-4178-a8e8-f7d68615073d', 'acidente', 'Queimadura', 1, true),
  ('020877c4-c141-4d19-a24a-6148c87b5158', 'acidente', 'Corte', 2, true),
  ('9bf08bcf-60ec-4ec7-af4b-d7f44dcdd04c', 'acidente', 'Queda / escorregão', 3, true),
  ('90d5ca8f-6105-4676-999d-7ec8e202895f', 'acidente', 'Choque elétrico', 4, true),
  ('51efe143-99da-450f-b42c-29e818cc99fd', 'acidente', 'Quase-acidente (ninguém se machucou)', 5, true),
  ('d35c73b8-005c-4274-aed0-dd6da08f4727', 'acidente', 'Produto no olho', 6, true),
  ('d217358a-ac05-45bf-9e36-1eae842bc920', 'equip_falta', 'Termômetro', 1, true),
  ('3777be74-2b50-47ee-be48-3b884a2101e9', 'equip_falta', 'Balança', 2, true),
  ('366cd794-ef60-4376-bfcf-8e635cdd6997', 'equip_falta', 'Panela grande', 3, true),
  ('984b635c-e3da-4652-ba93-05c44994bdb8', 'equip_falta', 'Assadeira', 4, true),
  ('4f09deef-f5d0-4de1-8878-d8b648603a31', 'equip_falta', 'Escumadeira', 5, true),
  ('fbc47dff-a189-47eb-b1ab-1b46190ec758', 'outro', 'Falta de pessoal', 1, true),
  ('dcc223ea-5aeb-4c1a-984d-140bb3d48142', 'outro', 'Pedido do cliente', 2, true),
  ('83ce76f0-757b-42d4-8cff-9e0dff79c904', 'outro', 'Atraso de fornecedor', 3, true),
  ('1ca33921-57a9-4a59-8a12-a44de6e947ab', 'outro', 'Falta de água', 4, true),
  ('e873d6df-a603-4c62-8219-9500aafe59cf', 'outro', 'Falta de luz', 5, true)
on conflict do nothing;

insert into public.festas (id, data, hora_inicio, hora_fim, cliente, aniversariante, idade, tema, salao, adultos, criancas, alergias, bolo, pedidos, observacoes, status) values
  ('72aeccf9-1e68-4c70-bb47-1f9223a04969', pg_temp.d(0), '13:00', '17:00', 'Juliana Martins', 'Valentina', '5 anos', 'Frozen', 'Salão Principal', 70, 40, 'Pedro (6 anos) não pode lactose — separar uma bandeja de salgados SEM QUEIJO e identificar.', 'Bolo de chocolate com morango, 3 kg, decorado Frozen (vem da confeitaria Doce Sonho às 11h).', 'Cantar parabéns às 16h30. Mesa dos avós perto da cozinha.', null, 'confirmada'),
  ('b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', pg_temp.d(0), '19:00', '23:00', 'Carla e Rodrigo Souza', 'Miguel', '7 anos', 'Minecraft', 'Salão Principal', 90, 35, '2 crianças com ALERGIA A AMENDOIM (nada de paçoca nem pé-de-moleque). 1 adulto celíaco — sem glúten.', 'Bolo de chocolate do buffet, 4 kg, topo Minecraft.', 'Cachorro-quente só depois das 21h.', 'Família pediu mais refrigerante zero.', 'confirmada'),
  ('fa774663-6125-4c51-a5f4-3612e2630cba', pg_temp.d(1), '12:00', '16:00', 'Fernanda Lopes', 'Helena', '1 ano', 'Safari', 'Salão Kids', 50, 25, null, 'Bolo de ninho com morango (cliente traz).', 'Papinha para 6 bebês (a mãe traz, só esquentar).', null, 'confirmada'),
  ('43bae1e0-3a3d-404f-bb79-648b2d797b7c', pg_temp.d(3), '18:00', '22:00', 'Marcos Pereira', 'Arthur', '10 anos', 'Futebol', 'Salão Principal', 60, 50, null, 'Bolo de chocolate do buffet, 3 kg, campo de futebol.', null, null, 'confirmada'),
  ('9cbc2081-6e9a-47fc-b321-71a18909eeb5', pg_temp.d(-1), '15:00', '19:00', 'Patrícia Gomes', 'Laura', '6 anos', 'Unicórnio', 'Salão Principal', 60, 45, null, 'Bolo do buffet.', null, null, 'realizada'),
  ('2aa7bca0-eda4-493d-b2e0-a38443e78e93', pg_temp.d(-8), '14:00', '18:00', 'Renata Alves', 'Sofia', '4 anos', 'Patrulha Canina', 'Salão Kids', 55, 40, null, 'Bolo do buffet.', null, null, 'realizada')
on conflict do nothing;

insert into public.festa_cardapio (id, festa_id, receita_id, porcoes_ajuste) values
  ('2257cd2c-6323-4995-9516-b72a55116f95', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('888dfc5f-1ccf-4416-b34a-87a4214e8193', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('03366ea5-ec2f-445f-a667-5341b28f8568', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', null),
  ('fbeb1b65-4965-4813-a938-f18158a6d205', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('cb7837cb-7f39-47b5-9995-0ed0f08e5aae', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', null),
  ('f7c054f9-2fb4-4d36-ad72-edb5acc262d7', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null),
  ('06d17f53-f85f-48ed-974d-095f97bb0b13', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('083247c1-a600-4eef-8910-63f17be5ccc2', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('c28d3c8a-4ec5-42f4-8aa0-41b073583e7b', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('9ee76493-4bda-400a-8043-02dcc5fd2c19', '72aeccf9-1e68-4c70-bb47-1f9223a04969', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('343a5007-b5a4-4748-ba15-41e3d6fde61f', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('1d57b0da-2f11-43a3-9cc4-b9df0f3e4f37', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('66b77fa5-80d3-4fde-95cc-e73a457eac4d', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', null),
  ('7f15df8f-8429-4582-91aa-d199a9170467', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('7b43895e-a4ef-413b-adf4-0a4ebe8baecc', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', null),
  ('3877224c-d3de-49b5-af91-73817bedd550', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null),
  ('98a64f40-cebb-4fba-8a27-05464e4bd2ce', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('b16ead6e-d3dc-490f-bddd-cf95e19fd780', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('68b2933a-1d4d-4276-9847-0febca686e27', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('73617816-b0d6-43f9-b81c-fdc02c0a7a12', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('f7c17f08-4efd-4108-9e64-65517f3e5477', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', null),
  ('95eca880-f259-4956-ba53-579da60ab8a0', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', null),
  ('f65c7db7-4774-4a2a-88e5-5dff3eefdbdb', 'fa774663-6125-4c51-a5f4-3612e2630cba', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('7146b536-1998-458f-ba49-1bdeb8e88822', 'fa774663-6125-4c51-a5f4-3612e2630cba', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('1e81906d-b03c-4432-9a6d-f6784197d2da', 'fa774663-6125-4c51-a5f4-3612e2630cba', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('8e39c33f-e5bc-4d60-8c3f-e96e2c63645f', 'fa774663-6125-4c51-a5f4-3612e2630cba', '24c7e015-51fb-4c2d-b26e-96823e85d8b3', null),
  ('8e0332de-0bb8-4f88-bff4-93a91d94d18b', 'fa774663-6125-4c51-a5f4-3612e2630cba', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('012f1362-9cea-42bc-9c3c-89e79e72755d', 'fa774663-6125-4c51-a5f4-3612e2630cba', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('adfa6979-ed81-4a01-a670-f2dcb3ce7b09', 'fa774663-6125-4c51-a5f4-3612e2630cba', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('9dece088-feb3-48b7-a82a-eb484c413bd9', 'fa774663-6125-4c51-a5f4-3612e2630cba', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('05fbf8f4-4b56-4489-8465-a31bcde73da0', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('a5040de7-8932-4481-9492-597836b96773', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('3b14618f-6cc3-4b68-b795-771f8af3790e', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', null),
  ('876787c7-3daa-4693-873a-ebc4adae09c9', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('c7518880-7fe4-40bd-84f8-3b885d7fb947', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', null),
  ('7170ef3a-dca8-41da-a944-4482c553d202', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null),
  ('8cb20790-c9f5-4938-bcf5-fb4421ce3f9d', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('4ad9508f-22eb-44c9-9b17-4fdaee55b2e4', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('c973ec74-deae-49a3-9df2-8e73a1caf985', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('cea12d59-2784-4e8e-b751-b3e02be8517f', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('c75333fa-422d-4e47-9437-b0642e9ac98f', '43bae1e0-3a3d-404f-bb79-648b2d797b7c', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', null),
  ('3c63e4f8-733a-4b22-b462-34c921005a11', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('70286ce2-9a44-4bc1-8568-caf481921d08', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('84f64d39-7047-4e49-81ee-65184b9846ad', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', null),
  ('5c974b48-afbe-477e-bdb9-a74cf2adbca7', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('9aebe866-b7f0-470f-bc0f-382b2a5514ce', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', null),
  ('4849bb3a-3d70-428b-80fa-9220d2438fd9', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null),
  ('ddd72c3b-da35-4936-9920-cfdcfc11e884', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('ff3c6ab2-0b53-470b-bf90-0788e862332e', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('6afc6ba5-8473-4f8e-8e8e-6868c5e43e3b', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('d64244d5-71a8-4265-8028-952b9dd78a0a', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('6e08e66f-eea5-41ff-8fcd-e8f466c5f930', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', null),
  ('8c9eca08-01e8-4a95-b72e-3f41b837d09e', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null),
  ('8a71f038-0941-4988-ba95-26d3ab9c0d43', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null),
  ('a8ab19af-4635-4878-8f51-cc03e8c75a20', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '436ba6f5-c8de-4ea5-a088-aeb06ee77e28', null),
  ('abffd683-129c-483a-94ea-2e73c7552022', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '3292ad9d-d973-4f1d-b071-6861b5ca375d', null),
  ('b77bba7b-c5b9-40c0-9fab-3ddfdbc881cc', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', 'f71bea47-4f36-4ecd-89ad-a65bb39c455b', null),
  ('a6da2b5a-aa92-4a03-af21-a252e1a106e0', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null),
  ('73b9c1c1-cdbb-49db-9e20-e7ed3f9e02aa', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null),
  ('f2e52b5e-1aee-416b-b763-8bc064a2d44a', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '3aac02c2-c75f-45c1-9d18-89d6fa85f96e', null),
  ('90a06a6a-e5d0-4bf1-a760-d9bba284e4f4', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '1312e33d-4d4e-44e5-8ab4-a9986f2478b9', null),
  ('30f9bff1-2826-4fec-87cf-f19967e3721c', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '41958623-37cc-40ad-89f8-d4f7f47eeb00', null),
  ('877419d8-225c-4b1a-b71b-9b8a50c8eb89', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', '7bf2af99-4907-4bef-933a-5d5bfbda85c0', null)
on conflict do nothing;

insert into public.festa_cronograma (id, festa_id, tarefa, inicio, responsavel_id, feito_em, feito_por) values
  ('ee9d944e-a4aa-4e73-ae3c-275472e4d896', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Fazer a massa da coxinha e do risole', pg_temp.ts(0,'08:30'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'09:10'), '31c084a3-7cf8-49d0-99f0-8402312e71ad'),
  ('58412366-b4b8-4de7-a1e0-206b9a0abe40', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Enrolar e empanar coxinhas e bolinhas', pg_temp.ts(0,'09:30'), 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'10:10'), 'adabccfc-1620-45e8-84c1-9b2df9e80164'),
  ('4b4a1564-30a9-4246-8f27-2b00866bea22', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Enrolar brigadeiros e beijinhos', pg_temp.ts(0,'10:00'), '16b81cfd-150e-47f7-bd73-2a08357e1540', null, null),
  ('415994a6-33d2-4008-8e75-49fc3ed22cbc', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Receber o bolo da confeitaria Doce Sonho', pg_temp.ts(0,'11:00'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, null),
  ('89f5cf22-87ce-47c0-8a14-5e8e27ed5d77', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Montar as mini pizzas', pg_temp.ts(0,'11:30'), 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', null, null),
  ('cc731a02-1198-4044-a988-47af48b9096c', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Ligar estufa e banho-maria', pg_temp.ts(0,'12:00'), 'eef049b2-8165-4556-9247-f767d623496c', null, null),
  ('fc952936-2d15-472d-b28a-d9ce7d8eec22', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Começar a fritar os salgados', pg_temp.ts(0,'12:30'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', null, null),
  ('246f2177-d765-4929-b29c-0e3fc505365d', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Separar bandeja SEM QUEIJO para o Pedro (sem lactose)', pg_temp.ts(0,'12:45'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, null),
  ('5c7b30dd-d291-4c06-b060-d75b61b737bd', '72aeccf9-1e68-4c70-bb47-1f9223a04969', 'Servir o bolo', pg_temp.ts(0,'16:30'), '97984266-cc0f-4cbb-a109-f65b017d0993', null, null),
  ('a9102844-63fa-4974-b912-24710d81c9a8', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Massa e recheio dos salgados da noite', pg_temp.ts(0,'14:00'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', null, null),
  ('9f876394-8330-47f0-8382-602028ddd591', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Separar comida SEM GLÚTEN e longe de amendoim (etiquetar)', pg_temp.ts(0,'16:00'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, null),
  ('06087eb7-1bdf-4aa3-8819-0d132a8ad995', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Fazer o penne ao sugo', pg_temp.ts(0,'17:30'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', null, null),
  ('2efe6d1b-cadf-4753-82b3-294096372f7a', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Ligar estufa e banho-maria', pg_temp.ts(0,'18:00'), 'eef049b2-8165-4556-9247-f767d623496c', null, null),
  ('0bef864c-b798-4a97-9123-c0f0fcea137d', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Começar a fritar', pg_temp.ts(0,'18:30'), 'adabccfc-1620-45e8-84c1-9b2df9e80164', null, null),
  ('62014e62-61d9-4f7d-b9bc-955a668ac983', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', 'Montar os cachorros-quentes', pg_temp.ts(0,'21:00'), 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', null, null),
  ('f52c4312-41e1-4923-9d38-338b95675eee', 'fa774663-6125-4c51-a5f4-3612e2630cba', 'Descongelar frango para a festa de amanhã', pg_temp.ts(0,'16:00'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, null),
  ('a7ae05c1-ac6e-411d-9d22-b4f63c930759', 'fa774663-6125-4c51-a5f4-3612e2630cba', 'Massa dos salgados', pg_temp.ts(1,'08:00'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', null, null),
  ('05d7b4f2-c7dc-480b-a0bb-c1436e096f2a', 'fa774663-6125-4c51-a5f4-3612e2630cba', 'Brigadeiros e beijinhos', pg_temp.ts(1,'10:30'), '16b81cfd-150e-47f7-bd73-2a08357e1540', null, null),
  ('d5f099be-339e-4d2b-95f1-2fbe9f2e8883', 'fa774663-6125-4c51-a5f4-3612e2630cba', 'Ligar estufa e banho-maria', pg_temp.ts(1,'11:00'), 'eef049b2-8165-4556-9247-f767d623496c', null, null)
on conflict do nothing;

insert into public.turnos (id, funcionario_id, entrada, saida) values
  ('5a45ccfb-7ad2-4ddf-b997-fc801688fec5', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'07:30'), null),
  ('fc6df263-1700-47fb-860e-2f3397a2ef44', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'07:40'), null),
  ('efa0ac55-ed94-429d-9961-bcca5b546ef5', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'07:50'), null),
  ('0ca2310a-d4a7-4155-878f-061559556ed8', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'08:00'), null),
  ('988c51c8-81ef-48df-805a-f256f2d26513', 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', pg_temp.ts(0,'08:55'), null),
  ('e7477493-5540-43d3-92ec-56a16659ccfe', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'08:00'), pg_temp.ts(-1,'23:30')),
  ('6d6c8dac-7e4e-4728-ab2d-07067c119264', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'08:00'), pg_temp.ts(-1,'20:00')),
  ('ca5caffe-bf94-48f5-9a03-d01a9fa918e0', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'12:00'), pg_temp.ts(-1,'23:45')),
  ('174a21d6-08d4-415a-985b-e648fb7ff429', '97984266-cc0f-4cbb-a109-f65b017d0993', pg_temp.ts(-1,'14:00'), pg_temp.ts(-1,'23:45')),
  ('0a80280b-49e3-43e0-ac6d-2027eebf1c13', 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-1,'14:00'), pg_temp.ts(-1,'23:45'))
on conflict do nothing;

insert into public.ocorrencias (tipo, item, ingrediente_id, urgencia, status, observacao, festa_id, criado_por, criado_em, id, equipamento_id, assumido_por, assumido_em, utensilio_id, quantidade, resolvido_por, resolvido_em, solucao) values
  ('ingrediente', 'Leite condensado 395 g', '0099ae59-e775-46c3-aeba-8c339aac84a1', 'hoje', 'aberta', 'Só tem 18 latas. A festa da noite vai precisar de mais.', 'b3fc541e-73bc-4b3a-a6b3-d76963b7a3a7', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:40'), '57860bfd-15e4-4c5d-bbe1-a88bb1d02991', null, null, null, null, null, null, null, null),
  ('equip_quebrado', 'Fritadeira elétrica 2', null, 'agora', 'andamento', 'Não esquenta. A luz acende mas o óleo fica frio.', null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'09:05'), '8c20427b-6388-4db4-89b7-a537c5f37c7a', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'09:12'), null, null, null, null, null),
  ('estrutura', 'Lâmpada queimada', null, 'pode_esperar', 'aberta', 'Em cima da pia de lavar louça.', null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'07:55'), '68be65a0-035d-4cd7-9755-7ac8537919d3', null, null, null, null, null, null, null, null),
  ('limpeza', 'Barata', null, 'hoje', 'aberta', 'Vi duas baratas no ralo perto da câmara fria.', null, 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', pg_temp.ts(0,'09:20'), '549c2ad4-f144-403f-bbb2-6e07c9e0603c', null, null, null, null, null, null, null, null),
  ('utensilio', 'Copo americano', null, 'pode_esperar', 'resolvida', null, '9cbc2081-6e9a-47fc-b321-71a18909eeb5', '97984266-cc0f-4cbb-a109-f65b017d0993', pg_temp.ts(-1,'19:40'), '50286391-8887-41a0-bdab-c9886c961d88', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'21:00'), 'f93d752d-99ee-402b-a0da-7a5fad765887', 6, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'21:00'), 'Anotado como perda'),
  ('acidente', 'Queimadura', null, 'agora', 'resolvida', 'Zefa encostou o braço na assadeira quente. Passamos água corrente por 10 minutos.', null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'14:10'), 'b12e15fa-039e-4ee0-9742-80968a85a408', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'14:12'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'14:25'), 'Primeiros socorros feitos'),
  ('ingrediente', 'Gelo (saco 5 kg)', 'b1dda7cb-c996-4e12-aeb7-4dfd23d21aef', 'agora', 'resolvida', null, '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'17:30'), '6396b570-039f-40b2-8bdd-dbe82d29a7f0', null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-1,'17:35'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-1,'18:05'), 'Comprado / chegou'),
  ('equip_quebrado', 'Fritadeira elétrica 2', null, 'agora', 'resolvida', null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-17,'09:05'), '209e971e-baf3-44bf-8c12-015548364263', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-17,'10:05'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-17,'10:05'), 'Técnico consertou'),
  ('equip_quebrado', 'Fritadeira elétrica 2', null, 'pode_esperar', 'resolvida', null, null, 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-20,'09:38'), 'cf4012c0-f5e0-4929-9da9-ba446afada55', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-20,'11:38'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-20,'11:38'), 'Consertado aqui'),
  ('equip_quebrado', 'Fritadeira elétrica 2', null, 'pode_esperar', 'resolvida', null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-9,'14:32'), 'b203a7bc-cb15-4f75-960e-e3d309998337', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-9,'16:32'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-9,'16:32'), 'Técnico consertou'),
  ('equip_quebrado', 'Liquidificador industrial 6 L', null, 'agora', 'resolvida', null, null, 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-26,'14:33'), 'a2dfa088-2ed3-4879-a068-c5a49b980798', 'b557e40f-51ba-4edf-afea-0c840fad02b4', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-26,'16:33'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-26,'16:33'), 'Mandado para conserto'),
  ('equip_quebrado', 'Forno industrial a gás', null, 'agora', 'resolvida', null, null, 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-16,'18:55'), '4f4d3799-46fd-4391-9eb9-04842c78e0d3', 'dde27614-af71-4361-b99e-ad95baf9e731', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-16,'20:55'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-16,'20:55'), 'Técnico consertou'),
  ('equip_quebrado', 'Micro-ondas 30 L', null, 'hoje', 'resolvida', null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-18,'19:12'), 'dac037d3-fcda-488b-8772-f4eaf85a1101', 'f5664575-cd4a-4cb5-a11c-192b9ce507a6', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-18,'20:12'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-18,'20:12'), 'Consertado aqui'),
  ('equip_quebrado', 'Geladeira de bebidas', null, 'agora', 'resolvida', null, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-35,'16:42'), '5b2ae4c8-934b-4ef8-89e8-25928c221bf4', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-35,'18:42'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-35,'18:42'), 'Técnico consertou'),
  ('ingrediente', 'Leite condensado 395 g', '0099ae59-e775-46c3-aeba-8c339aac84a1', 'hoje', 'resolvida', null, null, '97984266-cc0f-4cbb-a109-f65b017d0993', pg_temp.ts(-20,'18:18'), 'eaebc57d-0d8c-4fed-88d7-f8e3fe30d95a', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-20,'19:18'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-20,'19:18'), 'Comprado / chegou'),
  ('ingrediente', 'Gelo (saco 5 kg)', 'b1dda7cb-c996-4e12-aeb7-4dfd23d21aef', 'hoje', 'resolvida', null, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-45,'13:50'), '9f1cf323-3472-4030-9d57-74521398e22c', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-45,'15:50'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-45,'15:50'), 'Comprado / chegou'),
  ('ingrediente', 'Farinha de rosca', '4d31397f-85c1-446e-b2fe-d693e4c63f2d', 'pode_esperar', 'resolvida', null, null, '97984266-cc0f-4cbb-a109-f65b017d0993', pg_temp.ts(-3,'09:56'), '0c61c780-ebe7-482b-9ae7-b885d47b2576', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-3,'11:56'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-3,'11:56'), 'Peguei do estoque'),
  ('ingrediente', 'Forminha nº 4 (pacote 100)', '03a2535e-af0c-4bec-88cf-c860c135a8a5', 'hoje', 'resolvida', null, null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-29,'19:39'), '13cfa204-5b89-4191-99c6-ffb631b6eff6', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-29,'22:39'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-29,'22:39'), 'Comprado / chegou'),
  ('ingrediente', 'Óleo de soja', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 'agora', 'resolvida', null, null, 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-35,'12:30'), '29aa8b8b-b874-4766-89c8-dbc1f9ccb0e4', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-35,'13:30'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-35,'13:30'), 'Comprado / chegou'),
  ('utensilio', 'Copo americano', null, 'pode_esperar', 'resolvida', null, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-18,'11:08'), '47b3f2c2-a7c1-4e7f-8fc8-31a93983260f', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-18,'12:08'), 'f93d752d-99ee-402b-a0da-7a5fad765887', 4, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-18,'12:08'), 'Anotado como perda'),
  ('utensilio', 'Taça de vidro', null, 'hoje', 'resolvida', null, null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-6,'11:44'), '8aeb2f87-a1e3-47f2-985f-c6a57b16b550', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'14:44'), '594f7b16-50c5-42cd-9688-7d8f31329899', 2, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'14:44'), 'Anotado como perda'),
  ('utensilio', 'Prato raso branco', null, 'agora', 'resolvida', null, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-7,'18:38'), '62ef4419-7e46-4a9d-8fa1-34f0cbe8f864', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'21:38'), '0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 3, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'21:38'), 'Anotado como perda'),
  ('estrutura', 'Pia entupida', null, 'hoje', 'resolvida', null, null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-54,'20:33'), 'a563f13f-d2f5-427b-9028-e94f88bd56df', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-54,'21:33'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-54,'21:33'), 'Desentupido'),
  ('estrutura', 'Vazamento de água', null, 'hoje', 'resolvida', null, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-30,'14:44'), '6c46cfff-35a7-4813-8d29-feb9ad13580c', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-30,'15:44'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-30,'15:44'), 'Chamado técnico'),
  ('estrutura', 'Lâmpada queimada', null, 'agora', 'resolvida', null, null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-18,'11:01'), 'bc55818e-ab7f-4402-8ce8-e5cbc387773e', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-18,'12:01'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-18,'12:01'), 'Lâmpada trocada'),
  ('limpeza', 'Formigas', null, 'hoje', 'resolvida', null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-37,'16:09'), 'a94f7e14-b8e3-4356-a453-1d549bf6c114', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-37,'17:09'), null, null, '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-37,'17:09'), 'Limpo'),
  ('limpeza', 'Barata', null, 'hoje', 'resolvida', null, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-23,'20:06'), 'd242077f-f87c-4484-8d05-6d4105a0bf5f', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-23,'21:06'), null, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-23,'21:06'), 'Dedetização feita'),
  ('equip_falta', 'Termômetro', null, 'agora', 'resolvida', null, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-22,'09:10'), 'ffd404ea-e248-4aec-abbf-6dc5964b5649', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-22,'11:10'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-22,'11:10'), 'Encontrado'),
  ('acidente', 'Corte', null, 'pode_esperar', 'resolvida', null, null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-54,'16:41'), '793b9bf9-a513-49b4-8a9f-f2ae63dc5b18', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-54,'17:41'), null, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-54,'17:41'), 'Primeiros socorros feitos')
on conflict do nothing;

insert into public.estoque_movimentos (id, ingrediente_id, tipo, quantidade, funcionario_id, criado_em) values
  ('9e1970c3-88bd-4be8-a385-802cf1b6c6e4', '2ab472b3-beb3-4528-989b-2f062eb95aea', 'entrada', 25, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'10:00')),
  ('51a5e804-133c-406b-987d-c1413203960e', '84ba8cdd-8511-4402-bcc9-f171687ff3bb', 'saida', 8, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:20')),
  ('7af6d15e-21dc-4418-94de-7dcd3ba23edd', '0099ae59-e775-46c3-aeba-8c339aac84a1', 'saida', 12, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(0,'08:35')),
  ('e00c993e-65ae-43fc-bc64-8bb5c9507990', 'd681643f-49de-462e-aca5-1d9c0fc69dbd', 'saida', 6, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'09:00')),
  ('bbfdc1ee-9557-4bda-9ca9-717675bfa2dc', '78cebe42-0dfd-406f-a2d3-dbe60dd1198e', 'entrada', 24, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'11:00')),
  ('ca390fa9-c511-4811-9f2f-8e9f36a20452', 'b1dda7cb-c996-4e12-aeb7-4dfd23d21aef', 'saida', 6, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'16:00'))
on conflict do nothing;

insert into public.validades (id, descricao, tipo, receita_id, ingrediente_id, quantidade, unidade, produzido_em, validade, local, status, criado_por, criado_em) values
  ('a40df8f2-ccb4-4386-9aba-c1fc1c098518', 'Massa de coxinha', 'preparo', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null, 4, 'kg', pg_temp.ts(-2,'15:00'), pg_temp.d(0), 'Geladeira 4 portas', 'ativo', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'15:00')),
  ('e9f46740-a035-4420-ac01-5a20e6bcd09e', 'Recheio de frango', 'preparo', 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null, 3, 'kg', pg_temp.ts(-1,'16:00'), pg_temp.d(1), 'Geladeira 4 portas', 'ativo', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'16:00')),
  ('3cd50ba7-2325-499f-b4a0-a7124e63c03b', 'Molho de tomate pronto', 'aberto', null, '472ccbba-0a6d-4c55-ae81-7081f3c6384d', 1.5, 'kg', pg_temp.ts(-5,'10:00'), pg_temp.d(-1), 'Geladeira 4 portas', 'ativo', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-5,'10:00')),
  ('a324c6c1-403b-494d-b349-81de1f9e0aa9', 'Brigadeiro enrolado', 'preparo', '3cf5ba48-4568-4878-952a-a28281f5e3c1', null, 300, 'un', pg_temp.ts(0,'08:00'), pg_temp.d(2), 'Câmara fria', 'ativo', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(0,'08:00')),
  ('36e7b028-9833-4e44-8d3f-7a1474325ce2', 'Creme de leite 200 g', 'aberto', null, '5acac46c-cb63-4838-af71-1d5d0f160628', 2, 'un', pg_temp.ts(0,'07:45'), pg_temp.d(1), 'Geladeira 4 portas', 'ativo', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(0,'07:45')),
  ('dc980072-1157-4d2d-8913-c1c2a543def8', 'Carne moída descongelada', 'descongelado', null, 'b0b77c2e-2f3c-47f0-b933-6fcd1b44d9ab', 2, 'kg', pg_temp.ts(-1,'18:00'), pg_temp.d(1), 'Câmara fria', 'ativo', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'18:00')),
  ('db093e6b-61f8-4eec-bda5-6b0b57645e4e', 'Requeijão cremoso 1,5 kg', 'aberto', null, '51909bf1-61ae-450f-9a0d-ca024448216f', 1, 'un', pg_temp.ts(-3,'09:00'), pg_temp.d(4), 'Geladeira 4 portas', 'ativo', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-3,'09:00')),
  ('e05cb326-5717-43bd-98a8-95cad031e038', 'Calda de chocolate', 'preparo', null, null, 1, 'kg', pg_temp.ts(-1,'14:00'), pg_temp.d(5), 'Câmara fria', 'ativo', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-1,'14:00'))
on conflict do nothing;

insert into public.descartes (id, item, motivo, quantidade, unidade, custo_estimado, receita_id, ingrediente_id, funcionario_id, criado_em) values
  ('76991e67-c759-4309-93cb-1e24f8f97ec9', 'Coxinha de frango (sobra)', 'sobra_festa', 40, 'un', 32, 'e42905a1-4bed-494d-b061-7b7d1541cbbb', null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-1,'22:00')),
  ('a95b78ba-6b34-4cd8-9e6e-b6d925636e1f', 'Molho de tomate pronto', 'vencido', 1.5, 'kg', 14.85, null, '472ccbba-0a6d-4c55-ae81-7081f3c6384d', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'22:00')),
  ('ebd65ab6-7a1b-4b8c-9b49-50acc818fb9c', 'Leite integral', 'estragou', 3, 'L', 15.6, null, 'ce5ff49a-3e41-4667-ac50-ffe89dae56cc', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-6,'22:00')),
  ('c6212bf8-5aa4-47d6-9f6a-ca533e05068f', 'Mini pizza', 'queimou', 12, 'un', 9, '3292ad9d-d973-4f1d-b071-6861b5ca375d', null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-9,'22:00')),
  ('072b3462-788f-406f-9062-7a526da6a0c9', 'Tomate', 'estragou', 2, 'kg', 15.8, null, '2b91a712-16d0-4b1b-9cb7-0e6aa18dd2af', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-11,'22:00')),
  ('fdbda9f2-c1d8-40f3-bd58-0bdbef621efe', 'Brigadeiro', 'caiu_contaminou', 30, 'un', 12, '3cf5ba48-4568-4878-952a-a28281f5e3c1', null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-12,'22:00')),
  ('52ff26fe-5b2d-4aef-bfe3-5542330b0df1', 'Penne ao sugo (sobra)', 'sobra_festa', 4, 'kg', 28, '24c7e015-51fb-4c2d-b26e-96823e85d8b3', null, '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-8,'22:00')),
  ('c25d4a31-bbde-4e24-9081-21f6e3c6d607', 'Presunto', 'vencido', 0.8, 'kg', 23.92, null, '4571463c-e835-4846-9233-37104e737a7c', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-15,'22:00')),
  ('0527f0a5-52ea-4d15-9a00-0c4217f767a2', 'Batata frita (sobra)', 'sobra_festa', 3, 'kg', 20, 'bbc80c09-5aed-4b5f-a81f-2a44601d1fd0', null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-8,'22:00')),
  ('900f5a9e-6b45-4dba-bbef-8d2fd01b868c', 'Creme de leite 200 g', 'vencido', 4, 'un', 12.8, null, '5acac46c-cb63-4838-af71-1d5d0f160628', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-20,'22:00')),
  ('71430891-4168-4762-ab2d-e9575da17d09', 'Bolinha de queijo', 'queimou', 25, 'un', 15, '84d8cad0-c8ce-41dc-82fd-673f3b4ce101', null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-22,'22:00')),
  ('775eb26e-250e-4ae1-9c09-cfb3b8c11d62', 'Suco de laranja integral', 'estragou', 2, 'L', 19.8, null, '9ac2661d-551c-4d1b-ae01-694785b84a2d', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(-26,'22:00'))
on conflict do nothing;

insert into public.temperatura_horarios (id, nome, hora, tolerancia_min, ativo) values
  ('ca4289f8-7575-49ce-8d03-784e0392ea8a', 'Abertura', '08:00', 60, true),
  ('bb1abae6-3cef-430e-a5cd-a54a36ca3b94', 'Tarde', '14:00', 60, true),
  ('7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', 'Fechamento', '22:00', 60, true)
on conflict do nothing;

insert into public.temperaturas (id, equipamento_id, horario_id, data_ref, valor, fora_faixa, acao_corretiva, funcionario_id, registrado_em) values
  ('8daf9178-bdd9-48d2-967d-739a14a28562', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-14), 3.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-14,'08:43')),
  ('a0bea976-dad2-427e-8f70-f462a6af3361', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-14), 1.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-14,'08:42')),
  ('eab17446-3a2f-44ec-a078-b6adc9d8ecdd', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-14), -23.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-14,'08:42')),
  ('70fafc92-5bb4-4d57-85d5-04e3dd1dfe95', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-14), -22.8, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-14,'08:12')),
  ('0986f5d7-b97f-45db-94be-2d205db6e803', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-14), 2.5, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-14,'08:07')),
  ('58f94be9-8b6c-4792-9ba0-d1e451c88f95', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-14), 3.1, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-14,'14:21')),
  ('e45426b7-2ab5-4548-ac30-1263b2dbdf46', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-14), 2.6, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-14,'14:28')),
  ('088383f1-df8c-43aa-9692-d0c7382a50b3', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-14), -19.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-14,'14:35')),
  ('329b03ff-edab-4c50-b4b1-083de1470802', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-14), -20.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-14,'14:19')),
  ('cd556812-aa94-444c-b116-36858cde48e8', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-14), 1.8, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-14,'14:35')),
  ('77d61426-b965-4ea8-bfb1-c1dac0ff04b4', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-14), 3.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-14,'22:38')),
  ('c1efb368-bd9a-4742-a8e4-3940182c1d36', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-14), 2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-14,'22:39')),
  ('5dbb3794-648a-42c8-9127-1b3112a9b567', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-14), -20.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-14,'22:30')),
  ('6e26dffd-3c5a-48e7-af02-5fe197ad041d', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-14), -21, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-14,'22:25')),
  ('07bea622-39a2-4bbe-bb03-3b8190eaf705', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-14), 2.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-14,'22:22')),
  ('b62c9bc1-9385-4aae-aa59-c7f4bb160666', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-13), 3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'08:31')),
  ('93c8c31b-85c4-4752-887e-328c561b63c4', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-13), 2.4, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'08:17')),
  ('162b194b-d73d-4ed8-aa16-97bea1a48809', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-13), -20, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-13,'08:38')),
  ('c0466c42-a222-42e7-8a28-da0d235b1f6b', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-13), -20.3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'08:35')),
  ('f49912a5-e695-4bc8-b2e7-31a43cd673ba', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-13), 1.7, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-13,'08:06')),
  ('21853e3b-2cfe-4f08-ac9c-66be96d322f2', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-13), 3.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-13,'14:14')),
  ('d9c02601-150b-4773-bb0c-e2994c13a934', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-13), 1.8, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-13,'14:10')),
  ('e5d82bdb-0e0b-4fd1-936f-022167b78497', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-13), -21.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-13,'14:32')),
  ('d30e9c41-5dd3-4bf4-a776-0302feaeeb3e', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-13), -21.8, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'14:05')),
  ('5b8a5737-0a46-4ae0-b078-67c76c4de305', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-13), 2.3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'14:18')),
  ('bd283b05-d81d-4bda-a9c7-e6acc1f81eaa', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-13), 1.5, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-13,'22:41')),
  ('9d7c07fa-fc82-465d-8e95-2e00d40a5e8d', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-13), 2.7, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-13,'22:43')),
  ('e3429e8b-1f9d-4909-a3d2-ada1408af947', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-13), -22.3, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-13,'22:22')),
  ('73d0a25a-75c8-4e0d-878b-750bf128781b', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-13), -21.8, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-13,'22:05')),
  ('e829c24e-4e46-47a3-b236-969bc9231813', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-13), 2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-13,'22:09')),
  ('cd35654a-80fa-41d9-b581-5be7b68fac06', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-12), 1.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'08:18')),
  ('77fee9f7-813c-42a9-8dc4-1a42764e4f75', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-12), 3.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'08:35')),
  ('7c95083e-2475-4370-9b21-d10ef3450639', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-12), -22.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-12,'08:28')),
  ('63a1a085-be20-4768-aad6-aa37d44b4e2c', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-12), -23.2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-12,'08:28')),
  ('a37b0fdb-ed98-499f-93eb-37c3a84e11b3', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-12), 1.1, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-12,'08:05')),
  ('56e26a76-e702-4cf7-ba9f-cddb5a014890', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-12), 3.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-12,'14:23')),
  ('f94fe1e8-e9a5-458f-bda8-5bf3ac6052a6', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-12), 4.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'14:22')),
  ('534ecb39-38f3-4aa0-8690-5515f226be3b', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-12), -20.5, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-12,'14:09')),
  ('0fe30aef-be5d-4512-9b1b-0dfa976a966a', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-12), -19.9, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-12,'14:29')),
  ('7d5b7f87-80aa-49ba-9369-4eff5864b14b', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-12), 1.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-12,'14:06')),
  ('2c37909e-d4fb-4e57-b408-db8620641d61', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-12), 1.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-12,'22:20')),
  ('8746fbdb-fe60-476e-a393-ba8ebdbb652d', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-12), 3.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'22:07')),
  ('f734fec2-0fd8-4d8e-b3ef-d7238652dac0', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-12), -21.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-12,'22:37')),
  ('27f9a52d-f1a6-4011-9454-ac52f1aec122', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-12), -20.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'22:08')),
  ('8053d498-9248-4875-a20e-c8cad33c6769', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-12), 2.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-12,'22:26')),
  ('4a84625c-ae13-45dd-a596-7523dbc3a098', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-11), 2.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-11,'08:14')),
  ('c97e482b-579c-416e-84f5-5ceedb647334', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-11), 5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-11,'08:15')),
  ('b6c5ffcd-a1dd-4956-b40c-ed438201f979', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-11), -21.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-11,'08:28')),
  ('a0efedfc-fb70-47ec-a62d-45a18b1c6090', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-11), -22.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-11,'08:17')),
  ('5b598495-9234-4d51-b858-9bceaede22c1', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-11), 1.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-11,'08:27')),
  ('597977e3-4442-43e2-a289-79b6b85a1539', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-11), 3.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-11,'14:22')),
  ('6e4c9a55-88c5-41a0-b354-ddb5906f71ec', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-11), 2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-11,'14:32')),
  ('df1accbc-fa7c-4e8d-8a82-138c52883758', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-11), -21.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-11,'14:27')),
  ('c460ffe7-94f4-4b60-ad63-9089a5f10a0a', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-11), -20.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-11,'14:19')),
  ('c1dfc666-5c3e-4dd3-9da8-59ec771770fd', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-11), 2.8, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-11,'14:29')),
  ('2d01b48a-dcbd-4bed-9ed1-35df2f0e557f', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-11), 3.7, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-11,'22:44')),
  ('9f4de31a-e016-4275-b929-6a2d1c5dbdd5', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-11), 4.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-11,'22:18')),
  ('63aa1481-e0f5-4390-a479-9a96468b0a2f', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-11), -22.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-11,'22:24')),
  ('a74e790b-dc30-48a0-8bab-7c0f324af69c', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-11), -20, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-11,'22:25')),
  ('e394eff9-9a15-4ce1-9857-043777741092', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-11), 2.4, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-11,'22:09')),
  ('f9af51b5-6b67-4371-a7b8-1bf7703243e6', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-10), 3.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'08:30')),
  ('c466a735-5125-4504-8ce3-cc7ea0796f88', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-10), 3.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-10,'08:21')),
  ('20745c6d-3a47-4227-afba-975a6ff83422', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-10), -14, true, 'Chamei a manutenção', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'08:25')),
  ('47dc1027-f324-44e9-a1ff-59ac5721a306', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-10), -20.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-10,'08:16')),
  ('ec210c63-28d5-4815-a802-41cccea4937b', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-10), 1.7, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-10,'08:28')),
  ('60cbd658-48ed-4f42-a6b9-f38aa2c3bc4e', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-10), 2.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'14:30')),
  ('88896ffd-6588-4b26-8d74-2882789d2da5', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-10), 2.3, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-10,'14:37')),
  ('a07f782a-947f-4285-a9ae-1da780036342', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-10), -20.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'14:19')),
  ('a1a376f7-b758-4cfa-a01f-d48404fd7b53', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-10), -20.3, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-10,'14:11')),
  ('7104572f-33a9-406a-a2ba-ef26f3287ccf', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-10), 1.7, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'14:18')),
  ('7ba4a1d0-5d2b-4a36-a413-c0347a2624c8', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-10), 3.6, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'22:39')),
  ('ca8da705-cfdc-4fd2-886f-2beac604f034', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-10), 3.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-10,'22:05')),
  ('4374bd9d-50f1-4e8b-9078-97260ece7b75', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-10), -20.4, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'22:43')),
  ('352fe6f6-f44e-4ab5-aaca-c7007ff44c9b', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-10), -21.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-10,'22:25')),
  ('948023fb-1537-449a-8353-b93b0c4769a3', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-10), 1.6, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-10,'22:07')),
  ('6e4e4ce6-626d-4f07-ac94-d2c2cb37208a', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-9), 2.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'08:10')),
  ('055740c3-3d70-4437-9be1-826dd9d91b40', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-9), 2.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-9,'08:10')),
  ('b5d53538-fa65-4c1b-adbe-daeba3786786', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-9), -20.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-9,'08:40')),
  ('b76e3ee5-e3bb-4094-b162-1d351aabf1f4', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-9), -19.8, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'08:33')),
  ('e62c085b-0aa9-4380-af1c-0f35d26b1838', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-9), 1.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'08:32')),
  ('8f6a3cdd-c6aa-4aa6-b74f-9b55fd5b7bcd', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-9), 3.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'14:44')),
  ('ac625088-ac3b-4b28-91ed-85ede4e72b24', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-9), 2.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-9,'14:20')),
  ('21bb45ed-eb5f-4887-b543-a5bf20ab5ca9', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-9), -22.4, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-9,'14:29')),
  ('f1ba68c8-6f8d-4e56-8574-873146d092f8', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-9), -19.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-9,'14:31')),
  ('a0c524c8-f1aa-47fe-bdce-6b2d2302876b', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-9), 2.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-9,'14:11')),
  ('37e77f8a-a089-4e8c-bef1-165534b77e05', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-9), 2.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-9,'22:36')),
  ('1004f020-a203-48f3-b93b-addf96152c01', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-9), 1.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'22:06')),
  ('f514b66f-faa5-4fdc-ba3e-8f0c76ecf797', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-9), -20.5, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-9,'22:05')),
  ('4204b09d-281a-4088-992d-0725ed047e68', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-9), -19.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-9,'22:25')),
  ('d343e989-c348-4283-ab37-3152c9a7d887', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-9), 2.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-9,'22:31')),
  ('5f16a7b2-e5d7-496d-90f4-3c23a16c899a', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-8), 3.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'08:20')),
  ('16c71f28-7fd1-4490-b3b8-402939a88129', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-8), 5.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-8,'08:14')),
  ('7e229363-cc7d-4e49-b03c-ec7cdd2cbffa', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-8), -22, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-8,'08:14')),
  ('addac02c-7cbd-4ea8-bacb-01ecbfede33f', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-8), -22.9, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-8,'08:36')),
  ('ebb338f8-ff4b-4a8a-a4e1-e7c7011ca2dc', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-8), 1.6, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-8,'08:29')),
  ('35ab461e-dee5-428a-bcdb-7dc6432e3cf0', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), 2.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-8,'14:28')),
  ('19275131-ade6-43d1-8db3-5601f61ef81a', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), 3.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-8,'14:44')),
  ('dd248887-8ef4-4e55-a1b0-9ebd178ec4b8', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), -21.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'14:37')),
  ('ed9c67c1-cee9-4b06-a239-fc2f7d42f028', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), -21.3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-8,'14:40')),
  ('216c94f3-3e11-4f3b-88d9-0d3a7afe6dc7', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), 1.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'14:34')),
  ('3f56c8ff-77e8-410e-a930-6c73c77b90cd', 'd1191dec-8970-4678-90e6-3436b4f9de97', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), 70.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'14:13')),
  ('af2adf45-9bba-4aa0-bfe9-be38829881d2', '09356c7e-e2cd-46a9-9b6e-d1a49a6f2fd8', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-8), 77.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-8,'14:24')),
  ('02765e3a-115f-4762-99ea-05ad4d2d47c7', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), 2.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'22:44')),
  ('bfb638d4-faef-4c00-83c7-e93c75525772', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), 3.3, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-8,'22:18')),
  ('2d114a00-deea-4ef8-a202-4148d45b8532', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), -20.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'22:17')),
  ('bb74e3e5-3d54-42e1-9f43-0e2540dddc46', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), -23.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'22:21')),
  ('62378ca4-d66d-4ed0-93d2-0b587812b21b', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), 2.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-8,'22:36')),
  ('2e7d8bc1-6947-40b7-a28f-22eae259145e', 'd1191dec-8970-4678-90e6-3436b4f9de97', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), 74.3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-8,'22:30')),
  ('87a6ea17-c686-4cbd-8c77-aee325738a12', '09356c7e-e2cd-46a9-9b6e-d1a49a6f2fd8', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-8), 77.4, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-8,'22:40')),
  ('9fff22ec-c837-4811-82a7-772b1675f3c5', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-7), 2.7, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-7,'08:05')),
  ('851bb0b5-5d19-4a9e-b091-54f207c8fa86', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-7), 2.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'08:19')),
  ('8dc4cdc8-183b-4274-b0ac-a56b12886d43', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-7), -20.5, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'08:23')),
  ('66b6e1e3-a4b0-4c81-8bc0-37fa2bc1e0bd', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-7), -19.9, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'08:23')),
  ('ebf585f8-6d0f-4266-98d8-e6462f9300da', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-7), 1.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'08:36')),
  ('41cc9270-5386-4c16-bfc2-ce1284dde559', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-7), 2.4, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-7,'14:34')),
  ('e8095919-d287-4f89-907d-064a19d8c33d', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-7), 3.2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'14:20')),
  ('56f7aadb-3ad9-4432-b9c9-ea2c325874ef', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-7), -21.7, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-7,'14:41')),
  ('eb020fc3-5415-4cb2-a86e-262daec4e0cc', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-7), -22.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'14:40')),
  ('704411db-21fd-4779-8540-406137c54c51', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-7), 1.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'14:23')),
  ('b7eb43b8-5ae6-481a-b469-f323a2cf0f43', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-7), 2.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'22:08')),
  ('ad1086e4-8a31-4137-820a-81037a5c3e60', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-7), 3.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-7,'22:34')),
  ('ec01bcb7-fd21-4749-9d5c-33045cf5c1e7', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-7), -23, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'22:33')),
  ('08bef9d2-dacb-4f95-9948-fab5d1d5db1e', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-7), -21.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'22:34')),
  ('21b349d8-751c-43eb-943b-e67f84375179', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-7), 1.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-7,'22:19')),
  ('9939e10d-80b6-4aa3-9ba9-ad0e8108e8f7', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-6), 3.6, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'08:37')),
  ('311943d4-30db-424d-9ba5-93c9a17160a5', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-6), 3.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'08:43')),
  ('2e3a1701-a33e-45c4-8ae6-4151875ecd74', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-6), -21.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'08:42')),
  ('c836db29-2f22-4314-8e31-12c9506e9ecc', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-6), -21.2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'08:14')),
  ('4b3f0401-dc41-4f25-984e-ed4547af67fe', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-6), 2.6, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'08:15')),
  ('5265ff74-ee94-49f8-995c-d7921eaad5c8', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-6), 1.7, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-6,'14:34')),
  ('0b1f1ea6-cfcb-4419-933b-d9d44f26efe5', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-6), 3.3, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'14:18')),
  ('c6800737-6ce2-4efb-809f-4d4fc1c4af20', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-6), -20, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'14:06')),
  ('3a758053-b7ea-4f4e-80bd-c34d94707532', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-6), -20.5, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'14:09')),
  ('c9fe05d8-ded1-4a2b-9ec6-e3489b673f01', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-6), 2.1, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'14:42')),
  ('12db03c1-7639-4004-be5b-ed2868681490', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-6), 1.4, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-6,'22:33')),
  ('97c5494e-0e45-456e-8161-5e01f0f9e859', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-6), 2.2, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-6,'22:44')),
  ('e5447da2-a512-4737-83d4-d1fc1f3d92d0', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-6), -22, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'22:39')),
  ('0b0d3674-ec5e-47d6-9d37-b4964d5c30cf', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-6), -22.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-6,'22:11')),
  ('a472683e-bce0-4929-b4e8-bbf3588a1fcf', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-6), 6, true, 'Ajustei o termostato', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-6,'22:44')),
  ('2e4c21bf-59ea-42a3-9747-91e609a1c20d', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-5), 2.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-5,'08:19')),
  ('bc40bdc3-2338-4157-81ca-b6d18b8b8aca', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-5), 4.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-5,'08:12')),
  ('bef75c72-9b24-49c2-a85f-713764256e89', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-5), -20.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-5,'08:43')),
  ('454312c3-f0d2-4e7d-af7d-798c864a67c5', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-5), -21.5, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-5,'08:43')),
  ('50f1e66c-2e4b-4dd8-9f58-cc72e6d81741', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-5), 2.8, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-5,'08:05')),
  ('d7328ede-0ced-49c3-b0f0-c6f8c456ea69', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-5), 3.6, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-5,'14:13')),
  ('79a320c2-83b8-4d35-972b-45da5aab2ec7', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-5), 2.2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-5,'14:05')),
  ('9ba32c88-467d-42e6-a4ff-b3e1087fcc65', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-5), -20.9, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-5,'14:30')),
  ('7dadc575-f576-473b-9ee2-a60aef89df5d', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-5), -21.8, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-5,'14:35')),
  ('cbd6b129-c056-422c-966c-dcc273e97862', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-5), 2.7, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-5,'14:27')),
  ('02be3e90-31d6-4a2d-b946-3151d9b653ec', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-5), 2.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-5,'22:26')),
  ('ca4f6c09-f5ea-41bf-9a00-3fe634700b21', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-5), 4.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-5,'22:26')),
  ('995cf9dc-f886-4ac0-8caa-0c0db99f06a2', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-5), -22.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-5,'22:28')),
  ('3e4f1e8c-1d59-4d3b-bb70-4a363f69c338', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-5), -23.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-5,'22:29')),
  ('39c86d2f-f83e-421c-be86-577c6e1f7954', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-5), 2.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-5,'22:38')),
  ('6341e4c9-3764-4d22-a0a2-fae27d310808', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-4), 2.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-4,'08:20')),
  ('231a1078-68d9-4972-ad64-66a803b23e2a', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-4), 4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'08:31')),
  ('4df638e4-2787-4201-af13-b6ccb93b279d', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-4), -21.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-4,'08:20')),
  ('ddc3ab58-5642-4ec3-bb1e-78a54440d293', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-4), -22.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'08:32')),
  ('6b485f45-317b-4808-b20f-3582b432cff9', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-4), 1.9, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'08:36')),
  ('cc4b6444-1c95-4488-bc36-b549103aa765', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-4), 3.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'14:35')),
  ('07d3090f-b1d8-47eb-8d67-32f02fe4e1d9', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-4), 4.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'14:23')),
  ('18269388-56d6-4513-b626-ed16d80d810b', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-4), -21.3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-4,'14:31')),
  ('55bdfc05-7cfb-47d7-893d-37b5de730636', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-4), -23, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-4,'14:33')),
  ('e5b76f65-a894-487b-ab91-c7d7e2cb9e32', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-4), 1.2, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-4,'14:13')),
  ('97bfe531-8ad2-4c85-a60b-f1395bf8da5f', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-4), 3.5, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-4,'22:34')),
  ('1657ebe8-36af-4a68-9193-44d8fd9a0ef6', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-4), 2.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-4,'22:10')),
  ('6628376c-e9cd-4926-aded-6a964cc1744f', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-4), -20.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-4,'22:32')),
  ('4fcd34ee-f9e9-4b08-99e4-25b7126c9333', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-4), -20.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-4,'22:11')),
  ('30ec6dc3-c40b-4d6b-abbc-010e1884089a', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-4), 1.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-4,'22:23')),
  ('e73949bd-2bb0-4ac5-8d4b-bd520cc3cc4e', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-3), 2.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'08:05')),
  ('f28bd6b8-bad2-48d9-a209-0276affea7ad', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-3), 3, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-3,'08:30')),
  ('81fb623f-4eaf-4a9d-8c0d-f5a675a8ca9a', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-3), -19.8, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-3,'08:11')),
  ('dd14d5d1-75d5-4610-837e-2f86d70cf785', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-3), -20.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-3,'08:44')),
  ('19b1fc1c-f40e-42f5-9a93-b5de6f77b411', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-3), 2.7, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'08:09')),
  ('5ff8b554-7e52-4453-9f8c-e1dacf7eb5ef', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-3), 2.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'14:40')),
  ('97ea9e96-2a82-4c5e-8036-389afec2183d', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-3), 9.5, true, 'A porta estava aberta — fechei', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-3,'14:42')),
  ('e3d9e7bc-d62b-4438-8d61-240ced3cee08', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-3), -20.3, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'14:41')),
  ('ba96f378-d28c-4a22-96b3-5e33c65fbbe5', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-3), -22.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-3,'14:17')),
  ('19f3cdca-ae3f-493b-9f25-a7b8c7aa4b73', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-3), 2.7, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-3,'14:22')),
  ('af740152-7c0a-4d8f-a10c-0752fa6f7c5c', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-3), 2.8, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-3,'22:10')),
  ('26b84cbb-2210-42a7-97e0-3ee7e039fe32', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-3), 2.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-3,'22:05')),
  ('192512c9-cb4a-495d-b903-b98ac68df896', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-3), -21.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-3,'22:17')),
  ('c67e4137-5d9a-4d6d-aa74-4e297ac7102a', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-3), -22.6, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'22:43')),
  ('98f34d5b-187d-4160-8e97-d40369ff6cef', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-3), 2.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-3,'22:06')),
  ('186944cb-9641-4242-bb9d-66a7fd0dc331', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-2), 2.3, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'08:40')),
  ('0f9afa23-cfd4-44f1-a6f6-d88f8623ac32', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-2), 2.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'08:31')),
  ('8dcf700f-b283-443c-aedb-70400ef28769', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-2), -19.8, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'08:43')),
  ('17365b4d-ad30-4eae-acbe-4cb73ad564a3', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-2), -22.3, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'08:06')),
  ('1881b79e-9f28-4cc6-a04a-8095973ee30e', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-2), 1.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'08:32')),
  ('4f979765-2e80-4be2-a91e-0a5479153715', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-2), 3.1, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'14:08')),
  ('83ceb4e6-c3e8-475f-814f-343526ba930a', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-2), 2.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'14:17')),
  ('1023bdee-8c1e-4fa3-805f-0db13b3a87d8', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-2), -20.2, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'14:25')),
  ('395d8732-c383-4f1a-8399-58755b1950db', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-2), -21, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'14:33')),
  ('a32f4304-92ca-46cb-8fbc-aae0ca2ef513', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-2), 1.1, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'14:29')),
  ('9e87931d-05d5-4204-a7ce-d06dd33feeb2', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-2), 2.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'22:33')),
  ('86156374-c510-4ec9-a016-44a820484844', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-2), 2.5, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'22:14')),
  ('f93751e9-7b12-447a-bb4f-4c1130b1badd', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-2), -21.8, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'22:19')),
  ('abb14790-4a85-4ac7-8b1f-a6e885ec6b09', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-2), -22.4, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'22:36')),
  ('652fca79-5078-4764-a408-19a26fd0c287', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-2), 1.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'22:06')),
  ('4863078d-9bee-45bf-82a0-efcee8e12cf2', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-1), 2.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'08:40')),
  ('5e87f5f3-811a-4885-8cbf-8da3ec73d5fc', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-1), 3.4, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'08:26')),
  ('1b850d8d-bcc8-4dd7-864e-bc0183aca6aa', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-1), -22.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'08:38')),
  ('37f81651-e919-4a09-ab64-33a4d3939e73', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-1), -23.1, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'08:44')),
  ('6bd2052f-3cd8-4ff8-9df3-f216b5e62a28', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(-1), 2.9, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'08:41')),
  ('ab77b450-8742-42af-b8a0-f5728ac4da26', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), 3.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'14:10')),
  ('de5c4e51-3a41-49f8-a0b1-f03b545dc6bb', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), 4.7, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'14:34')),
  ('c51ffdf5-e0b9-4bdd-9d57-a2bfdfc4c857', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), -22.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'14:32')),
  ('9d7ec034-3287-4e3b-bdf8-e638331ecf67', 'ed708f90-5434-4cba-a658-bdc882d0a02a', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), -20, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'14:24')),
  ('24424f5c-a5dd-46b9-94d1-02a714ed2a4d', 'bc23b56e-efe7-49da-a86f-98b782436451', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), 2.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'14:20')),
  ('37f51495-9127-4596-9f00-0bb7ceeff9c9', 'd1191dec-8970-4678-90e6-3436b4f9de97', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), 67.9, false, null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'14:32')),
  ('3a29f7b7-d281-4c86-b8a3-dfdbca22fd42', '09356c7e-e2cd-46a9-9b6e-d1a49a6f2fd8', 'bb1abae6-3cef-430e-a5cd-a54a36ca3b94', pg_temp.d(-1), 76, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'14:29')),
  ('fb321f0e-cb37-432e-8b4d-dafcc1fa2982', '19b9db72-0a22-4745-bded-fa4b0a9d0905', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), 1.3, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'22:18')),
  ('51716a83-ae89-453c-a716-b50d8dd11ecd', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), 2.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:31')),
  ('2436c521-7020-4c53-9a0d-c496073d298f', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), -21.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'22:36')),
  ('0fd9463b-4675-4065-afde-604040aac987', 'ed708f90-5434-4cba-a658-bdc882d0a02a', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), -21.1, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'22:21')),
  ('9122a716-49cd-4181-b07b-c9a2693a5734', 'bc23b56e-efe7-49da-a86f-98b782436451', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), 2.5, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'22:12')),
  ('d664ddf6-3fbd-4570-b0c3-a91de28f97f6', 'd1191dec-8970-4678-90e6-3436b4f9de97', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), 69.6, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'22:32')),
  ('f4d39091-de84-4fff-850d-f032efcc2ea7', '09356c7e-e2cd-46a9-9b6e-d1a49a6f2fd8', '7bd3e8b2-5c04-4786-89ed-a9c250c63bcf', pg_temp.d(-1), 76.5, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'22:15')),
  ('259a832d-2819-47c0-b177-73d9618b3045', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(0), 1.4, false, null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:19')),
  ('250f7db3-c477-4986-b8ec-ba41c3418d19', '058fbf6d-d133-4d51-a60e-fbe68f2cc88a', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(0), 3.4, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'08:28')),
  ('4b3c675b-ad05-4456-80ee-162b8054eba4', '438506c0-f57b-45c6-9c67-aabf1b76bfdf', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(0), -23.2, false, null, 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'08:07')),
  ('a91ef956-d213-43ca-9a8f-0de22ab092dc', 'bc23b56e-efe7-49da-a86f-98b782436451', 'ca4289f8-7575-49ce-8d03-784e0392ea8a', pg_temp.d(0), 1.4, false, null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'08:43'))
on conflict do nothing;

insert into public.manutencao_planos (id, equipamento_id, tarefa, intervalo_dias, ultima_em, proxima_em, aviso_dias, responsavel, ativo) values
  ('a129554f-e251-4cb5-ae3f-25807793b246', '73905660-2d25-4920-bdeb-dcd13aa16ccb', 'Limpeza da coifa e dutos', 30, pg_temp.d(-27), pg_temp.d(3), 7, 'Limpa Coifas SP', true),
  ('97661fba-413d-4dff-852e-705845c73058', '73905660-2d25-4920-bdeb-dcd13aa16ccb', 'Troca dos filtros da coifa', 90, pg_temp.d(-95), pg_temp.d(-5), 7, 'Limpa Coifas SP', true),
  ('9dd420a2-68ef-48a7-8a11-447687491d35', null, 'Revisão da instalação de gás', 180, pg_temp.d(-60), pg_temp.d(120), 15, 'Ultragaz', true),
  ('d7ac608b-5b50-4bd5-8291-834863257c61', null, 'Dedetização', 90, pg_temp.d(-80), pg_temp.d(10), 15, 'Dedetizadora Pirituba', true),
  ('468e9540-a330-4521-91b9-e37f41ad3cea', null, 'Limpeza da caixa de gordura', 30, pg_temp.d(-12), pg_temp.d(18), 5, 'Desentupidora Jaraguá', true),
  ('11222b38-0529-4d19-9a3d-86761e2fb2a4', 'bc23b56e-efe7-49da-a86f-98b782436451', 'Limpeza do condensador da câmara fria', 60, pg_temp.d(-40), pg_temp.d(20), 7, 'Refrimate', true),
  ('cbbb79d4-38ec-4490-9385-2c780c481828', null, 'Limpeza da caixa d’água', 180, pg_temp.d(-150), pg_temp.d(30), 15, 'Hidro Limp', true)
on conflict do nothing;

insert into public.manutencoes (id, funcionario_id, equipamento_id, tipo, descricao, tecnico, empresa, telefone, custo, status, aberta_em, ocorrencia_id, concluida_em, solucao, plano_id) values
  ('ac9c9648-35b2-4254-9098-b3f10dd59501', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'b557e40f-51ba-4edf-afea-0c840fad02b4', 'corretiva', 'Motor parou e saiu cheiro de queimado', 'Sr. Antônio', 'Eletro Reparos Pirituba', '(11) 3900-0000', 280, 'em_conserto', pg_temp.ts(-4,'10:00'), null, null, null, null),
  ('75a2929e-ea6b-4aca-a7c3-675a050d18e9', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', 'corretiva', 'Fritadeira não esquenta — técnico chamado', null, 'Croydon Assistência', '(11) 3900-0001', null, 'aberta', pg_temp.ts(0,'09:30'), '8c20427b-6388-4db4-89b7-a537c5f37c7a', null, null, null),
  ('c1033184-c35f-485b-8ddb-262eb2484b13', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', '8aea23ca-ff9e-4ffd-9d8c-cf1c6f518f83', 'corretiva', 'Troca do registro da boca 3', 'Paulo', 'Assistência Fogões SP', null, 180, 'concluida', pg_temp.ts(-40,'10:00'), null, pg_temp.ts(-39,'15:00'), 'Peça trocada e testada', null),
  ('a1eaf0f5-dfcf-467f-bb6c-039d147e4748', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'dde27614-af71-4361-b99e-ad95baf9e731', 'corretiva', 'Troca do termostato', 'Paulo', 'Eletro Reparos Pirituba', null, 350, 'concluida', pg_temp.ts(-25,'10:00'), null, pg_temp.ts(-24,'15:00'), 'Peça trocada e testada', null),
  ('62c691ca-f9c0-4309-b719-d9c08b200e33', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'bd178bc6-a7ad-44e2-b2fd-0f13df9e5901', 'corretiva', 'Resistência queimada', 'Sr. Antônio', 'Refrimate', null, 220, 'concluida', pg_temp.ts(-50,'10:00'), null, pg_temp.ts(-49,'15:00'), 'Peça trocada e testada', null),
  ('f3ae80b8-82ff-4f8f-8ba8-fadbda169ae2', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', 'corretiva', 'Troca do termostato', 'Juninho', 'Refrimate', null, 190, 'concluida', pg_temp.ts(-33,'10:00'), null, pg_temp.ts(-32,'15:00'), 'Peça trocada e testada', null),
  ('0c9bf473-1467-42ed-aa45-a31e4644f3b8', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'bf774b41-37a7-40b8-aab8-c0f0ce89590a', 'corretiva', 'Resistência queimada', 'Juninho', 'Assistência Fogões SP', null, 240, 'concluida', pg_temp.ts(-18,'10:00'), null, pg_temp.ts(-17,'15:00'), 'Peça trocada e testada', null),
  ('e4e46d78-38d5-4bba-90b7-dc550404313d', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'bc23b56e-efe7-49da-a86f-98b782436451', 'corretiva', 'Recarga de gás refrigerante', 'Sr. Antônio', 'Eletro Reparos Pirituba', null, 600, 'concluida', pg_temp.ts(-70,'10:00'), null, pg_temp.ts(-69,'15:00'), 'Peça trocada e testada', null),
  ('682479e9-d397-4943-972e-4b465566ead7', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', '19b9db72-0a22-4745-bded-fa4b0a9d0905', 'corretiva', 'Troca da borracha da porta', 'Sr. Antônio', 'Eletro Reparos Pirituba', null, 150, 'concluida', pg_temp.ts(-15,'10:00'), null, pg_temp.ts(-14,'15:00'), 'Peça trocada e testada', null),
  ('e306da40-abe9-416e-b18e-c28d1ff24285', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'f5664575-cd4a-4cb5-a11c-192b9ce507a6', 'corretiva', 'Troca do fusível', 'Sr. Antônio', 'Eletro Reparos Pirituba', null, 60, 'concluida', pg_temp.ts(-44,'10:00'), null, pg_temp.ts(-43,'15:00'), 'Peça trocada e testada', null),
  ('b4666432-bac6-4c4d-a324-d5fec18c5810', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', '73905660-2d25-4920-bdeb-dcd13aa16ccb', 'preventiva', 'Limpeza da coifa e dutos', null, 'Limpa Coifas SP', null, 450, 'concluida', pg_temp.ts(-27,'07:00'), null, pg_temp.ts(-27,'07:00'), null, 'a129554f-e251-4cb5-ae3f-25807793b246'),
  ('d69a3b8b-7579-4f38-81b6-144f26defb47', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, 'preventiva', 'Limpeza da caixa de gordura', null, 'Desentupidora Jaraguá', null, 180, 'concluida', pg_temp.ts(-12,'07:00'), null, pg_temp.ts(-12,'07:00'), null, '468e9540-a330-4521-91b9-e37f41ad3cea')
on conflict do nothing;

insert into public.contagens (id, tipo, festa_id, funcionario_id, criado_em, conferida_por, conferida_em) values
  ('7f295a76-c6d6-4b46-b777-e77c99634e91', 'pre_festa', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'13:00'), null, null),
  ('c42512b1-871e-428e-9cc7-0dc32509efb6', 'pos_festa', '9cbc2081-6e9a-47fc-b321-71a18909eeb5', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'20:30'), null, null),
  ('d0497f9e-9210-4e9a-9850-d1c5016ddbdb', 'pre_festa', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-8,'12:00'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'10:00')),
  ('5cae1bb2-be77-4263-97d7-463d5594f9d1', 'pos_festa', '2aa7bca0-eda4-493d-b2e0-a38443e78e93', 'dcb1356d-0cae-4053-af1a-c5987cf7d0ea', pg_temp.ts(-8,'19:30'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-7,'10:00'))
on conflict do nothing;

insert into public.contagem_itens (id, contagem_id, utensilio_id, contados, quebrados, perdidos, criado_em) values
  ('293d36b5-7849-4c64-807c-00f328c3c93e', '7f295a76-c6d6-4b46-b777-e77c99634e91', '0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 120, 0, 0, pg_temp.ts(-1,'13:00')),
  ('cb2e3fdd-ffbc-4b6e-bbf7-5ed7715fb404', '7f295a76-c6d6-4b46-b777-e77c99634e91', '47603200-183c-4f6a-acfc-4588999c8762', 120, 0, 0, pg_temp.ts(-1,'13:00')),
  ('81347cb0-2caf-428a-997c-9fbd01ae185e', '7f295a76-c6d6-4b46-b777-e77c99634e91', '4957c18f-ec92-42af-83f2-a3db7d407de7', 130, 0, 0, pg_temp.ts(-1,'13:00')),
  ('ed95e958-1632-48fc-9881-a9853e9f4ef8', '7f295a76-c6d6-4b46-b777-e77c99634e91', 'c82bce37-688e-482b-bf0f-2d79873b2148', 110, 0, 0, pg_temp.ts(-1,'13:00')),
  ('c39473b8-5931-486f-ae3c-52c006bb3c3e', '7f295a76-c6d6-4b46-b777-e77c99634e91', '5ac18b85-af57-4328-bd34-862c1a33d184', 120, 0, 0, pg_temp.ts(-1,'13:00')),
  ('cc5a27a7-7556-40c7-a32b-23b20b75ba14', '7f295a76-c6d6-4b46-b777-e77c99634e91', 'f93d752d-99ee-402b-a0da-7a5fad765887', 150, 0, 0, pg_temp.ts(-1,'13:00')),
  ('a2164f6d-40d5-4fb0-b3a0-2ff6480f4586', '7f295a76-c6d6-4b46-b777-e77c99634e91', 'a01ba1c7-cff4-484b-a117-6eba2802ac9b', 12, 0, 0, pg_temp.ts(-1,'13:00')),
  ('3fd8edbe-332d-43b5-ac0d-f49116d4de60', '7f295a76-c6d6-4b46-b777-e77c99634e91', '2a683413-22cd-432d-abdb-6860a74ed501', 6, 0, 0, pg_temp.ts(-1,'13:00')),
  ('7ee1ab78-7ab7-4f06-b9bf-dde8cc5e9617', '7f295a76-c6d6-4b46-b777-e77c99634e91', '5d937e43-6141-4e41-ab0e-a46608b23ecf', 15, 0, 0, pg_temp.ts(-1,'13:00')),
  ('e38a44e7-b65b-456d-9482-7a54f853fd6d', '7f295a76-c6d6-4b46-b777-e77c99634e91', 'f3e30c8a-5878-4581-a9af-aa053e1703d3', 8, 0, 0, pg_temp.ts(-1,'13:00')),
  ('da6fdf3d-413b-4555-ae7b-a9a066b1f66d', '7f295a76-c6d6-4b46-b777-e77c99634e91', '84511ce3-d0e9-4c8c-9dd8-ebec5d64d21b', 12, 0, 0, pg_temp.ts(-1,'13:00')),
  ('a356b056-adbc-470b-b6db-49daacf0f972', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 118, 2, 0, pg_temp.ts(-1,'20:30')),
  ('5c10d2fd-decd-4bf2-a509-9901e2653b87', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '47603200-183c-4f6a-acfc-4588999c8762', 120, 0, 0, pg_temp.ts(-1,'20:30')),
  ('c9e28d99-13ad-4b0d-97f2-25261fd2068d', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '4957c18f-ec92-42af-83f2-a3db7d407de7', 127, 0, 3, pg_temp.ts(-1,'20:30')),
  ('cd574ad6-d5b0-49a1-8344-d5cee8a5c329', 'c42512b1-871e-428e-9cc7-0dc32509efb6', 'c82bce37-688e-482b-bf0f-2d79873b2148', 110, 0, 0, pg_temp.ts(-1,'20:30')),
  ('6d36d5b7-aab1-4215-b9b2-20bd1a97641e', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '5ac18b85-af57-4328-bd34-862c1a33d184', 120, 0, 0, pg_temp.ts(-1,'20:30')),
  ('5e3d4853-a95a-409a-8544-1042331b73bb', 'c42512b1-871e-428e-9cc7-0dc32509efb6', 'f93d752d-99ee-402b-a0da-7a5fad765887', 142, 6, 2, pg_temp.ts(-1,'20:30')),
  ('5f25abd1-4c54-4f90-9939-74a30ed93a73', 'c42512b1-871e-428e-9cc7-0dc32509efb6', 'a01ba1c7-cff4-484b-a117-6eba2802ac9b', 12, 0, 0, pg_temp.ts(-1,'20:30')),
  ('1d39d1a2-44fe-4586-ac21-e69e246fad50', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '2a683413-22cd-432d-abdb-6860a74ed501', 6, 0, 0, pg_temp.ts(-1,'20:30')),
  ('36536a2b-3312-4876-9c9f-7604ec4571ef', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '5d937e43-6141-4e41-ab0e-a46608b23ecf', 15, 0, 0, pg_temp.ts(-1,'20:30')),
  ('73eac63f-7b13-4191-a63f-90f0c3e862e8', 'c42512b1-871e-428e-9cc7-0dc32509efb6', 'f3e30c8a-5878-4581-a9af-aa053e1703d3', 8, 0, 0, pg_temp.ts(-1,'20:30')),
  ('e6e0616c-7892-4272-b784-68e2b8c389b5', 'c42512b1-871e-428e-9cc7-0dc32509efb6', '84511ce3-d0e9-4c8c-9dd8-ebec5d64d21b', 12, 0, 0, pg_temp.ts(-1,'20:30')),
  ('d69529cf-42c5-4711-bef8-c01091eda5c8', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 120, 0, 0, pg_temp.ts(-8,'12:00')),
  ('349061bd-7cb2-4baa-be22-01d5c25b30f1', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '47603200-183c-4f6a-acfc-4588999c8762', 120, 0, 0, pg_temp.ts(-8,'12:00')),
  ('dbbeb32a-1485-44d7-8e72-870a93f7a1f8', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '4957c18f-ec92-42af-83f2-a3db7d407de7', 130, 0, 0, pg_temp.ts(-8,'12:00')),
  ('6e23a747-1e3e-401d-a890-3cc256898197', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', 'c82bce37-688e-482b-bf0f-2d79873b2148', 110, 0, 0, pg_temp.ts(-8,'12:00')),
  ('7d57a32b-c4de-4e2a-9370-992d3ef90b17', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '5ac18b85-af57-4328-bd34-862c1a33d184', 120, 0, 0, pg_temp.ts(-8,'12:00')),
  ('65c31a0b-efbd-42a8-9e15-94bb9b699c08', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', 'f93d752d-99ee-402b-a0da-7a5fad765887', 150, 0, 0, pg_temp.ts(-8,'12:00')),
  ('04fcfa8f-7552-40f6-a785-0d4c5afc94ae', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', 'a01ba1c7-cff4-484b-a117-6eba2802ac9b', 12, 0, 0, pg_temp.ts(-8,'12:00')),
  ('bcf003f1-2cb3-4e4b-a0da-0e95ce87cb3a', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '2a683413-22cd-432d-abdb-6860a74ed501', 6, 0, 0, pg_temp.ts(-8,'12:00')),
  ('6dd9c2ee-92a6-4b2d-9905-6489dfe2cbbb', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '5d937e43-6141-4e41-ab0e-a46608b23ecf', 15, 0, 0, pg_temp.ts(-8,'12:00')),
  ('4e906efa-3a98-4137-b870-d2c7f45d5072', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', 'f3e30c8a-5878-4581-a9af-aa053e1703d3', 8, 0, 0, pg_temp.ts(-8,'12:00')),
  ('a6e837bd-e48a-4390-ab60-63f1e4f10108', 'd0497f9e-9210-4e9a-9850-d1c5016ddbdb', '84511ce3-d0e9-4c8c-9dd8-ebec5d64d21b', 12, 0, 0, pg_temp.ts(-8,'12:00')),
  ('f262c1c4-d66a-42c1-b620-fa4aaee769a1', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '0f7770c9-ae05-4fd2-abe8-f37fa885e1e4', 120, 0, 0, pg_temp.ts(-8,'19:30')),
  ('ef18f268-2e72-45fa-abf3-7a331b6965b5', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '47603200-183c-4f6a-acfc-4588999c8762', 117, 3, 0, pg_temp.ts(-8,'19:30')),
  ('728dde55-4cdb-4d2a-9bc4-64382ea8d850', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '4957c18f-ec92-42af-83f2-a3db7d407de7', 130, 0, 0, pg_temp.ts(-8,'19:30')),
  ('789cc011-c67d-481c-a405-47ff6dc3f41a', '5cae1bb2-be77-4263-97d7-463d5594f9d1', 'c82bce37-688e-482b-bf0f-2d79873b2148', 110, 0, 0, pg_temp.ts(-8,'19:30')),
  ('4625b403-2fa2-40bc-8d92-fc28304655e0', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '5ac18b85-af57-4328-bd34-862c1a33d184', 120, 0, 0, pg_temp.ts(-8,'19:30')),
  ('01addeef-082f-4c26-9822-f7fefb346430', '5cae1bb2-be77-4263-97d7-463d5594f9d1', 'f93d752d-99ee-402b-a0da-7a5fad765887', 146, 4, 0, pg_temp.ts(-8,'19:30')),
  ('98479513-238b-408c-a729-bd7f43b69e11', '5cae1bb2-be77-4263-97d7-463d5594f9d1', 'a01ba1c7-cff4-484b-a117-6eba2802ac9b', 12, 0, 0, pg_temp.ts(-8,'19:30')),
  ('e9893e5b-301e-43c1-b775-dde9a5d37536', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '2a683413-22cd-432d-abdb-6860a74ed501', 6, 0, 0, pg_temp.ts(-8,'19:30')),
  ('e4714252-7a2e-4bf5-a668-4ebe1a857e07', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '5d937e43-6141-4e41-ab0e-a46608b23ecf', 15, 0, 0, pg_temp.ts(-8,'19:30')),
  ('a1441c57-ddcf-47fd-8e8c-f8f690ba1581', '5cae1bb2-be77-4263-97d7-463d5594f9d1', 'f3e30c8a-5878-4581-a9af-aa053e1703d3', 8, 0, 0, pg_temp.ts(-8,'19:30')),
  ('7506c9b7-fa28-47a5-906b-8cf64f60cfb5', '5cae1bb2-be77-4263-97d7-463d5594f9d1', '84511ce3-d0e9-4c8c-9dd8-ebec5d64d21b', 11, 0, 1, pg_temp.ts(-8,'19:30'))
on conflict do nothing;

insert into public.checklists (id, nome, tipo, frequencia, dias_semana, hora_limite, icone, ordem, ativo) values
  ('fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Abertura da cozinha', 'abertura', 'diaria', '{0,1,2,3,4,5,6}', '09:30', '🌅', 1, true),
  ('54df07b0-452a-4265-8222-7fc1feb37c25', 'Pré-festa', 'pre_festa', 'festa', '{0,1,2,3,4,5,6}', null, '🎈', 2, true),
  ('16baf42a-4abe-4206-ac95-e50920a1593d', 'Limpeza diária', 'limpeza_diaria', 'diaria', '{0,1,2,3,4,5,6}', '22:30', '🧽', 3, true),
  ('f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Fechamento da cozinha', 'fechamento', 'diaria', '{0,1,2,3,4,5,6}', '23:30', '🌙', 4, true),
  ('52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Limpeza pesada semanal', 'limpeza_semanal', 'semanal', '{0,1,2,3,4,5,6}', null, '🧹', 5, true),
  ('f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Pós-festa', 'pos_festa', 'festa', '{0,1,2,3,4,5,6}', null, '🧺', 6, true)
on conflict do nothing;

insert into public.checklist_itens (id, checklist_id, texto, ordem, obrigatorio, ativo) values
  ('ea1e3e93-ee5e-4a20-ba91-14d7d657235e', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Lavar as mãos e colocar touca e avental', 1, true, true),
  ('b3566a2a-3de8-4ef9-bac3-a9166fa957d8', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Ligar a coifa e ver se está puxando', 2, true, true),
  ('cc8205fa-33f6-4145-a0f7-10f76f8aeb33', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Abrir o registro do gás e sentir se tem cheiro', 3, true, true),
  ('53ece424-d6a6-4f03-973b-ea78b82abfb0', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Registrar as temperaturas da abertura', 4, true, true),
  ('0325ee22-a729-411a-9cfd-55fadb1a09be', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Olhar as validades da geladeira', 5, true, true),
  ('c4ee6085-20ce-43f5-acf9-1ff63a443869', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Limpar e higienizar as bancadas', 6, true, true),
  ('da093572-931a-4d6e-8dc4-75fdf41d48e2', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', 'Ler os recados do mural', 7, true, true),
  ('0b5171d2-0d42-4de2-8e06-dce366340bd8', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Conferir cardápio e número de convidados', 1, true, true),
  ('e59bd269-7c61-4c9d-a50c-954a30ddf692', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Ver alergias e separar comida com etiqueta', 2, true, true),
  ('a0f31adb-e381-4897-8fc4-71f775b0af0d', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Contar utensílios que vão sair', 3, true, true),
  ('b85bbb47-0a6b-4517-899a-7e6ca5f4b0ca', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Ligar estufa e banho-maria 1 hora antes', 4, true, true),
  ('a183a757-ab0d-455e-9d57-7f1152fdfdbe', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Bebidas geladas e gelo suficiente', 5, true, true),
  ('90b6d5cd-2747-49f0-b2d4-df982d03a39d', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Separar réchauds e travessas', 6, true, true),
  ('f2dd2b26-0ccf-4e52-90a6-7335d4a6a8bb', '54df07b0-452a-4265-8222-7fc1feb37c25', 'Conferir se o bolo chegou', 7, true, true),
  ('14474621-99b9-48cb-a28e-e184ff027ed1', '16baf42a-4abe-4206-ac95-e50920a1593d', 'Lavar o fogão e a chapa', 1, true, true),
  ('cf18bd03-b06b-4cad-8bee-50d04d09900f', '16baf42a-4abe-4206-ac95-e50920a1593d', 'Limpar a fritadeira (trocar óleo se escuro)', 2, true, true),
  ('270cc0cf-52a7-4f88-b40d-2f522ab62c00', '16baf42a-4abe-4206-ac95-e50920a1593d', 'Lavar o chão com desengordurante', 3, true, true),
  ('bf76bf5a-5626-4aa1-8ab4-7cc669c2fe61', '16baf42a-4abe-4206-ac95-e50920a1593d', 'Lavar as lixeiras', 4, true, true),
  ('8042649c-7d33-490d-a499-48ca9f9aad69', '16baf42a-4abe-4206-ac95-e50920a1593d', 'Trocar os panos de prato', 5, true, true),
  ('f1a958b1-8879-416b-acff-654236f0aadd', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Desligar fogões, forno e fritadeiras', 1, true, true),
  ('0b56debc-efc3-449e-8f1e-250315a5e123', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Fechar o registro do gás', 2, true, true),
  ('ea69ac2f-5892-41cd-872d-1ff3ab2b1c45', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Registrar as temperaturas do fechamento', 3, true, true),
  ('d9071954-935e-40de-a122-26d7ac4f707e', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Guardar tudo com etiqueta de validade', 4, true, true),
  ('191834ec-0f9d-429f-82fe-b5b938a3303a', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Tirar o lixo', 5, true, true),
  ('b575c0f1-ea96-4b92-8c50-d2a9f7519c55', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Conferir portas da geladeira e da câmara fria', 6, true, true),
  ('94f5523d-1855-4de6-b189-e8fd542accab', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Desligar a coifa', 7, true, true),
  ('5d77121d-6852-4ee6-bad0-65b1c8fb3cb1', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', 'Apagar as luzes e trancar', 8, true, true),
  ('0f8c6867-8c31-4bc4-b63e-0ce045e51006', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Lavar paredes e azulejos', 1, true, true),
  ('e2bf623f-ff49-4c1c-8249-a86b584d4ec1', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Limpar ralos com cloro', 2, true, true),
  ('2ad02243-774a-4e83-994d-5a148ba6a271', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Limpar prateleiras do estoque seco', 3, true, true),
  ('488c30c7-258c-4a50-ac60-a9ced83b28cc', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Lavar prateleiras da câmara fria', 4, true, true),
  ('50e8faa2-c23e-4d0e-8590-5562f1acb79e', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Limpar a coifa por fora', 5, true, true),
  ('f1bfb45f-0683-4bf3-b19d-916dbe577500', '52bcf2b7-9f5f-439b-8930-83d7bf044fdb', 'Descongelar e limpar um freezer', 6, true, true),
  ('43642aca-3af8-496a-b5f3-de15c5f8d41c', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Contar os utensílios que voltaram', 1, true, true),
  ('3383dbaa-eb47-4776-8e5e-13f2135dda45', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Etiquetar as sobras que podem ser guardadas', 2, true, true),
  ('9ae1d578-4f31-43b4-bb7e-4e73170b5aac', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Registrar os descartes', 3, true, true),
  ('32635883-e05b-4740-a09e-38289f7e57cd', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Lavar réchauds e travessas', 4, true, true),
  ('12339292-5f56-446b-9815-e6e09cdec1ab', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Limpar a estufa e o banho-maria', 5, true, true),
  ('4773b570-4372-40d5-a0db-32cc28b2c5c5', 'f2203ec0-e8e6-4c9b-9b7a-3fa8b6016325', 'Desligar os equipamentos da copa', 6, true, true)
on conflict do nothing;

insert into public.checklist_execucoes (id, checklist_id, data_ref, festa_id, iniciado_por, concluido_em, concluido_por, criado_em) values
  ('e0fe7e88-5e7b-4522-bfa7-fde475120c7b', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', pg_temp.d(0), null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', null, null, pg_temp.ts(0,'07:45')),
  ('7c09aa51-e9fa-41bb-b788-33e6a3e9cb39', '54df07b0-452a-4265-8222-7fc1feb37c25', pg_temp.d(0), '72aeccf9-1e68-4c70-bb47-1f9223a04969', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', null, null, pg_temp.ts(0,'07:45')),
  ('be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'fb03cc4c-9f5a-4f7c-930b-f4c7fe38e7d3', pg_temp.d(-1), null, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'23:20'), '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'07:45')),
  ('463afae8-1554-498b-a790-9a76b703347c', '16baf42a-4abe-4206-ac95-e50920a1593d', pg_temp.d(-1), null, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'23:20'), 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'07:45')),
  ('1b9fd660-5881-451d-8947-b4910cedcf46', 'f3ddfb0e-bdee-4f6a-810c-2c5f7e4b241e', pg_temp.d(-1), null, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'23:20'), '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'07:45'))
on conflict do nothing;

insert into public.checklist_marcacoes (id, execucao_id, item_id, feito, funcionario_id, marcado_em) values
  ('f028a605-1b2a-466e-9ff6-be46d592572f', 'e0fe7e88-5e7b-4522-bfa7-fde475120c7b', 'ea1e3e93-ee5e-4a20-ba91-14d7d657235e', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'07:45')),
  ('3910aca3-e83f-4db0-8596-78f7d0d36bd9', 'e0fe7e88-5e7b-4522-bfa7-fde475120c7b', 'b3566a2a-3de8-4ef9-bac3-a9166fa957d8', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'07:47')),
  ('b4b8a407-8c3d-4643-be8c-9ed0c31935d5', 'e0fe7e88-5e7b-4522-bfa7-fde475120c7b', 'cc8205fa-33f6-4145-a0f7-10f76f8aeb33', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'07:49')),
  ('265c6bd7-5d8d-4708-838b-de8b91467909', 'e0fe7e88-5e7b-4522-bfa7-fde475120c7b', '53ece424-d6a6-4f03-973b-ea78b82abfb0', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'07:51')),
  ('1b755b63-704c-4751-ac89-e7e2395ef5b9', 'e0fe7e88-5e7b-4522-bfa7-fde475120c7b', '0325ee22-a729-411a-9cfd-55fadb1a09be', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'07:53')),
  ('49a882f6-6dbe-4022-9f15-020b81c22a27', '7c09aa51-e9fa-41bb-b788-33e6a3e9cb39', '0b5171d2-0d42-4de2-8e06-dce366340bd8', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'10:45')),
  ('1a53ee82-2100-4dca-9263-529fbddadf1d', '7c09aa51-e9fa-41bb-b788-33e6a3e9cb39', 'e59bd269-7c61-4c9d-a50c-954a30ddf692', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'10:47')),
  ('3103ab73-e322-4d11-862b-9e269d726448', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'ea1e3e93-ee5e-4a20-ba91-14d7d657235e', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'07:45')),
  ('161f02b5-db6c-4d7f-a84a-89e2c277ab76', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'b3566a2a-3de8-4ef9-bac3-a9166fa957d8', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'07:47')),
  ('4c45d480-b690-44fe-a4d1-78f618b9deaf', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'cc8205fa-33f6-4145-a0f7-10f76f8aeb33', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'07:49')),
  ('52e1da0b-853d-4695-a49a-285642b92fe9', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', '53ece424-d6a6-4f03-973b-ea78b82abfb0', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'07:51')),
  ('08f745af-faa9-46a4-b749-eed4d3313f0f', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', '0325ee22-a729-411a-9cfd-55fadb1a09be', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'07:53')),
  ('be5a41cb-d607-4519-931a-db798e6aa173', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'c4ee6085-20ce-43f5-acf9-1ff63a443869', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'07:55')),
  ('dbb31a70-a11e-4dff-8764-21a455f33e6c', 'be94ee92-b8d3-4aa4-b0cf-b250af1bbaf5', 'da093572-931a-4d6e-8dc4-75fdf41d48e2', true, '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'07:57')),
  ('72794691-ba10-4168-a1bd-f8876b95a740', '463afae8-1554-498b-a790-9a76b703347c', '14474621-99b9-48cb-a28e-e184ff027ed1', true, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'22:45')),
  ('8f279f3f-6c51-4bc6-9b12-b6937088ea7e', '463afae8-1554-498b-a790-9a76b703347c', 'cf18bd03-b06b-4cad-8bee-50d04d09900f', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:47')),
  ('170dbec5-b068-4930-9cdd-fa9774d39ff0', '463afae8-1554-498b-a790-9a76b703347c', '270cc0cf-52a7-4f88-b40d-2f522ab62c00', true, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'22:49')),
  ('cb2436b7-6683-47f3-8945-cb124eeee4e2', '463afae8-1554-498b-a790-9a76b703347c', 'bf76bf5a-5626-4aa1-8ab4-7cc669c2fe61', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:51')),
  ('145c599e-2be0-48e6-81bb-02159739b934', '463afae8-1554-498b-a790-9a76b703347c', '8042649c-7d33-490d-a499-48ca9f9aad69', true, 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-1,'22:53')),
  ('2783925c-eb59-4d0c-b8fd-e333d427cd3f', '1b9fd660-5881-451d-8947-b4910cedcf46', 'f1a958b1-8879-416b-acff-654236f0aadd', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:45')),
  ('b15eec8a-9a06-40b2-b4d8-6a12ba8e5e31', '1b9fd660-5881-451d-8947-b4910cedcf46', '0b56debc-efc3-449e-8f1e-250315a5e123', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:47')),
  ('033f46a0-eb4e-4264-8769-a31d70da11bc', '1b9fd660-5881-451d-8947-b4910cedcf46', 'ea69ac2f-5892-41cd-872d-1ff3ab2b1c45', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:49')),
  ('a994747e-e304-409a-ab0e-36a2b582def1', '1b9fd660-5881-451d-8947-b4910cedcf46', 'd9071954-935e-40de-a122-26d7ac4f707e', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:51')),
  ('a70d7a42-1ab0-46a9-8327-6da13f120b75', '1b9fd660-5881-451d-8947-b4910cedcf46', '191834ec-0f9d-429f-82fe-b5b938a3303a', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:53')),
  ('624a586f-f283-4c44-be3c-707d0996a010', '1b9fd660-5881-451d-8947-b4910cedcf46', 'b575c0f1-ea96-4b92-8c50-d2a9f7519c55', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:55')),
  ('7f079aa8-05a5-461f-a051-cee785ce884d', '1b9fd660-5881-451d-8947-b4910cedcf46', '94f5523d-1855-4de6-b189-e8fd542accab', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:57')),
  ('49a234a2-086f-482d-9f03-9203b38428df', '1b9fd660-5881-451d-8947-b4910cedcf46', '5d77121d-6852-4ee6-bad0-65b1c8fb3cb1', true, '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'22:59'))
on conflict do nothing;

insert into public.recados (id, texto, autor_id, para, fixado, urgente, arquivado, criado_em) values
  ('ca2356d5-893b-400d-b79b-083afaaf4df7', 'Hoje temos 2 festas. A festa da noite (Miguel) tem 2 crianças com ALERGIA A AMENDOIM e 1 adulto celíaco. Separem tudo com etiqueta e não misturem utensílios!', '589c3a72-eb66-4f6b-bb42-241efec39830', 'cozinha', true, false, false, pg_temp.ts(-1,'18:00')),
  ('127a238c-5b19-459f-bfbd-b60d35dc3f82', 'Ricardo, a fritadeira 2 parou de novo. Precisamos do técnico ainda hoje, senão a festa da noite atrasa.', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', 'gerencia', false, true, false, pg_temp.ts(0,'09:15')),
  ('78f8ac01-5f9c-4da3-a5f6-b958a587435c', 'Chegaram aventais novos. Estão no armário do estoque, peguem um cada.', '589c3a72-eb66-4f6b-bb42-241efec39830', 'cozinha', false, false, false, pg_temp.ts(-2,'10:00')),
  ('d9081976-6771-4522-be96-d028eac1a071', 'Precisamos de mais panos de prato e de 2 luvas térmicas novas.', '31c084a3-7cf8-49d0-99f0-8402312e71ad', 'gerencia', false, false, false, pg_temp.ts(-1,'15:00'))
on conflict do nothing;

insert into public.recado_leituras (id, recado_id, funcionario_id, lido_em, criado_em) values
  ('889fd594-abe8-4759-b8ac-6fc97f9768f1', 'ca2356d5-893b-400d-b79b-083afaaf4df7', '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-1,'18:00'), pg_temp.ts(-1,'18:00')),
  ('ea177765-f412-4fd2-952e-70a849dc78a3', 'ca2356d5-893b-400d-b79b-083afaaf4df7', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'18:00'), pg_temp.ts(-1,'18:00')),
  ('6b2bd0b2-5f73-4a70-89bd-5e4b961b1c9e', 'ca2356d5-893b-400d-b79b-083afaaf4df7', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'18:00'), pg_temp.ts(-1,'18:00')),
  ('f09702e8-cbae-42a4-a794-aa4a04db77f6', '127a238c-5b19-459f-bfbd-b60d35dc3f82', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'09:15'), pg_temp.ts(0,'09:15')),
  ('7d12cf95-66c3-4f23-b261-bcece06c12ef', '78f8ac01-5f9c-4da3-a5f6-b958a587435c', '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-2,'10:00'), pg_temp.ts(-2,'10:00')),
  ('341c5950-9148-4881-83d9-8cf83620f4cc', '78f8ac01-5f9c-4da3-a5f6-b958a587435c', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-2,'10:00'), pg_temp.ts(-2,'10:00')),
  ('e7974b28-dc28-4daf-b724-de9068dee896', '78f8ac01-5f9c-4da3-a5f6-b958a587435c', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-2,'10:00'), pg_temp.ts(-2,'10:00')),
  ('ebe2ec95-6241-418e-a5f0-2f829364487e', '78f8ac01-5f9c-4da3-a5f6-b958a587435c', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(-2,'10:00'), pg_temp.ts(-2,'10:00')),
  ('cf37f7d6-5f0c-4f35-bf22-51ef2c4a45d4', '78f8ac01-5f9c-4da3-a5f6-b958a587435c', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-2,'10:00'), pg_temp.ts(-2,'10:00')),
  ('54df30b8-87d1-4020-bd1f-7fb5cdaa75f1', 'd9081976-6771-4522-be96-d028eac1a071', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(-1,'15:00'), pg_temp.ts(-1,'15:00')),
  ('6c2f8a6b-a9fa-4458-90ff-a932a6f55c38', 'd9081976-6771-4522-be96-d028eac1a071', '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-1,'15:00'), pg_temp.ts(-1,'15:00'))
on conflict do nothing;

insert into public.eventos (id, modulo, nivel, texto, funcionario_id, criado_em) values
  ('6b5c73b6-ecd5-485c-afda-64fcf4b240f6', 'turno', 'info', 'Dona Cida entrou no turno', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'07:30')),
  ('26d33e40-ac8a-4d1d-9800-390e0233509f', 'turno', 'info', 'Marlene entrou no turno', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'07:40')),
  ('9225d2f4-d5d2-48b6-bb54-9cb2482af1aa', 'turno', 'info', 'Zefa entrou no turno', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'07:50')),
  ('8a015a51-cb48-49ef-8703-269ab670765d', 'ocorrencias', 'info', 'Bruno registrou estrutura: Lâmpada queimada (Pode esperar)', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'07:55')),
  ('ac599f80-8e49-48fa-9188-204c41fbd210', 'turno', 'info', 'Bruno entrou no turno', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(0,'08:00')),
  ('69a00484-34e9-4ff2-b92d-343fbec121f2', 'temperaturas', 'ok', 'Marlene registrou Geladeira 4 portas: 3,2 °C', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:12')),
  ('67d87e2c-49bb-4b97-a83b-1bfc9a7ec77c', 'estoque', 'info', 'Marlene deu saída de 8 kg — Peito de frango', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:20')),
  ('d5a87b56-780b-4231-a646-26b011237f02', 'estoque', 'atencao', 'Rô deu saída de 12 un — Leite condensado 395 g', '16b81cfd-150e-47f7-bd73-2a08357e1540', pg_temp.ts(0,'08:35')),
  ('e4d1a6b9-edaa-4b71-9cb8-1b5b2f97b2f1', 'ocorrencias', 'atencao', 'Marlene registrou falta de ingrediente: Leite condensado 395 g (Hoje)', '31c084a3-7cf8-49d0-99f0-8402312e71ad', pg_temp.ts(0,'08:40')),
  ('960bf1cf-4272-477b-9c29-1f8fb1d0b1f3', 'turno', 'info', 'Kátia entrou no turno', 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', pg_temp.ts(0,'08:55')),
  ('b3bc7bd0-a616-4923-845b-01cf8adee2c4', 'ocorrencias', 'urgente', 'Zefa registrou equipamento com defeito: Fritadeira elétrica 2 (AGORA)', 'adabccfc-1620-45e8-84c1-9b2df9e80164', pg_temp.ts(0,'09:05')),
  ('67eecdd2-c868-4b49-8715-be7b19359576', 'ocorrencias', 'info', 'Dona Cida assumiu: Fritadeira elétrica 2', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'09:12')),
  ('8c37dd47-33b0-492c-9727-2635b0fd9db5', 'recados', 'atencao', 'Dona Cida deixou recado: “Ricardo, a fritadeira 2 parou de novo…”', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(0,'09:15')),
  ('b139640a-75b1-4bb9-84e1-fe26887b2ddf', 'ocorrencias', 'atencao', 'Kátia registrou limpeza / pragas: Barata (Hoje)', 'dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', pg_temp.ts(0,'09:20')),
  ('4b87cbdf-5071-44fb-8e75-a4ff78ff7755', 'ocorrencias', 'ok', 'Ricardo resolveu: Gelo (saco 5 kg) — Comprado / chegou', '589c3a72-eb66-4f6b-bb42-241efec39830', pg_temp.ts(-1,'18:05')),
  ('7acc9d2c-6db0-4920-97ce-978ff12003c0', 'utensilios', 'atencao', 'Bruno fez a contagem depois da festa — 8 quebrado(s), 5 sumido(s)', 'eef049b2-8165-4556-9247-f767d623496c', pg_temp.ts(-1,'20:30')),
  ('9ec0ef73-03cf-4a5f-b9cd-432781027401', 'checklists', 'ok', 'Dona Cida completou o checklist: Fechamento da cozinha', '712f8d74-d9c8-4bf5-adce-c55ba83fa833', pg_temp.ts(-1,'23:20'))
on conflict do nothing;

alter table public.estoque_movimentos enable trigger tg_mov_ins;

-- PINs (guardados criptografados)
insert into public.funcionario_pins (funcionario_id, pin_hash, verificador)
select id::uuid, crypt(pin, gen_salt('bf')), encode(digest(id || ':' || pin || ':borabora', 'sha256'), 'hex')
from (values
  ('589c3a72-eb66-4f6b-bb42-241efec39830', '1000'),
  ('712f8d74-d9c8-4bf5-adce-c55ba83fa833', '2000'),
  ('31c084a3-7cf8-49d0-99f0-8402312e71ad', '3001'),
  ('adabccfc-1620-45e8-84c1-9b2df9e80164', '3002'),
  ('eef049b2-8165-4556-9247-f767d623496c', '3003'),
  ('97984266-cc0f-4cbb-a109-f65b017d0993', '3004'),
  ('dbdde2ba-dac8-4dff-bc3c-8427d4784fa0', '3005'),
  ('dcb1356d-0cae-4053-af1a-c5987cf7d0ea', '3006'),
  ('16b81cfd-150e-47f7-bd73-2a08357e1540', '3007')
) v(id, pin)
on conflict (funcionario_id) do update set pin_hash = excluded.pin_hash, verificador = excluded.verificador;

insert into public.configuracoes (chave, valor) values
  ('nome_buffet', '"Buffet Bora Bora"'::jsonb),
  ('descanso_minutos', '3'::jsonb),
  ('identificacao_seg', '90'::jsonb)
on conflict (chave) do update set valor = excluded.valor;

-- FIM ✔
