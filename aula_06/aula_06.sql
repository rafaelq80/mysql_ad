-- ============================================================================
-- AULA 06 - JUNÇÕES DE TABELAS: JOINs (MySQL / MariaDB)
-- Temas: INNER JOIN (só linhas com correspondência nos dois lados), LEFT JOIN
--        e RIGHT JOIN (preserva um dos lados mesmo sem par), ANTI-JOIN com
--        IS NULL (encontrar as linhas sem correspondência) e simulação do
--        FULL OUTER JOIN com UNION (o MySQL não tem esse comando pronto).
--        Extras: alias de tabela com AS e filtro usando colunas de qualquer
--        tabela da junção.
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. CONHECENDO AS TABELAS QUE SERÃO JUNTADAS
-- ============================================================================

-- DESCRIBE: mostra a estrutura de cada tabela (colunas e tipos). O passo
-- anterior a qualquer JOIN é descobrir as CHAVES DE JUNÇÃO:
--   fato_vendas.id_loja    -> dim_loja.id_loja       (qual loja fez a venda)
--   fato_vendas.id_cliente -> dim_cliente.id_cliente (qual cliente comprou)
-- A tabela de fatos guarda só os IDs; os nomes e detalhes ficam nas
-- dimensões. O JOIN é o comando que reconstrói essa relação na hora da
-- consulta — e o DESCRIBE de dim_cliente confirma a coluna nome, usada em
-- quase todas as consultas desta aula.
DESCRIBE fato_vendas;
DESCRIBE dim_cliente;

-- ============================================================================
-- 2. INNER JOIN: SÓ O QUE TEM CORRESPONDÊNCIA NOS DOIS LADOS
-- ============================================================================

-- INNER JOIN: combina as linhas de DUAS tabelas pela condição do ON — aqui,
-- quando o id_loja é IGUAL nas duas. O resultado tem 1 linha por venda, agora
-- com o nome da loja junto do valor. Lojas sem nenhuma venda NÃO aparecem
-- (sem par, não entra) — essa é a marca do INNER JOIN.
SELECT fato_vendas.id_venda, fato_vendas.valor_total, dim_loja.nome_loja
FROM fato_vendas INNER JOIN dim_loja
ON fato_vendas.id_loja = dim_loja.id_loja;

-- AS em TABELAS: cria o apelido da tabela — f = fato_vendas, l = dim_loja.
-- Com os apelidos, as referências ficam curtas (f.id_venda em vez de
-- fato_vendas.id_venda). O resultado é IDÊNTICO ao da consulta anterior;
-- muda apenas a escrita — e evita digitar nomes longos várias vezes.
SELECT f.id_venda, f.valor_total, l.nome_loja
FROM fato_vendas AS f INNER JOIN dim_loja AS l
ON f.id_loja = l.id_loja;

-- SELECT * no JOIN: traz TODAS as colunas das DUAS tabelas — primeiro as de
-- fato_vendas, depois as de dim_loja. Repare que a chave id_loja aparece
-- DUAS vezes, uma de cada lado. LIMIT 10: apenas uma amostra para inspecionar
-- o formato do resultado sem encher a tela.
SELECT *
FROM fato_vendas INNER JOIN dim_loja
ON fato_vendas.id_loja = dim_loja.id_loja
LIMIT 10;

-- Mesma ideia com a outra dimensão: cada venda agora recebe o nome do
-- CLIENTE que fez a compra, ligando pela chave id_cliente (c = dim_cliente).
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f INNER JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente;

-- JOIN + WHERE: o filtro pode usar colunas de QUALQUER tabela da junção —
-- aqui, o canal da loja (l.canal), mesmo que o SELECT só mostre colunas de f.
-- A ordem de execução é: primeiro o join monta as linhas combinadas, depois
-- o WHERE filtra esse resultado.
SELECT f.id_venda, f.valor_total, l.nome_loja
FROM fato_vendas AS f INNER JOIN dim_loja AS l
ON f.id_loja = l.id_loja
WHERE l.canal='Online';

-- ============================================================================
-- 3. LEFT JOIN: PRESERVA TODAS AS LINHAS DA TABELA À ESQUERDA
-- ============================================================================

-- LEFT JOIN: mantém TODAS as linhas da tabela da ESQUERDA (a do FROM — aqui,
-- fato_vendas); quando não existe par à direita, as colunas da direita
-- voltam NULL. Com o filtro IS NOT NULL, sobram só as vendas que ACHARAM
-- cliente — o resultado é igual ao do INNER JOIN. Deixar o tipo de join
-- explícito (em vez de escrever só JOIN) deixa a intenção clara: JOIN
-- sozinho é, na verdade, um INNER JOIN disfarçado.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NOT NULL;

-- Trocando IS NOT NULL por IS NULL, o filtro inverte: sobram apenas as
-- vendas SEM cliente correspondente (c.id_cliente é NULL justamente quando
-- o par não foi encontrado). Esse padrão tem nome próprio — ANTI-JOIN — e é
-- a ferramenta certa para achar registros órfãos, como uma venda registrada
-- sem cliente válido.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL;

-- Variante da primeira consulta: o teste agora olha o NOME (c.nome) em vez
-- da chave (c.id_cliente). Quando o par não existe, TODAS as colunas da
-- direita ficam NULL juntas — por isso o teste em outra coluna da direita
-- separa os mesmos casos, e o resultado é igual ao da primeira consulta.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE c.nome IS NOT NULL;

-- ============================================================================
-- 4. RIGHT JOIN: PRESERVA TODAS AS LINHAS DA TABELA À DIREITA
-- ============================================================================

-- RIGHT JOIN: o espelho do LEFT — mantém TODAS as linhas da tabela da
-- DIREITA (dim_cliente) e, quando falta par, as colunas da esquerda voltam
-- NULL. Aqui aparecem TODOS os clientes: quem nunca fez venda entra com
-- f.id_venda e f.valor_total vazios (NULL).
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f RIGHT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente;

-- Anti-join pelo outro lado: clientes SEM nenhuma venda. O teste usa uma
-- coluna da ESQUERDA (f.id_cliente), que fica NULL para quem não tem par.
-- Nota: o mesmo resultado poderia ser escrito com LEFT JOIN trocando a
-- ordem das tabelas no FROM; o RIGHT JOIN é a forma "espelhada" de escrever.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f RIGHT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE f.id_cliente IS NULL;

-- ============================================================================
-- 5. FULL JOIN: O MYSQL NÃO TEM — SIMULA-SE COM UNION
-- ============================================================================

-- MySQL/MariaDB não implementam o FULL OUTER JOIN. O modo clássico de
-- simular: LEFT JOIN (todas as vendas, com ou sem cliente) UNION RIGHT JOIN
-- (todos os clientes, com ou sem venda). O UNION empilha os dois resultados
-- e DESCARTA as duplicatas — as linhas que casam nos dois lados apareceriam
-- duas vezes e ficam uma só. Resultado final: vendas sem cliente + pares
-- (o miolo do INNER JOIN) + clientes sem venda.
-- Curiosidade: UNION ALL também empilha, mas mantém as duplicatas.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
UNION
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f RIGHT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente;

-- Variante "só os órfãos": cada metade filtra os SEM par antes do UNION —
-- vendas sem cliente (c.id_cliente IS NULL) unidas aos clientes sem venda
-- (f.id_venda IS NULL). É o full join MENOS o miolo do INNER JOIN: apenas
-- as linhas que existem de um lado e não têm correspondência no outro.
-- Os comentários na própria linha marcam o papel de cada metade.
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f LEFT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE c.id_cliente IS NULL -- Vendas sem clientes
UNION
SELECT f.id_venda, f.valor_total, c.nome
FROM fato_vendas AS f RIGHT JOIN dim_cliente AS c
ON f.id_cliente = c.id_cliente
WHERE f.id_venda IS NULL; -- Clientes sem vendas
