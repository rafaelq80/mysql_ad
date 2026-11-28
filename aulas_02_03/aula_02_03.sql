-- ============================================================================
-- AULA 02_03 - CONSULTAS SQL (MySQL)
-- Temas: SELECT, filtragem com WHERE, collation, ordenação, LIMIT,
--        operadores aritméticos e lógicos, funções de agregação,
--        IN/BETWEEN, valores NULL e busca por padrão com LIKE.
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona qual banco de dados será usado pelas consultas seguintes.
-- Todas as queries abaixo serão executadas dentro do db_vendas.
USE db_vendas;

-- ============================================================================
-- 1. EXPLORAÇÃO DO BANCO: SHOW TABLES e DESCRIBE
-- ============================================================================

-- Lista todas as tabelas do Banco de dados (tabelas de dimensão "dim_*"
-- e a tabela de fatos "fato_*").
SHOW TABLES;

-- Visualiza a estrutura de uma tabela: nome da coluna, tipo de dado,
-- chave, se aceita NULL, valor padrão e extras.
DESCRIBE dim_loja;

-- ============================================================================
-- 2. SELECT: projeção e filtragem básica com WHERE
-- ============================================================================

-- SELECT *: retorna TODAS as colunas da tabela (todas as linhas).
SELECT * FROM dim_loja;

-- Projeção: retorna apenas as colunas informadas (nome_loja e cidade),
-- em vez de todas. Bom para reduzir o volume de dados retornado.
SELECT nome_loja, cidade FROM dim_loja;

-- WHERE: filtra as linhas, retornando somente os registros que
-- satisfazem a condição (aqui, lojas da cidade de São Paulo).
SELECT * FROM dim_loja WHERE cidade = 'São Paulo';

-- ============================================================================
-- 3. COLLATION: consulta e alteração (ALTER DATABASE / ALTER TABLE)
-- ============================================================================

-- INTRODUÇÃO: o que é collation? Compare as duas consultas abaixo.
-- No banco, a cidade está gravada como 'São Paulo' (COM acento), mas a
-- busca usa 'Sao Paulo' (SEM acento). O resultado depende da COLLATION:
--   - Collation accent-insensitive (_ai): retorna as lojas de São Paulo,
--     pois para as regras de comparação 'Sao' = 'São';
--   - Collation accent-sensitive: retorna ZERO linhas, pois 'Sao' <> 'São'.
-- Collation é isso: o conjunto de regras que define, na comparação e na
-- ordenação de textos, se dois caracteres se consideram IGUAIS ou DIFERENTES.
SELECT * FROM dim_loja WHERE cidade = 'Sao Paulo';

-- Mesma busca com o acento correto — execute e compare os dois resultados:
SELECT * FROM dim_loja WHERE cidade = 'São Paulo';

-- ATENÇÃO: a sintaxe @@variavel é exclusiva do MySQL/MariaDB.
-- Consulta a collation atual do banco (variável de sistema) para descobrir
-- qual dos dois comportamentos a busca anterior teve.
-- Sufixos: _ci = case insensitive ('SP' = 'sp');   _cs = case sensitive ('SP' <> 'sp');
--          _ai = accent insensitive ('Sao' = 'São'); _as = accent sensitive ('Sao' <> 'São');
SELECT @@collation_database;

-- ALTER DATABASE: define a collation PADRÃO do banco, válida apenas para
-- NOVAS tabelas (tabelas já existentes NÃO são alteradas). Descomente para testar:
-- ALTER DATABASE db_vendas CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- ALTER TABLE ... COLLATE: muda apenas a collation PADRÃO da tabela;
-- colunas de texto já existentes NÃO são convertidas.
-- ALTER TABLE dim_loja COLLATE utf8mb4_general_ci;

-- ALTER TABLE ... CONVERT TO: converte a tabela E as colunas de texto já
-- existentes (altera os dados de fato).
-- ALTER TABLE dim_loja CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

-- Confere a collation de cada tabela do banco:
SELECT TABLE_NAME, TABLE_COLLATION
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'db_vendas';

-- Nomes de collation variam por versão (MySQL 8 usa utf8mb4_0900_ai_ci;
-- MariaDB 10.x usa utf8mb4_general_ci). Para ver as disponíveis:
-- SHOW COLLATION LIKE 'utf8mb4%';

-- ============================================================================
-- 4. ORDER BY (ordenação) e LIMIT (limite de linhas)
-- ============================================================================

-- ORDER BY ... ASC: ordena o resultado pelo canal em ordem CRESCENTE
-- (A -> Z). ASC é o padrão e poderia ser omitido.
SELECT * FROM dim_loja WHERE cidade = 'São Paulo' ORDER BY canal ASC;

-- ORDER BY ... DESC: mesma consulta, mas em ordem DECRESCENTE (Z -> A).
SELECT * FROM dim_loja WHERE cidade = 'São Paulo' ORDER BY canal DESC;

-- LIMIT 5: retorna no máximo 5 linhas. Útil para "espiar" tabelas grandes
-- (como a fato_vendas) sem carregar todos os registros.
SELECT * FROM fato_vendas LIMIT 5;

-- ============================================================================
-- 5. OPERADORES ARITMÉTICOS e ALIAS (AS)
-- ============================================================================

-- Estrutura da tabela de produtos, para conhecer as colunas disponíveis.
DESCRIBE dim_produto;

-- Operador de ADIÇÃO (+): cria uma coluna calculada (custo + 10).
-- AS define um ALIAS (apelido) para a coluna calculada no resultado.
SELECT nome_produto, custo, custo + 10 AS custo_mais_dez FROM dim_produto LIMIT 5;

-- Operadores de comparação: > (maior que).
-- Filtra produtos com custo acima de 500.
SELECT nome_produto, custo, custo + 10 AS custo_mais_dez FROM dim_produto
WHERE custo > 500
LIMIT 50;

-- O WHERE também pode comparar uma EXPRESSÃO calculada.
-- Aqui o filtro usa o resultado de (custo + 10) — por isso os parênteses.
SELECT nome_produto, custo, custo + 10 AS custo_mais_dez FROM dim_produto
WHERE (custo + 10) < 500
LIMIT 50;

-- Divisão de três formas diferentes:
--   /     -> divisão normal, retorna valor DECIMAL (ex.: 7/2 = 3.5000)
--   DIV   -> divisão INTEIRA, descarta as casas decimais (ex.: 7 DIV 2 = 3)
--   %     -> MÓDULO/resto da divisão inteira (ex.: 7 % 2 = 1)
SELECT id_venda, quantidade,
       quantidade / 2   AS divisao,
       quantidade DIV 2 AS divisao_inteira,
       quantidade % 2   AS resto
FROM fato_vendas
LIMIT 5;

-- Operador <> : DIFERENTE DE (não igual).
-- Retorna as lojas cujo canal NÃO é 'Física'.
SELECT nome_loja, canal
FROM dim_loja
WHERE canal <> 'Física';

-- ============================================================================
-- 6. OPERADORES LÓGICOS: AND, OR, NOT
-- ============================================================================

-- AND (E): exige que TODAS as condições sejam verdadeiras.
-- OR (OU): basta UMA condição verdadeira.
-- NOT (Negação): inverte o resultado da condição.

-- AND: clientes de São Paulo E do gênero feminino (as duas condições
-- precisam ser verdadeiras ao mesmo tempo).
SELECT * FROM dim_cliente
WHERE estado = 'SP' AND genero = 'Feminino';

-- OR: clientes de SP OU RJ (qualquer uma das duas condições basta).
SELECT * FROM dim_cliente
WHERE estado = 'SP' OR estado = 'RJ';

-- NOT: clientes que NÃO são do estado de SP.
SELECT * FROM dim_cliente
WHERE NOT estado = 'SP';

-- Combinando operadores: os PARÊNTESES definem a precedência.
-- Primeiro resolve (SP OU RJ), depois aplica o AND com o gênero.
-- Sem parênteses, o AND teria precedência sobre o OR e o resultado mudaria.
-- ORDER BY nome: ordena o resultado pelo nome do cliente.
SELECT * FROM dim_cliente
WHERE (estado = 'SP' OR estado = 'RJ') AND genero = 'Feminino'
ORDER BY nome;

-- ============================================================================
-- 7. FUNÇÃO DE AGREGAÇÃO: COUNT
-- ============================================================================

-- COUNT -> FUNÇÃO de agregação: não retorna as linhas, mas CONTA quantas
-- linhas atendem à condição do WHERE (quantidade de clientes mulher de SP ou RJ).
-- Obs.: o ORDER BY aqui não altera nada, pois o resultado é um único número.
SELECT COUNT(*) FROM dim_cliente
WHERE (estado = 'SP' OR estado = 'RJ') AND genero = 'Feminino'
ORDER BY nome;

-- ============================================================================
-- 8. IN, NOT IN e BETWEEN
-- ============================================================================

-- IN: verifica se o valor está DENTRO de uma lista de opções.
-- Equivale a: id_cliente = 1 OR id_cliente = 3 OR id_cliente = 5 OR ...
SELECT * FROM dim_cliente
WHERE id_cliente IN (1, 3, 5, 50);

-- BETWEEN: faixa de valores INCLUSIVA (pega as pontas: 20 e 50 também).
-- Equivale a: id_cliente >= 20 AND id_cliente <= 50.
SELECT * FROM dim_cliente
WHERE id_cliente BETWEEN 20 AND 50;

-- NOT IN: exclui os valores da lista. Retorna lojas que NÃO estão
-- nos estados de SP, RJ e MG.
SELECT nome_loja, estado
FROM dim_loja
WHERE estado NOT IN ('SP', 'RJ', 'MG');

-- ============================================================================
-- 9. VALORES NULL (ausência de valor)
-- ============================================================================

-- IS NULL: forma CORRETA de encontrar registros sem valor na coluna.
-- Vendas sem cliente cadastrado (vendas avulsas, por exemplo).
SELECT id_venda, id_cliente, valor_total
FROM fato_vendas
WHERE id_cliente IS NULL
LIMIT 5;

-- ATENÇÃO: esta consulta NÃO funciona! NULL significa "valor desconhecido",
-- então não pode ser comparado com = (a comparação retorna NULL, não TRUE).
-- A forma correta é usar IS NULL (ou IS NOT NULL para o contrário).
SELECT id_venda, id_cliente
FROM fato_vendas
WHERE id_cliente = NULL;

-- ============================================================================
-- 10. LIKE: busca por padrão em colunas de texto (VARCHAR)
-- ============================================================================

-- LIKE -> para colunas de texto (VARCHAR/CHAR), usando curingas:
--   %  = substitui QUALQUER sequência de caracteres (0, 1 ou vários)
--   _  = substitui EXATAMENTE UM caractere
-- Exemplos de padrões:
--   LIKE 'ma%'   -> começa com "ma"           (Maria, Marcelo, mauá...)
--   LIKE '%ma%'  -> contém "ma" em qualquer posição (Romana, Uma...)
--   LIKE '%ma'   -> TERMINA com "ma"          (dama, pluma...)

-- Nomes que COMEÇAM com "ma": o % no final aceita qualquer continuação.
SELECT nome
FROM dim_cliente
WHERE nome LIKE 'ma%';

-- Nomes que CONTÊM "ma" em qualquer posição: % antes e depois.
SELECT nome
FROM dim_cliente
WHERE nome LIKE '%ma%';

-- Nomes que TERMINAM com "ma": o % no início aceita qualquer prefixo.
SELECT nome
FROM dim_cliente
WHERE nome LIKE '%ma';

-- Curinga _ (underline): exatamente UM caractere naquela posição.
-- 'S_' = estados com 2 letras que começam com S (SP, SC, SE).
SELECT nome_loja, estado FROM dim_loja
WHERE estado LIKE 'S_';

-- Telefone que começa com "(" (formato com DDD entre parênteses, ex.: (11) ...).
-- O parêntese é um caractere comum para o LIKE; só o % e o _ são curingas.
SELECT nome, telefone
FROM dim_cliente
WHERE telefone LIKE '(%'
LIMIT 5;
