-- ============================================================================
-- AULA 04 - FUNÇÕES DE AGREGAÇÃO E AGRUPAMENTO (MySQL / MariaDB)
-- Temas: funções de agregação (COUNT, SUM, AVG, MAX, MIN), valores únicos
--        com DISTINCT, arredondamento com ROUND, agrupamento com GROUP BY,
--        filtragem de grupos com HAVING (WHERE × HAVING) e formatação de
--        números e datas (FORMAT, CONCAT, REPLACE, DATE_FORMAT).
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. AGREGAÇÃO REVISITADA: COUNT
-- ============================================================================

-- COUNT(*): conta QUANTAS linhas a tabela tem — aqui, o total de clientes
-- cadastrados. Já vimos COUNT na aula 03 (seção 7); nesta aula ele passa a
-- ser combinado com GROUP BY para gerar contagens POR GRUPO.
SELECT COUNT(*) FROM dim_cliente;

-- COUNT + WHERE: conta apenas as linhas que passam pelo filtro.
-- AS cria o ALIAS da coluna calculada: no resultado, a coluna aparece com o
-- nome legível "total_clientes_SP" em vez de "COUNT(*)".
SELECT COUNT(*) AS total_clientes_SP
FROM dim_cliente WHERE estado = 'SP';

-- ============================================================================
-- 2. SUM: SOMA DE UMA COLUNA
-- ============================================================================

-- SUM(coluna): soma os valores de TODAS as linhas — aqui, a receita total
-- (a soma de todas as vendas da loja). Valores NULL são ignorados pela função.
SELECT SUM(valor_total) AS receita_total FROM fato_vendas;

-- SUM + WHERE: a agregação respeita o filtro — soma apenas as vendas cujo
-- status do pedido é 'Devolvido'.
SELECT SUM(valor_total) AS receita_total
FROM fato_vendas
WHERE status_pedido = 'Devolvido';

-- DESCRIBE: mostra a estrutura da fato_vendas — as consultas seguintes usam
-- as colunas status_pedido e data_venda, que ficam visíveis aqui.
DESCRIBE fato_vendas;

-- SUM com filtro de PERÍODO: receita do ano de 2025.
-- O intervalo >= 2025-01-01 E < 2026-01-01 cobre o ano INTEIRO, do primeiro
-- segundo de janeiro ao último de dezembro — sem depender de BETWEEN e sem
-- deixar de fora vendas do fim do ano.
SELECT SUM(valor_total) AS receita_total_2025
FROM fato_vendas
WHERE data_venda >= '2025-01-01'
AND data_venda < '2026-01-01';

-- ============================================================================
-- 3. AVG (MÉDIA) e ROUND (ARREDONDAMENTO)
-- ============================================================================

-- AVG(coluna): média aritmética dos valores — aqui, o TICKET MÉDIO (valor
-- médio por venda). Sem tratamento, AVG retorna muitas casas decimais.
SELECT AVG(valor_total) AS ticket_medio FROM fato_vendas;

-- ROUND(valor, casas): arredonda para o número de casas decimais indicado —
-- ROUND(..., 2) deixa o valor com 2 casas, formato padrão para dinheiro.
SELECT ROUND(AVG(valor_total), 2) AS ticket_medio FROM fato_vendas;

-- ============================================================================
-- 4. MAX e MIN: MAIOR E MENOR VALOR
-- ============================================================================

-- MAX/MIN: maior e menor valor da coluna. Várias funções de agregação podem
-- aparecer na MESMA consulta — uma coluna de resultado para cada uma.
SELECT MAX(valor_total) AS maior_venda,
MIN(valor_total) AS menor_venda FROM fato_vendas;

-- ============================================================================
-- 5. COUNT(DISTINCT ...): CONTAGEM DE VALORES ÚNICOS
-- ============================================================================

-- DISTINCT dentro do COUNT elimina as REPETIÇÕES antes de contar: o
-- resultado é quantos clientes DIFERENTES já compraram — quem comprou mais
-- de uma vez entra na contagem uma única vez.
SELECT COUNT(DISTINCT id_cliente) AS clientes_que_compraram
FROM fato_vendas;

-- ============================================================================
-- 6. GROUP BY: AGRUPAMENTO
-- ============================================================================

-- GROUP BY: divide as linhas em GRUPOS e aplica a função de agregação em
-- cada grupo — o resultado tem 1 linha por grupo. Aqui: 1 linha por estado,
-- com a contagem de clientes daquele estado.
-- Regra prática: toda coluna "comum" do SELECT precisa estar no GROUP BY.
-- ORDER BY aceita o ALIAS da coluna calculada (quantidade_clientes) e mais
-- de uma chave de ordenação: primeiro pela contagem (DESC) e, em caso de
-- empate, pelo estado em ordem alfabética (ASC). LIMIT 5 entrega o TOP 5.
SELECT estado, COUNT(*) AS quantidade_clientes
FROM dim_cliente
GROUP BY estado
ORDER BY quantidade_clientes DESC, estado ASC
LIMIT 5;

-- Mesma lógica aplicada à tabela de fatos: receita (soma das vendas) por
-- loja, do TOP 5. O agrupamento usa o id da loja; para exibir o NOME da loja
-- em vez do id, o caminho é um JOIN com dim_loja — próximo passo natural do
-- curso (aula de junções).
SELECT id_loja, SUM(valor_total) AS receita
FROM fato_vendas
GROUP BY id_loja
ORDER BY receita DESC
LIMIT 5;

-- ============================================================================
-- 7. WHERE × HAVING: FILTRO ANTES E DEPOIS DO AGRUPAMENTO
-- ============================================================================

-- Diferença-chave da aula:
--   WHERE   -> filtra LINHAS ANTES do agrupamento (só entra no grupo o que
--              passa pelo filtro);
--   HAVING  -> filtra GRUPOS DEPOIS da agregação (só aparece o grupo que
--              atende à condição). Por isso o HAVING trabalha com funções de
--              agregação (COUNT, SUM...) e o WHERE, não.
-- Consulta: estados com MAIS DE 15 clientes do gênero feminino.
SELECT estado, COUNT(*) AS quantidade_clientes
FROM dim_cliente
WHERE genero = 'Feminino'
GROUP BY estado
HAVING  COUNT(*) > 15;

-- DESCRIBE: confirma a coluna email de dim_cliente, usada na consulta seguinte.
DESCRIBE dim_cliente;

-- Filtros combinados: o WHERE agora exige gênero feminino E e-mail
-- preenchido (<> é o "diferente de", visto na aula 03) ANTES do agrupamento;
-- o HAVING continua filtrando os grupos DEPOIS da contagem.
-- Detalhe: comparação com NULL retorna desconhecido, então clientes com
-- email NULL também ficam de fora (aula 03, seção 9).
SELECT estado, COUNT(*) AS quantidade_clientes
FROM dim_cliente
WHERE genero = 'Feminino' AND email <> ''
GROUP BY estado
HAVING  COUNT(*) > 15;

-- ============================================================================
-- 8. FORMATAÇÃO: CONCAT, FORMAT, REPLACE e DATE_FORMAT
-- ============================================================================

-- CONCAT: junta textos em um só — aqui, o prefixo do real + o valor.
-- FORMAT(número, 2, 'pt_BR'): arredonda para 2 casas e formata no padrão
-- brasileiro, com milhar em "." e decimal em "," (ex.: 1.234.567,89).
-- FORMAT devolve TEXTO — por isso o CONCAT consegue colar o 'R$ ' na frente.
-- HAVING com SUM: mantém só as lojas cuja receita somada passa de 300.000.
SELECT id_loja,
CONCAT('R$ ', FORMAT(SUM(valor_total), 2, 'pt_BR')) AS receita
FROM fato_vendas
GROUP BY id_loja
HAVING SUM(valor_total) > 300000;

-- FORMAT sem o parâmetro de locale usa o padrão americano: 1,234,567.89
-- (milhar com vírgula, decimal com ponto). Para virar padrão brasileiro é
-- preciso trocar "." por "," e "," por "." ao mesmo tempo — e não dá para
-- trocar direto, porque a primeira substituição destruiria a segunda.
-- O truque clássico usa um caractere temporário '@' como ponte:
--   1º REPLACE: '.' -> '@'   (1,234@56)
--   2º REPLACE: ',' -> '.'   (1.234@56)
--   3º REPLACE: '@' -> ','   (1.234,56)
-- Curiosidade de sintaxe: 'as' minúsculo funciona igual a AS.
SELECT id_loja,
CONCAT('R$ ', REPLACE(REPLACE(REPLACE(FORMAT(SUM(valor_total),2),'.', '@'), ',','.'),'@',',')) as receita
FROM fato_vendas
GROUP BY id_loja
HAVING SUM(valor_total) > 300000;

-- DATE_FORMAT(data, máscara): converte a data em TEXTO no formato pedido.
-- Máscara: %d = dia (2 dígitos), %m = mês, %Y = ano com 4 dígitos — do
-- padrão do banco (2025-03-15) para o brasileiro (15/03/2025).
-- LIMIT 5: apenas uma amostra, sem carregar a tabela inteira.
SELECT id_produto, DATE_FORMAT(data_venda, '%d/%m/%Y') AS data_venda
FROM fato_vendas
LIMIT 5;
