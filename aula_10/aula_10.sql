-- ============================================================================
-- AULA 10 - SUBCONSULTAS E CTE: CONSULTAS DENTRO DE CONSULTAS (MySQL 8)
-- Temas: subconsulta escalar no WHERE e no HAVING, IN (subconsulta que
--        devolve uma lista), EXISTS e NOT EXISTS (subconsulta correlacionada
--        e alternativa ao anti-join), CTE (WITH - Common Table Expressions)
--        encadeadas com a função de janela ROW_NUMBER() OVER, UNION para
--        combinar dois rankings e os quantificadores ANY e ALL.
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. A MÉDIA SOZINHA: O VALOR QUE AS PRÓXIMAS CONSULTAS VÃO USAR
-- ============================================================================

-- Antes da técnica, o dado: qual é o valor médio de uma venda? Este AVG
-- isolado devolve a média de valor_total de TODAS as vendas — um único
-- número, em uma única linha. Guarde esse resultado: a consulta seguinte o
-- usa escrito à mão (768.52) e a posterior o calcula de novo, agora DENTRO
-- da própria consulta.
SELECT AVG(valor_total) FROM fato_vendas;

-- ============================================================================
-- 2. SUBCONSULTA ESCALAR NO WHERE: UMA CONSULTA DENTRO DA OUTRA
-- ============================================================================

-- Versão 1, com número FIXO: funciona, mas envelhece mal — a média muda a
-- cada venda nova e o 768.52 digitado precisaria ser atualizado à mão.
SELECT id_venda, valor_total
FROM fato_vendas
WHERE valor_total > 768.52
LIMIT 10;

-- Versão 2, com SUBCONSULTA ESCALAR: o SELECT entre parênteses roda
-- primeiro, devolve um único valor (uma linha, uma coluna) e o WHERE usa
-- esse valor como se fosse um número digitado. A média passa a ser
-- calculada na hora — a consulta nunca fica desatualizada. Regra: para
-- caber em uma comparação (> , < , =), a subconsulta precisa devolver
-- exatamente UM valor; por isso o nome "escalar".
SELECT id_venda, valor_total
FROM fato_vendas
WHERE valor_total > (SELECT AVG(valor_total) FROM fato_vendas)
LIMIT 10;

-- ============================================================================
-- 3. IN (SUBCONSULTA): UMA LISTA GERADA POR OUTRA CONSULTA
-- ============================================================================

-- A subconsulta também pode devolver uma LISTA em vez de um único valor.
-- Aqui o SELECT interno lê OUTRA tabela (fato_vendas) e devolve os
-- id_cliente de todas as vendas de produtos caros (preco_unitario > 5000);
-- o IN externo verifica, cliente por cliente, se o id dele está na lista.
-- Duas tabelas diferentes em uma só consulta, sem JOIN — e cada cliente
-- aparece UMA vez, mesmo que tenha várias vendas qualificadas.
SELECT id_cliente, nome
FROM dim_cliente
WHERE id_cliente IN (SELECT id_cliente FROM fato_vendas WHERE preco_unitario > 5000);

-- ============================================================================
-- 4. EXISTS E NOT EXISTS: A SUBCONSULTA CORRELACIONADA
-- ============================================================================

-- EXISTS não compara valores: devolve apenas VERDADEIRO ou FALSO conforme
-- a subconsulta encontra PELO MENOS uma linha. Aqui ela é CORRELACIONADA —
-- a condição f.id_cliente = c.id_cliente referencia a tabela externa, então
-- a subconsulta é reavaliada para cada candidato. O SELECT 1 é convenção:
-- o EXISTS não usa as colunas devolvidas, só a existência da linha.
-- Resultado: clientes com pelo menos UMA venda devolvida.
SELECT c.id_cliente, c.nome
FROM dim_cliente AS c
WHERE EXISTS (SELECT 1 FROM fato_vendas AS f
                          WHERE f.id_cliente = c.id_cliente
              AND f.status_pedido = 'Devolvido')
ORDER BY id_cliente;

-- NOT EXISTS inverte a pergunta: verdadeiro quando a subconsulta NÃO acha
-- nenhuma linha — clientes sem NENHUMA devolução. Este par é a alternativa
-- clássica ao anti-join com LEFT JOIN + IS NULL da aula 05: a mesma
-- pergunta ("quem não tem par?") por outro caminho.
SELECT c.id_cliente, c.nome
FROM dim_cliente AS c
WHERE NOT EXISTS (SELECT 1 FROM fato_vendas AS f
                          WHERE f.id_cliente = c.id_cliente
              AND f.status_pedido = 'Devolvido')
ORDER BY id_cliente;

-- ============================================================================
-- 5. HAVING COM SUBCONSULTA: COMPARANDO CADA GRUPO COM UM TOTAL CALCULADO
-- ============================================================================

-- Revisão da aula 04: WHERE filtra LINHAS antes do GROUP BY; HAVING filtra
-- GRUPOS depois da agregação. O WHERE id_cliente IS NOT NULL evita que as
-- vendas sem cliente formem um grupo NULL (tema da aula 05). A novidade:
-- o HAVING compara o gasto total de cada cliente com o gasto do cliente 1,
-- calculado por uma SEGUNDA subconsulta agregada dentro do próprio HAVING.
-- Resultado: os clientes que gastaram MAIS que o cliente 1, do maior para
-- o menor.
SELECT id_cliente, SUM(valor_total) AS gasto_total
FROM fato_vendas
WHERE id_cliente IS NOT NULL
GROUP BY id_cliente
HAVING SUM(valor_total) > (SELECT SUM(valor_total)
                           FROM fato_vendas
                           WHERE id_cliente = 1)
ORDER BY gasto_total DESC
LIMIT 5;

-- ============================================================================
-- 6. CTE (WITH) + ROW_NUMBER(): OS 5 MAIORES E OS 5 MENORES NUMA SÓ CONSULTA
--    (MySQL 8+ / MariaDB 10.2+)
-- ============================================================================

-- CTE (Common Table Expression) é um resultado intermediário COM NOME que
-- existe só durante a consulta — muito mais legível do que subconsultas
-- repetidas. Várias CTEs podem ser encadeadas, separadas por vírgula, e
-- cada uma pode ler a anterior.
-- Primeira CTE, receita_loja: o total de vendas de cada loja (um GROUP BY
-- da aula 04 rodando dentro da CTE).
WITH receita_loja AS (
  SELECT id_loja,
         SUM(valor_total) AS receita
  FROM fato_vendas
  GROUP BY id_loja
),
-- Segunda CTE, ranqueado: lê a primeira e acrescenta a função de janela
-- ROW_NUMBER(), que NUMERA as linhas (1, 2, 3...) conforme o ORDER BY de
-- dentro do OVER — sem GROUP BY e sem perder linhas. Duas numerações sobre
-- os mesmos dados: receita DESC numera do maior para o menor (pos_maior) e
-- receita ASC numera do menor para o maior (pos_menor). Cada loja fica,
-- assim, com duas posições: no ranking dos maiores e no dos menores.
ranqueado AS (
  SELECT id_loja,
         receita,
         ROW_NUMBER() OVER (ORDER BY receita DESC) AS pos_maior,
         ROW_NUMBER() OVER (ORDER BY receita ASC)  AS pos_menor
  FROM receita_loja
)

-- Consulta final: lê a CTE ranqueado como se fosse uma tabela. O CASE dá o
-- rótulo ('Top 5 maiores' ou 'Top 5 menores') conforme a posição, e o WHERE
-- com OR mantém só quem está entre os 5 primeiros OU entre os 5 últimos —
-- os dois extremos numa única consulta, sem repetir as agregações.
SELECT id_loja,
       receita,
       CASE WHEN pos_maior <= 5 THEN 'Top 5 maiores' ELSE 'Top 5 menores' END AS ranking
FROM ranqueado
WHERE pos_maior <= 5 OR pos_menor <= 5
ORDER BY receita DESC;

-- ============================================================================
-- 7. A MESMA RESPOSTA SEM CTE: DOIS RANKINGS EMPILHADOS COM UNION
-- ============================================================================

-- Revisão rápida da estrutura de dim_loja antes de usá-la no JOIN abaixo.
DESCRIBE dim_loja;

-- Caminho clássico (compatível com versões antigas, sem CTE nem função de
-- janela): cada metade entre parênteses é uma consulta completa com
-- INNER JOIN + GROUP BY (receita por loja) + ORDER BY posicionando + LIMIT
-- 5 cortando — a primeira pega os 5 MAIORES, a segunda os 5 MENORES.
-- O UNION (aula 05) empilha as duas metades, e o rótulo fixo de cada uma
-- ('Top 5 maiores' / 'Top 5 menores') marca a origem de cada linha.
-- O ORDER BY final, FORA dos parênteses, ordena o resultado COMBINADO:
-- primeiro pelo ranking, depois pela receita.
(
  SELECT l.id_loja,
         l.nome_loja,
         SUM(f.valor_total) AS receita,
         'Top 5 maiores' AS ranking
  FROM fato_vendas AS f
  INNER JOIN dim_loja AS l
    ON l.id_loja = f.id_loja
  GROUP BY l.id_loja, l.nome_loja
  ORDER BY receita DESC
  LIMIT 5
)
UNION
(
  SELECT l.id_loja,
         l.nome_loja,
         SUM(f.valor_total) AS receita,
         'Top 5 menores' AS ranking
  FROM fato_vendas AS f
  INNER JOIN dim_loja AS l
    ON l.id_loja = f.id_loja
  GROUP BY l.id_loja, l.nome_loja
  ORDER BY receita ASC
  LIMIT 5
)
ORDER BY ranking, receita DESC;

-- ============================================================================
-- 8. ANY E ALL: COMPARANDO UM VALOR COM UMA LISTA INTEIRA
-- ============================================================================

-- Aqui a subconsulta devolve uma LISTA: o custo de todos os Livros.
-- O quantificador ANY relaxa a comparação — custo > ANY (lista) é
-- verdadeiro quando o custo supera PELO MENOS UM item da lista; na prática,
-- quando é maior que o MENOR custo dos livros. Pergunta respondida:
-- calçados mais caros que o livro mais barato.
SELECT nome_produto, custo
FROM dim_produto
WHERE subcategoria = 'Calçados'
  AND custo >  ANY (SELECT custo FROM dim_produto WHERE subcategoria = 'Livros');

-- ALL aperta a comparação — custo > ALL (lista) exige superar TODOS os
-- itens; na prática, ser maior que o MAIOR custo dos livros. Pergunta
-- respondida: calçados mais caros que o livro mais caro.
-- Curiosidade: = ANY equivale ao IN da seção 3 e <> ALL equivale ao NOT IN.
SELECT nome_produto, custo
FROM dim_produto
WHERE subcategoria = 'Calçados'
  AND custo >  ALL (SELECT custo FROM dim_produto WHERE subcategoria = 'Livros');
