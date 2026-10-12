// Gera supabase/dados-exemplo.sql a partir dos dados de exemplo do index.html
// (os mesmos do modo demonstração). Uso:  node scripts/gerar-dados-exemplo.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const raiz = join(dirname(fileURLToPath(import.meta.url)), '..');
const html = readFileSync(join(raiz, 'index.html'), 'utf8');
const seedSrc = html.slice(html.indexOf('/*SEED-INICIO*/'), html.indexOf('/*SEED-FIM*/'));
const hashSrc = html.match(/function hashUuid\(str\) \{[\s\S]*?\n\}/)[0];
const { SEED, hashUuid } = new Function(`${hashSrc}\n${seedSrc}\nreturn { SEED, hashUuid };`)();

const sql = s => ({ __sql: s });
const T = { id: hashUuid, d: n => sql(`pg_temp.d(${n})`), ts: (n, h) => sql(`pg_temp.ts(${n},'${h}')`), minAgora: 8 * 60 + 30 };
const { D, pins } = SEED(T);

const lit = v => {
  if (v === null || v === undefined) return 'null';
  if (v && v.__sql) return v.__sql;
  if (typeof v === 'number') return String(v);
  if (typeof v === 'boolean') return v ? 'true' : 'false';
  if (Array.isArray(v)) return `'{${v.join(',')}}'`;
  if (typeof v === 'object') return `'${JSON.stringify(v).replace(/'/g, "''")}'`;
  return `'${String(v).replace(/'/g, "''")}'`;
};
const ordem = ['funcionarios', 'fornecedores', 'ingredientes', 'equipamentos', 'utensilios', 'receitas', 'receita_ingredientes', 'opcoes_rapidas',
  'festas', 'festa_cardapio', 'festa_cronograma', 'turnos', 'ocorrencias', 'estoque_movimentos', 'validades', 'descartes', 'temperatura_horarios',
  'temperaturas', 'manutencao_planos', 'manutencoes', 'contagens', 'contagem_itens', 'checklists', 'checklist_itens', 'checklist_execucoes',
  'checklist_marcacoes', 'recados', 'recado_leituras', 'eventos'];

let out = `-- =====================================================================
--  BUFFET BORA BORA — DADOS DE EXEMPLO (para testar)
--  Rode DEPOIS do schema.sql. As datas são relativas ao dia de hoje.
--  Gerado por scripts/gerar-dados-exemplo.mjs — não edite à mão.
--
--  PINs de teste:
${D.funcionarios.map(f => `--    ${(f.apelido || f.nome).padEnd(10)} ${pins[f.id]}  (${f.perfil})`).join('\n')}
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

`;
for (const t of ordem) {
  const linhas = D[t] || [];
  if (!linhas.length) continue;
  const cols = [...new Set(linhas.flatMap(r => Object.keys(r)))];
  out += `insert into public.${t} (${cols.join(', ')}) values\n` +
    linhas.map(r => `  (${cols.map(c => lit(r[c])).join(', ')})`).join(',\n') + '\non conflict do nothing;\n\n';
}
out += `alter table public.estoque_movimentos enable trigger tg_mov_ins;

-- PINs (guardados criptografados)
insert into public.funcionario_pins (funcionario_id, pin_hash, verificador)
select id::uuid, crypt(pin, gen_salt('bf')), encode(digest(id || ':' || pin || ':borabora', 'sha256'), 'hex')
from (values
${Object.entries(pins).map(([id, pin]) => `  ('${id}', '${pin}')`).join(',\n')}
) v(id, pin)
on conflict (funcionario_id) do update set pin_hash = excluded.pin_hash, verificador = excluded.verificador;

insert into public.configuracoes (chave, valor) values
${D.configuracoes.map(c => `  (${lit(c.chave)}, ${lit(JSON.stringify(c.valor))}::jsonb)`).join(',\n')}
on conflict (chave) do update set valor = excluded.valor;

-- FIM ✔
`;
writeFileSync(join(raiz, 'supabase', 'dados-exemplo.sql'), out);
console.log('supabase/dados-exemplo.sql gerado:', Object.fromEntries(ordem.map(t => [t, (D[t] || []).length])));
