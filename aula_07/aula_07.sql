-- ============================================================================
-- AULA 07 - COMBINANDO DADOS COM JOINs: JUNÇÕES COM AGREGAÇÃO (MySQL / MariaDB)
-- Temas: JOIN combinado com funções de agregação (COUNT, SUM, AVG), GROUP BY
--        sobre colunas de outras tabelas, rankings com ORDER BY + LIMIT,
--        filtragem de grupos com HAVING, esquema estrela com 2, 3 e 4 tabelas
--        (a nova dimensão dim_calendario), LEFT JOIN + agregação (COUNT(*) ×
--        COUNT(coluna), COALESCE e IFNULL para tratar NULL).
-- Roteiro para montar qualquer consulta desta aula, em 3 passos:
--   1) escreva o JOIN e olhe as linhas;
--   2) troque as colunas por uma função de agregação;
--   3) acrescente GROUP BY (e depois ORDER BY, LIMIT, HAVING).
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto, dim_calendario e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. REVISÃO: OS DOIS INGREDIENTES DESTA AULA
-- ============================================================================

-- Nesta aula não há estrutura nova de JOIN: vamos COMBINAR o que já foi
-- aprendido — o JOIN (aula 05) com a agregação e o GROUP BY (aula 04).

-- DESCRIBE: estrutura da dimensão de produtos — as consultas de subcategoria
-- desta aula usam as colunas id_produto, nome_produto e subcategoria.
DESCRIBE dim_produto;

-- Revisão do JOIN (aula 05): cada venda rotulada com o canal da sua loja.
-- LIMIT 5 entrega apenas uma amostra das linhas combinadas.
-- Resultado esperado: 5 linhas.
SELECT f.id_venda, f.valor_total, l.canal
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
LIMIT 5;

-- Revisão do GROUP BY (aula 04): quantas vendas por loja, usando a chave
-- id_loja direto da tabela de fatos, SEM join.
-- Resultado esperado: 29 linhas (a loja 30 não vendeu nada).
-- O objetivo da aula: trocar o número da loja pelo NOME — juntando os dois
-- conceitos (JOIN + GROUP BY) nas consultas seguintes.
SELECT id_loja, COUNT(*) AS qtd_vendas
FROM fato_vendas
GROUP BY id_loja;

-- ============================================================================
-- 2. JOIN + AGREGAÇÃO: AGRUPANDO POR COLUNAS DE OUTRA TABELA
-- ============================================================================

-- PASSO 1: o JOIN sozinho. Cada venda aparece com o canal da loja — repare
-- que a coluna "canal" se REPETE nas linhas. É sobre ela que o GROUP BY vai
-- agrupar no passo seguinte.
-- Resultado esperado: 5 linhas.
SELECT l.canal, f.valor_total
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
LIMIT 5;

-- PASSOS 2 e 3: valor_total vira SUM(valor_total) e entra o GROUP BY l.canal.
-- O novo da aula está aqui: agrupar por uma coluna que só existe na TABELA
-- LIGADA pelo JOIN.
-- Resultado esperado: 3 linhas (Online, App e Física) com a receita de cada canal.
SELECT l.canal, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.canal;

-- Mais de uma função de agregação na mesma consulta: quantidade de vendas,
-- receita somada e ticket médio (ROUND, aula 04) — uma coluna por função.
SELECT l.canal,
       COUNT(*)                  AS qtd_vendas,
       SUM(f.valor_total)        AS receita,
       ROUND(AVG(f.valor_total), 2) AS ticket_medio
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.canal;

-- Mesmo padrão, outra coluna da dimensão: receita por região.
-- Experimente: troque l.regiao por l.estado.
SELECT l.regiao, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.regiao;

-- Versão completa da consulta anterior: três agregações de uma vez e o
-- ranking já no ORDER BY (receita da maior para a menor).
SELECT l.regiao,
       COUNT(*)                  AS qtd_vendas,
       SUM(f.valor_total)        AS receita,
       ROUND(AVG(f.valor_total), 2) AS ticket_medio
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.regiao
ORDER BY receita DESC;

-- Mesmo padrão na dimensão de produtos: receita por subcategoria.
-- Resultado esperado: 18 linhas.
SELECT p.subcategoria, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
GROUP BY p.subcategoria;

-- Duas medidas por subcategoria: SUM(quantidade) soma as unidades vendidas;
-- COUNT(DISTINCT ...) conta quantos produtos DIFERENTES venderam (aula 04),
-- sem repetir quem vendeu mais de uma vez.
SELECT p.subcategoria,
       SUM(f.quantidade)             AS unidades_vendidas,
       COUNT(DISTINCT p.id_produto)  AS produtos_diferentes
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
GROUP BY p.subcategoria;

-- ============================================================================
-- 3. RANKINGS: ORDER BY + LIMIT DEPOIS DO JOIN
-- ============================================================================

-- Partindo da receita por subcategoria e acrescentando ORDER BY + LIMIT:
-- as 5 subcategorias com maior receita.
SELECT p.subcategoria, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
GROUP BY p.subcategoria
ORDER BY receita DESC
LIMIT 5;

-- Top 5 lojas por receita, agora com o NOME em vez do número.
-- Dica: l.nome_loja também entra no GROUP BY — regra de ouro da aula 04
-- (toda coluna "comum" do SELECT precisa estar no GROUP BY).
SELECT l.nome_loja, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.id_loja, l.nome_loja
ORDER BY receita DESC
LIMIT 5;

-- Top 5 clientes por valor gasto.
-- Detalhe: o INNER JOIN deixa de fora as vendas sem cliente — no fim da
-- aula, o LEFT JOIN vai revelar quem ficou de fora.
SELECT c.nome, SUM(f.valor_total) AS gasto_total
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c ON f.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY gasto_total DESC
LIMIT 5;

-- Top 5 produtos mais vendidos, em unidades.
SELECT p.nome_produto, SUM(f.quantidade) AS unidades
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
GROUP BY p.id_produto, p.nome_produto
ORDER BY unidades DESC
LIMIT 5;

-- WHERE entra no ranking: ele filtra ANTES de agrupar (aula 04) — só vendas
-- entregues entram na soma das unidades.
SELECT p.nome_produto, SUM(f.quantidade) AS unidades
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
WHERE f.status_pedido = 'Entregue'
GROUP BY p.id_produto, p.nome_produto
ORDER BY unidades DESC
LIMIT 5;

-- ============================================================================
-- 4. HAVING DEPOIS DO JOIN
-- ============================================================================

-- Ponto de partida: quantas compras cada cliente fez? GROUP BY + COUNT, agora
-- com o nome do cliente, já em formato de ranking (top 5).
SELECT c.nome, COUNT(*) AS compras
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c ON f.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY compras DESC
LIMIT 5;

-- Trocando o LIMIT por HAVING: só clientes com MAIS DE 40 compras.
-- HAVING filtra os GRUPOS depois da contagem (o WHERE filtra linhas antes).
-- Resultado esperado: 47 clientes.
SELECT c.nome, COUNT(*) AS compras
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c ON f.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
HAVING COUNT(*) > 40
ORDER BY compras DESC;

-- HAVING com SUM: subcategorias com receita acima de R$ 1 milhão.
-- Resultado esperado: 2 linhas (Informática e Celulares).
SELECT p.subcategoria, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_produto AS p ON f.id_produto = p.id_produto
GROUP BY p.subcategoria
HAVING SUM(f.valor_total) > 1000000;

-- WHERE e HAVING juntos: entre as vendas de 2025 (filtro de LINHAS, antes),
-- quais lojas passaram de 300 vendas (filtro de GRUPOS, depois)?
SELECT l.nome_loja, COUNT(*) AS qtd_vendas
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
WHERE f.data_venda BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY l.id_loja, l.nome_loja
HAVING COUNT(*) > 300
ORDER BY qtd_vendas DESC;

-- ============================================================================
-- 5. ESQUEMA ESTRELA: DE 2 ATÉ 4 TABELAS NA MESMA CONSULTA
-- ============================================================================

-- A fato_vendas fica no CENTRO da estrela; cada dimensão é uma "ponta".
-- Cada INNER JOIN novo liga mais uma dimensão pela sua chave.

-- Duas colunas da MESMA dimensão como critério de agrupamento: receita por
-- região e, dentro de cada região, por canal.
SELECT l.regiao, l.canal, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
GROUP BY l.regiao, l.canal
ORDER BY l.regiao, receita DESC;

-- DESCRIBE: estrutura da nova ponta da estrela — o calendário guarda ano,
-- trimestre e a marcação de fim de semana, ligados à venda pela chave id_data.
DESCRIBE dim_calendario;

-- Uma nova dimensão: receita por ano.
-- Resultado esperado: 3 linhas (2023, 2024 e 2025).
SELECT d.ano, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_calendario AS d ON f.id_data = d.id_data
GROUP BY d.ano
ORDER BY d.ano;

-- Desdobrando o calendário: receita por ano E trimestre.
SELECT d.ano, d.trimestre, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_calendario AS d ON f.id_data = d.id_data
GROUP BY d.ano, d.trimestre
ORDER BY d.ano, d.trimestre;

-- Ainda uma coluna só do calendário: vendas em fim de semana (1) x dias
-- úteis (0).
SELECT d.fim_de_semana, COUNT(*) AS qtd_vendas, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_calendario AS d ON f.id_data = d.id_data
GROUP BY d.fim_de_semana;

-- Duas dimensões ao mesmo tempo (3 tabelas no total): receita por canal em
-- cada ano.
SELECT d.ano, l.canal, SUM(f.valor_total) AS receita
FROM fato_vendas AS f
INNER JOIN dim_loja AS l ON f.id_loja = l.id_loja
INNER JOIN dim_calendario AS d ON f.id_data = d.id_data
GROUP BY d.ano, l.canal
ORDER BY d.ano, l.canal;

-- A estrela completa: 4 tabelas na mesma consulta (fato + 3 dimensões).
-- Cada venda aparece com loja, cliente e produto; as chaves id_loja,
-- id_cliente e id_produto fazem as três ligações. Consulta de DETALHE:
-- sem GROUP BY, cada linha do resultado é uma venda.
SELECT f.id_venda, f.valor_total, l.nome_loja, c.nome, p.nome_produto
FROM fato_vendas AS f
INNER JOIN dim_loja AS l
ON f.id_loja = l.id_loja
INNER JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
INNER JOIN dim_produto AS p
ON f.id_produto = p.id_produto;

-- Detalhe com filtro na dimensão: as compras de uma cliente específica
-- (3 tabelas). Nem toda consulta com JOIN precisa de GROUP BY — aqui o
-- interesse é ver as linhas; o ORDER BY organiza a lista por cliente.
SELECT f.id_venda, f.valor_total, f.id_cliente, c.nome, p.nome_produto
FROM fato_vendas AS f
INNER JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
INNER JOIN dim_produto AS p
ON f.id_produto = p.id_produto
WHERE c.nome = 'Brenda Cassiano'
ORDER BY f.id_cliente;

-- ============================================================================
-- 6. LEFT JOIN + AGREGAÇÃO: QUEM NÃO TEM PAR TAMBÉM APARECE
-- ============================================================================

-- Com INNER JOIN, quem não vendeu nada desaparece da lista. Com LEFT JOIN, a
-- tabela da ESQUERDA (a do FROM) aparece inteira — e as colunas da direita
-- voltam NULL para quem não tem par.

-- Quantas vendas fez cada loja? Comparando COUNT(*) com COUNT(coluna da
-- direita) — resultado esperado: a "Loja Aracaju", que não vendeu nada, no
-- topo da lista:
--   COUNT(*)          devolve 1 (conta a linha "vazia" do LEFT JOIN) -> ERRADO!
--   COUNT(f.id_venda) devolve 0 (ignora NULL)                       -> CERTO!
SELECT l.nome_loja,
       COUNT(*)           AS errado,
       COUNT(f.id_venda)  AS correto
FROM dim_loja AS l
LEFT JOIN fato_vendas AS f ON l.id_loja = f.id_loja
GROUP BY l.id_loja, l.nome_loja
ORDER BY correto
LIMIT 3;

-- SUM de quem não tem vendas é NULL. COALESCE(valor, substituto) troca o
-- NULL por zero — resultado esperado: a Loja Aracaju com receita 0.
SELECT l.nome_loja,
       COALESCE(SUM(f.valor_total), 0) AS receita
FROM dim_loja AS l
LEFT JOIN fato_vendas AS f ON l.id_loja = f.id_loja
GROUP BY l.id_loja, l.nome_loja
ORDER BY receita
LIMIT 3;

-- Mesmo padrão para clientes: quantas compras cada cliente fez, incluindo
-- quem nunca comprou — resultado esperado: 5 clientes com 0 compras.
SELECT c.nome, COUNT(f.id_venda) AS compras
FROM dim_cliente AS c
LEFT JOIN fato_vendas AS f ON c.id_cliente = f.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY compras
LIMIT 5;

-- Rótulo legível para o anti-join da aula 05: as vendas SEM cliente
-- (LEFT JOIN + IS NULL) ganham o texto 'Cliente não identificado' no lugar
-- do nome NULL.
SELECT f.id_venda, COALESCE(c.nome, 'Cliente não identificado') as cliente
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE f.id_cliente IS NULL;

-- Mesma consulta com IFNULL: no MySQL/MariaDB, IFNULL(a, b) é o atalho para
-- o caso de DUAS opções e equivale ao COALESCE(a, b). O COALESCE é padrão
-- SQL e aceita uma lista de alternativas, devolvendo a primeira não nula.
SELECT f.id_venda, IFNULL(c.nome, 'Cliente não identificado') as cliente
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE f.id_cliente IS NULL;

