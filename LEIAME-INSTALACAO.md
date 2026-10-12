# Cozinha Bora Bora — Instalação passo a passo

Sistema de controle de cozinha do **Buffet Bora Bora** (Pirituba, São Paulo).
Funciona no tablet da cozinha (modo quiosque) e no celular ou computador do gerente.

**Arquivos**

| Arquivo | Para que serve |
|---|---|
| `index.html` | O sistema inteiro: tablet e painel do gerente |
| `sw.js` | Deixa o sistema abrir mesmo sem internet |
| `manifest.webmanifest`, `icone.svg` | Ícone e "instalar como app" |
| `supabase/schema.sql` | Cria o banco: tabelas, índices, permissões (RLS), tempo real e fotos |
| `supabase/dados-exemplo.sql` | Dados de exemplo de um buffet infantil para testar (opcional) |
| `scripts/gerar-dados-exemplo.mjs` | Gera de novo o `dados-exemplo.sql` (só para quem mexer no código) |

> **Quer só conhecer?** Abra o `index.html` hospedado (passo 5) e toque em
> **🧪 Abrir demonstração**. Ele funciona sem Supabase e com dados de exemplo.
> Os PINs aparecem na própria tela.

---

## 1. Criar o projeto no Supabase (grátis)

1. Entre em <https://supabase.com> e crie uma conta (pode usar o GitHub ou o Google).
2. Clique em **New project**.
   - **Name:** `borabora-cozinha`
   - **Database Password:** crie uma senha forte e **guarde**.
   - **Region:** `South America (São Paulo)`.
3. Espere uns 2 minutos até o projeto ficar pronto.

## 2. Criar o banco (colar o SQL)

1. No menu da esquerda, abra **SQL Editor** e clique em **New query**.
2. Abra o arquivo `supabase/schema.sql`, copie **tudo**, cole no editor e clique em **Run**.
   Deve aparecer "Success. No rows returned".
3. *(Opcional, para testar)* Faça o mesmo com `supabase/dados-exemplo.sql`.
   Ele cria 9 funcionários, festas de hoje e amanhã, estoque, temperaturas etc.
   Os PINs de teste estão escritos no começo do arquivo (gerente Ricardo = `1000`).

> Os dois arquivos podem ser rodados de novo sem problema.
> Para começar do zero depois dos testes, veja o comando `truncate` no começo do `dados-exemplo.sql`.

## 3. Bloquear cadastro de estranhos

Em **Authentication → Sign In / Providers** (ou **Authentication → Settings**), **desligue
"Allow new users to sign up"**. Só você vai criar as contas.

Mesmo que alguém consiga criar uma conta, ela não vê nada: o banco só libera quem
for tablet cadastrado ou funcionário ligado a um login (passo 6).

## 4. Pegar as chaves e colocar no `index.html`

1. Vá em **Project Settings → API** (ou **Data API / API Keys**).
2. Copie:
   - **Project URL** (ex.: `https://abcdefghijk.supabase.co`)
   - A chave **anon public** (começa com `eyJ…`) ou a **publishable** (começa com `sb_publishable_…`).
     ⚠️ **Nunca** use a chave `service_role` / `secret`.
3. Abra o `index.html` num editor de texto (Bloco de Notas serve) e procure, perto do começo do `<script>`:

   ```js
   const CONFIG = {
     SUPABASE_URL: '',        // ex.: 'https://abcdefghijk.supabase.co'
     SUPABASE_ANON_KEY: '',   // chave "anon public" (ou "publishable")
   };
   ```

   Cole os valores entre as aspas e salve.

> Se deixar em branco, o sistema pergunta a URL e a chave na primeira vez que abrir
> em cada aparelho. É útil para testar, mas preenchendo no arquivo você não precisa
> digitar em cada aparelho.

## 5. Hospedar os arquivos (o sistema precisa de endereço **https**)

Qualquer hospedagem de site estático serve. As mais simples:

**Opção A — GitHub Pages (este repositório já está no GitHub)**
1. No GitHub, abra o repositório → **Settings → Pages**.
2. Em **Branch**, escolha `main` e a pasta `/ (root)` → **Save**.
3. Em 1 ou 2 minutos o endereço aparece: `https://SEU-USUARIO.github.io/borabora-app/`.

**Opção B — Netlify Drop (sem GitHub)**
1. Entre em <https://app.netlify.com/drop>.
2. Arraste a pasta com `index.html`, `sw.js`, `manifest.webmanifest` e `icone.svg`.
3. Pronto: ele mostra o endereço (dá para trocar o nome nas configurações).

Envie **os 4 arquivos juntos**. O `sw.js` é o que faz o tablet abrir mesmo quando reinicia sem internet.

## 6. Criar as contas de acesso

Você vai criar **2 tipos de conta** em **Authentication → Users → Add user → Create new user**.
Marque **Auto Confirm User**.

### 6.1 Conta do tablet (uma por tablet)
- E-mail: por exemplo `tablet@buffetborabora.com.br` (não precisa existir de verdade)
- Senha: uma senha forte. Só você precisa saber.

Depois, no **SQL Editor**, rode (trocando o e-mail):

```sql
insert into public.dispositivos (user_id, nome)
select id, 'Tablet da cozinha' from auth.users where email = 'tablet@buffetborabora.com.br';
```

### 6.2 Sua conta de gerente (e de quem mais for usar pelo celular)
- Crie o usuário com **seu e-mail de verdade** e uma senha.
- Ligue o login ao seu cadastro de funcionário:

**Se você rodou os dados de exemplo**, ligue ao "Ricardo" (o gerente de exemplo) e depois troque o nome dele no sistema:

```sql
update public.funcionarios
   set auth_user_id = (select id from auth.users where email = 'SEU-EMAIL@exemplo.com')
 where nome = 'Ricardo Almeida';
```

**Se não rodou os exemplos**, crie você mesmo como gerente, já com o PIN:

```sql
with novo as (
  insert into public.funcionarios (nome, apelido, funcao, perfil, avatar, cor, auth_user_id)
  select 'Seu Nome', 'Seu apelido', 'Gerente de festas', 'gerente', '💼', '#3B82F6', id
    from auth.users where email = 'SEU-EMAIL@exemplo.com'
  returning id
)
insert into public.funcionario_pins (funcionario_id, pin_hash, verificador)
select id, extensions.crypt('1234', extensions.gen_salt('bf')),
       encode(extensions.digest(id::text || ':1234:borabora', 'sha256'), 'hex')
  from novo;
```
(troque `1234` pelo seu PIN, nos **dois** lugares)

O mesmo vale para um **líder de cozinha** que queira acompanhar pelo celular: crie o
usuário e rode o `update ... set auth_user_id` com o nome dele. O perfil (funcionário,
líder ou gerente) é o que está no cadastro.

## 7. Primeiro acesso e cadastros

1. No **seu celular**, abra o endereço do passo 5 e entre com seu e-mail e senha.
2. Toque em **☰ Menu → Cadastros** e cadastre:
   - **Funcionários**: nome, avatar, cor e perfil. Depois de salvar, abra de novo e toque em
     **🔑 Definir / trocar PIN** (4 números).
   - **Fornecedores** (com WhatsApp), **Ingredientes**, **Equipamentos** (marque "Registrar
     temperatura" nas geladeiras, freezers, câmara fria, estufa e banho-maria, com a faixa
     certa), **Utensílios**, **Receitas** (ingredientes por porção), **Checklists**,
     **Horários de temperatura** e **Festas**.
3. Em **☰ Menu → Ativar avisos no celular**, toque em **Permitir**. Assim as
   ocorrências **AGORA** e os recados chegam com som e notificação.
4. No Chrome do celular, use **⋮ → Adicionar à tela inicial / Instalar app**. Vira um app
   com ícone, e os avisos funcionam melhor.

> **Sobre os avisos no celular:** eles chegam na hora enquanto o painel está aberto ou
> rodando em segundo plano como app instalado. Para receber com o celular bloqueado e o
> app totalmente fechado (push de verdade), é preciso uma configuração extra no Supabase.
> Isso ficou combinado para uma segunda etapa.

---

## 8. Deixar o tablet em modo quiosque (Android)

### Configuração do tablet
1. **Configurações → Tela → Tempo limite da tela**: o maior possível. O sistema também
   pede para a tela não apagar (Wake Lock) enquanto está aberto.
2. Deixe o tablet **sempre na tomada**, de preferência num suporte de parede na horizontal.
3. **Configurações → Bateria**: desligue a economia de energia para o navegador ou o app quiosque.
4. Conecte no Wi-Fi da cozinha.

### Opção A — Fully Kiosk Browser (recomendado)
App gratuito da Play Store, feito para tablet fixo na parede. A versão PLUS é paga e opcional.
1. Instale **Fully Kiosk Browser** pela Play Store.
2. Em **Settings → Web Content Settings → Start URL**, coloque o endereço do passo 5.
3. Ligue:
   - **Web Browsing Settings → Enable JavaScript / Local Storage / Web Notifications** (vêm ligados)
   - **Device Management → Keep Screen On** ✔
   - **Fullscreen Mode** ✔ (some a barra do navegador)
   - **Web Auto Reload → Reload on Internet Reconnect** ✔
   - **Device Management → Launch on Boot** ✔ (abre sozinho quando o tablet liga)
   - *(PLUS)* **Kiosk Mode** ✔: trava o tablet só no sistema, com senha de saída
4. Abra o sistema, entre com a **conta do tablet** (passo 6.1) e pronto.

### Opção B — Só com o Chrome (sem instalar nada)
1. Abra o endereço no **Chrome** do tablet e entre com a conta do tablet.
2. **⋮ → Adicionar à tela inicial → Instalar**. O app abre em tela cheia, sem barra.
3. Trave o tablet no app com a **Fixação de tela**:
   **Configurações → Segurança → Fixar app** (ou "Fixação de tela") → ligar.
   Abra o app, toque no botão de **apps recentes**, toque no ícone do app → **Fixar**.
   Para soltar: segure **Voltar + Recentes** ao mesmo tempo.

### No dia a dia do tablet
- **Toque na tela** para sair do descanso (relógio, festas do dia e alertas).
- Para registrar algo: toque no problema → no item → na urgência → **avatar + PIN**.
- **⚙️** no canto (precisa PIN de líder): som liga/desliga, tela cheia, sincronizar,
  desconectar o tablet (este último pede o PIN do gerente).
- Se a internet cair, aparece **🔴 Sem internet · N guardado(s)**. Pode continuar usando:
  tudo sobe sozinho quando a internet voltar.

---

## Quem pode fazer o quê

| Ação | Funcionário | Líder | Gerente |
|---|:-:|:-:|:-:|
| Registrar ocorrência, temperatura, validade, descarte, checklist, contagem, recado, entrada/saída | ✔ | ✔ | ✔ |
| Assumir e resolver ocorrências, dar entrada e saída de estoque | ✔ | ✔ | ✔ |
| Corrigir o **próprio** registro nos primeiros 30 minutos | ✔ | ✔ | ✔ |
| Editar ou apagar registros dos outros, reabrir ocorrência, mudar urgência | | ✔ | ✔ |
| Contagem de estoque (ajuste), aprovar contagem de utensílios | | ✔ | ✔ |
| Cadastrar ingredientes, receitas, equipamentos, utensílios, fornecedores, manutenção | | ✔ | ✔ |
| Funcionários e PINs, checklists, festas, horários de temperatura, configurações | | | ✔ |

Essas regras valem **no banco de dados** (RLS), não só na tela. No tablet, cada ação
envia uma sessão curta criada pelo PIN, e o banco confere quem é a pessoa e qual o perfil dela.
Depois de 5 PINs errados, aquela pessoa fica bloqueada por 5 minutos.

## Segurança: resumo honesto
- Os PINs ficam criptografados (bcrypt) numa tabela que o app não consegue ler.
- Para conferir o PIN **sem internet**, o tablet guarda um código derivado do PIN.
  Como o PIN tem só 4 números, alguém com acesso técnico ao tablet conseguiria descobri-lo.
  Para uma cozinha isso é aceitável, mas **não use o mesmo PIN da senha do banco**.
- A conta do tablet só funciona em conjunto com um PIN válido para gravar qualquer coisa.
- As fotos ficam num "bucket" público do Supabase, com endereço impossível de adivinhar.
  Não fotografe documentos.

## Problemas comuns

| Problema | Solução |
|---|---|
| "Esta conta não está liberada no sistema" | Faltou o passo 6 (dispositivo ou `auth_user_id`). |
| "Sem permissão para isso" | O perfil da pessoa não permite (veja a tabela acima). |
| Erro ao entrar falando de `fn_quem_sou` | O `schema.sql` não foi rodado, ou deu erro. Rode de novo. |
| Ninguém aparece na tela de PIN | Cadastre funcionários e defina os PINs (passo 7). |
| A tela do tablet apaga | Use o Fully Kiosk (Keep Screen On) ou aumente o tempo de tela do Android. |
| Mudei o `index.html` e o tablet não atualizou | Toque em ⚙️ → **Recarregar o sistema**. |
| Registro com "⚠" no indicador de conexão | Toque no indicador: mostra o que o servidor recusou, com **Tentar de novo** ou **Descartar**. |
