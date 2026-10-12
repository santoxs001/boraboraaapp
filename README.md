# Cozinha Bora Bora

Sistema de controle de cozinha do **Buffet Bora Bora** (Pirituba, São Paulo).

- **Tablet da cozinha** (modo quiosque): ocorrências em 3 toques, estoque, validades, temperaturas,
  equipamentos, utensílios, checklists, festas do dia, receitas, recados e turno. Identificação por avatar + PIN.
- **Painel do gerente** (celular/computador): resumo, linha do tempo, relatórios com exportação CSV/Excel,
  planilha de temperaturas para fiscalização e todos os cadastros.
- **Supabase** (banco, login, tempo real, fotos) com regras de acesso no próprio banco (RLS).
- **Funciona offline**: guarda tudo no aparelho e sincroniza quando a internet volta.

👉 **Instalação passo a passo:** [LEIAME-INSTALACAO.md](LEIAME-INSTALACAO.md)

🧪 Para conhecer sem configurar nada: abra o `index.html` hospedado e toque em **Abrir demonstração**.

| Arquivo | Conteúdo |
|---|---|
| `index.html` | Sistema completo (HTML + CSS + JavaScript, sem build) |
| `sw.js`, `manifest.webmanifest`, `icone.svg` | Funcionamento offline e instalação como app |
| `supabase/schema.sql` | Tabelas, índices, funções, RLS, Realtime e Storage |
| `supabase/dados-exemplo.sql` | Dados de exemplo (gerado por `node scripts/gerar-dados-exemplo.mjs`) |
