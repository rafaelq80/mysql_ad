-- ============================================================================
-- AULA 09 - FUNÇÕES DE TEXTO, DATA E FAXINA DOS DADOS (MySQL)
-- Temas: funções de texto (LOWER, UPPER, TRIM, CONCAT, LEFT, RIGHT, POSITION,
--        SUBSTRING, CHAR_LENGTH), conversão de tipos (CAST), funções de data
--        (NOW, CURDATE, DATEDIFF, YEAR, MONTH, DAY) e formatação de saída
--        (DATE_FORMAT, FORMAT). Na segunda metade, a FAXINA DOS DADOS:
--        backup com CREATE TABLE AS SELECT, UPDATE em massa, ALTER TABLE
--        (ADD COLUMN / MODIFY), diagnóstico de duplicatas com COLLATE,
--        correção com CASE e o cliente sentinela -1 eliminando os NULL.
-- Atenção: este arquivo ALTERA dados e estrutura — começa criando tabelas
-- de backup e deve ser executado uma única vez.
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. CONHECENDO OS DADOS QUE VÃO SER LIMPOS
-- ============================================================================

-- Amostra das duas tabelas que vão passar pela faxina. Olhando com atenção,
-- quatro problemas aparecem: nomes com espaços sobrando, telefones no
-- formato '(11) 99999-9999', categorias com variações de grafia e
-- nome_produto começando com um código fixo antes do primeiro espaço.
-- Cada problema ganha um remédio próprio nas seções seguintes.
SELECT nome, email, telefone, data_cadastro FROM dim_cliente LIMIT 10;
SELECT nome_produto, categoria, preco_lista FROM dim_produto LIMIT 10;

-- DESCRIBE: a estrutura atual das duas tabelas. Estes são os tipos "antes" —
-- a base de comparação para conferir o que os ALTER TABLE da faxina mudam.
DESCRIBE dim_cliente;
DESCRIBE dim_produto;

-- ============================================================================
-- 2. TEXTO: MAIÚSCULAS, MINÚSCULAS E ESPAÇOS SOBRANDO
-- ============================================================================

-- LOWER e UPPER devolvem o texto em minúsculas / maiúsculas SEM alterar a
-- tabela: a função é aplicada na hora da leitura e o AS nomeia a coluna
-- calculada. Úteis para padronizar comparações e exibição.
SELECT nome, LOWER(nome) AS nome_minusculo, UPPER(nome) AS nome_maiusculo
FROM dim_cliente
LIMIT 10;

-- TRIM remove os espaços do INÍCIO e do FIM do texto. O truque de envolver
-- com CONCAT('[', ..., ']') torna o invisível visível: os colchetes mostram
-- onde o texto começa e termina. O WHERE nome <> TRIM(nome) devolve apenas
-- as linhas EM QUE há espaços a corrigir — as demais não casam.
SELECT CONCAT('[', nome, ']') AS antes, CONCAT('[', TRIM(nome), ']') AS depois
FROM dim_cliente
WHERE nome <> TRIM(nome)
LIMIT 10;

-- ============================================================================
-- 3. TEXTO: RECORTES E POSIÇÕES
-- ============================================================================

-- LEFT(texto, n) e RIGHT(texto, n) recortam os n PRIMEIROS e os n ÚLTIMOS
-- caracteres. Aqui o código do produto são os 8 primeiros caracteres; os
-- 5 últimos servem de conferência.
SELECT nome_produto, LEFT(nome_produto, 8) AS codigo, RIGHT(nome_produto, 5) AS ultimos_5
FROM dim_produto
LIMIT 10;

-- POSITION(' ' IN texto) devolve a posição da PRIMEIRA ocorrência do
-- espaço; SUBSTRING(texto, n) devolve o texto a partir da posição n.
-- Juntas, revelam o padrão do nome_produto: código fixo, um espaço e o
-- nome de verdade — exatamente a receita que a faxina usará para separar
-- os dois.
SELECT nome_produto,
	   POSITION(' ' IN nome_produto) AS posicao_espaco,
       SUBSTRING(nome_produto, 10) AS nome_sem_codigo
FROM dim_produto
LIMIT 10;

-- ============================================================================
-- 4. PREÇOS E CONVERSÃO DE TIPOS (CAST)
-- ============================================================================

-- Os 100 produtos com maior preço de lista: o retrato do dado bruto antes
-- da padronização por CAST nas duas consultas seguintes.
SELECT nome_produto, preco_lista 
FROM dim_produto 
ORDER BY preco_lista DESC 
LIMIT 100;

-- CAST(valor AS tipo) converte o valor para o tipo informado. Aqui o preço
-- vira DECIMAL(10, 2): até 10 dígitos no total, sendo 2 depois da vírgula —
-- o formato padrão para dinheiro. Repare que o ORDER BY agora usa a coluna
-- CONVERTIDA (preco), e não a original.
SELECT nome_produto, CAST(preco_lista AS DECIMAL(10, 2)) AS preco
FROM dim_produto 
ORDER BY preco 
DESC LIMIT 100;

-- O mesmo CAST sobre data: se data_cadastro guarda data E hora,
-- CAST(... AS DATE) devolve só a parte da data. Esta consulta é o ensaio
-- da conversão que a seção 8 fará com ALTER TABLE ... MODIFY: se o CAST
-- funciona na leitura, converter a coluna é seguro.
SELECT data_cadastro, CAST(data_cadastro AS DATE) AS cadastro_como_data
FROM dim_cliente
LIMIT 3;

-- ============================================================================
-- 5. DATAS: HOJE, DIFERENÇAS E PARTES DA DATA
-- ============================================================================

-- NOW() devolve data e hora do momento, CURDATE() só a data de hoje e
-- DATEDIFF(data1, data2) a DIFERENÇA em dias entre duas datas — aqui,
-- quantos dias se passaram desde a venda. Tudo calculado na hora da
-- consulta; nada é gravado.
SELECT data_venda, NOW() AS agora, CURDATE() AS hoje,
	   DATEDIFF(CURDATE(), data_venda) AS dias_desde_a_venda
FROM fato_vendas
LIMIT 10;

-- YEAR, MONTH e DAY decompõem a data em partes numéricas — a porta de
-- entrada para análises por ano, mês ou dia (que nas aulas 04 e 06 viram
-- GROUP BY). Detalhe da terceira linha: o `as` minúsculo é o mesmo AS dos
-- apelidos — o MySQL aceita maiúsculo ou minúsculo.
SELECT data_venda, YEAR(data_venda) AS ano, 
	   MONTH(data_venda) AS mes, 
	   DAY(data_venda) as dia
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 6. FORMATAÇÃO PARA EXIBIÇÃO (DATE_FORMAT E FORMAT)
-- ============================================================================

-- DATE_FORMAT (revisão da aula 04) transforma a data em TEXTO no formato
-- pedido: %d/%m/%Y = dia/mês/ano, o jeito brasileiro de escrever datas. O
-- valor na tabela continua DATE — a formatação acontece só na saída.
SELECT data_venda, DATE_FORMAT(data_venda, '%d/%m/%Y') AS data_brasileira
FROM fato_vendas
LIMIT 10;

-- FORMAT(valor, casas) arredonda e formata o número com separadores de
-- milhar — o acabamento para dinheiro em relatórios. Também é revisão da
-- aula 04 (lá, com o locale pt_BR).
SELECT valor_total, FORMAT(valor_total, 2) AS valor_formatado
FROM fato_vendas
LIMIT 5;

-- ============================================================================
-- 7. FAXINA - PARTE 1: MODO DE EDIÇÃO LIVRE E BACKUP
-- ============================================================================

-- Daqui em diante o arquivo deixa de ser só consulta: vem UPDATE, INSERT e
-- ALTER TABLE mudando dados e estrutura de verdade.
-- SET SQL_SAFE_UPDATES = 0: desativa, NESTA SESSÃO, o modo seguro do
-- Workbench que bloqueia UPDATE/DELETE sem filtro por chave. Com o freio
-- de mão solto, o WHERE correto de cada UPDATE é o que evita o desastre.
SET SQL_SAFE_UPDATES = 0;

-- Backup instantâneo: CREATE TABLE ... AS SELECT * copia estrutura E dados
-- para tabelas novas. Se algo der errado, as tabelas _bkp guardam o estado
-- original — e podem ser descartadas com DROP TABLE no fim.
CREATE TABLE dim_produto_bkp AS SELECT * FROM dim_produto;
CREATE TABLE dim_cliente_bkp AS SELECT * FROM dim_cliente;

-- ============================================================================
-- 8. FAXINA - PARTE 2: PADRONIZANDO CLIENTES (NOME, E-MAIL, TELEFONE, DATA)
-- ============================================================================

-- UPDATE em massa SEM WHERE: TODAS as linhas são alteradas — aqui é
-- intencional (o nome vira 'Cliente N' e o e-mail é reconstruído a partir
-- do id, anonimizando a base de demonstração). Em produção, um UPDATE sem
-- WHERE é quase sempre um acidente esperando para acontecer.
UPDATE dim_cliente
SET nome = CONCAT('Cliente ', id_cliente);

UPDATE dim_cliente
SET email = CONCAT('cliente_', id_cliente, '@cliente.com.br');

-- Conferência: como ficou a tabela depois dos dois UPDATEs.
SELECT * FROM dim_cliente;

-- Telefone, passo 1 — ENSAIAR antes de executar: ao lado do telefone no
-- formato '(11) 99999-9999', a consulta mostra o resultado da receita que
-- o UPDATE vai gravar. SUBSTRING(telefone, 2, 2) pega o DDD (pula o
-- parêntese inicial), SUBSTRING(telefone, 6, 5) pega a primeira metade do
-- número (depois do parêntese fechado e do espaço) e RIGHT(telefone, 4)
-- pega o final. Resultado: só dígitos — 11999999999.
SELECT telefone, CONCAT(SUBSTRING(telefone, 2, 2), SUBSTRING(telefone, 6, 5), RIGHT(telefone, 4)) AS como_ficara
FROM dim_cliente
WHERE telefone LIKE '(%'
LIMIT 5;

-- Telefone, passo 2 — CONFERIR o tamanho: CHAR_LENGTH conta os caracteres.
-- No formato '(XX) XXXXX-XXXX' são 15; depois do UPDATE todos passarão a
-- ter 11 (só dígitos). Conferir antes garante que a mesma receita serve
-- para todas as linhas.
SELECT CHAR_LENGTH(telefone)
FROM dim_cliente
WHERE telefone LIKE '(%'
LIMIT 5;

-- Telefone, passo 3 — EXECUTAR: a mesma receita do ensaio, agora dentro do
-- UPDATE. O WHERE telefone LIKE '(%' restringe a mudança a quem começa com
-- parêntese (formato antigo); quem já está limpo não é tocado. O LIKE
-- (aula 03) aqui funciona como filtro de padrão.
UPDATE dim_cliente
SET telefone = CONCAT(SUBSTRING(telefone, 2, 2), SUBSTRING(telefone, 6, 5), RIGHT(telefone, 4))
WHERE telefone LIKE '(%';

-- Conferência da estrutura antes de mudar o tipo de uma coluna.
DESCRIBE dim_cliente;

-- ALTER TABLE ... MODIFY: data_cadastro passa a ser DATE (a hora, se
-- existir, é descartada) e ganha NOT NULL — só é seguro porque a coluna
-- está 100% preenchida; o CAST da seção 4 já tinha ensaiado a conversão.
ALTER TABLE dim_cliente
MODIFY data_cadastro DATE NOT NULL;

-- ============================================================================
-- 9. FAXINA - PARTE 3: PADRONIZANDO CATEGORIAS (COLLATE + CASE)
-- ============================================================================

-- Diagnóstico: COLLATE utf8mb4_bin (aula 03) compara texto byte a byte,
-- sem as tolerâncias do collation _ci (que trata 'Eletrônicos' e
-- 'Eletronicos' como iguais). Com a comparação binária, o GROUP BY +
-- COUNT(*) revela grafias que se repetem por diferenças mínimas — espaço,
-- acento ou maiúscula.
SELECT categoria COLLATE utf8mb4_bin AS categoria_gravada, COUNT(*) AS qtd
FROM dim_produto
GROUP BY categoria COLLATE utf8mb4_bin
ORDER BY categoria_gravada;

-- Correção com o CASE na FORMA SIMPLES (aula 07), agora dentro de um
-- UPDATE: cada categoria é reescrita conforme a lista oficial. Vários WHEN
-- devolvem o próprio valor (WHEN 'Beleza' THEN 'Beleza') — funcionam como
-- uma checklist explícita das grafias válidas; o ELSE categoria preserva
-- qualquer valor fora da lista, nada é perdido.
UPDATE dim_produto
SET categoria = CASE categoria
                  WHEN 'Beleza'             THEN 'Beleza'
                  WHEN 'Casa e Decoração'   THEN 'Casa e Decoração'
                  WHEN 'Eletrônicos'        THEN 'Eletrônicos'
                  WHEN 'Esportes'           THEN 'Esportes'
                  WHEN 'Livros e Papelaria' THEN 'Livros e Papelaria'
                  WHEN 'Moda'               THEN 'Moda'
                  ELSE categoria
                END;

-- Conferência: as categorias após a padronização.
SELECT * FROM dim_produto;

-- ============================================================================
-- 10. FAXINA - PARTE 4: SEPARANDO CÓDIGO E NOME DO PRODUTO
-- ============================================================================

-- O ensaio da separação: LEFT(..., POSITION(' ') - 1) recorta TUDO antes do
-- primeiro espaço (o código) e SUBSTRING(..., POSITION(' ') + 1) recorta
-- tudo depois dele (o nome). Os ajustes -1 e +1 descontam o próprio
-- espaço. LIMIT 5: só para conferir a receita antes de gravar.
SELECT LEFT(nome_produto, POSITION(' ' IN nome_produto) - 1)   AS codigo,
       SUBSTRING(nome_produto, POSITION(' ' IN nome_produto) + 1) AS nome
FROM dim_produto
LIMIT 5;

-- Conferência: dim_produto ainda não tem coluna para guardar o código.
DESCRIBE dim_produto;

-- ADD COLUMN cria a coluna nova; AFTER id_produto define a POSIÇÃO dela na
-- tabela (logo após a chave). Coluna recém-criada nasce NULL em todas as
-- linhas — os dois UPDATEs seguintes vão preenchê-la.
ALTER TABLE dim_produto
ADD COLUMN codigo_produto VARCHAR(10) AFTER id_produto;

-- Passo 1: grava o código (a receita ensaiada acima) na coluna nova,
-- enquanto o nome_produto original ainda contém tudo.
UPDATE dim_produto
SET codigo_produto = LEFT(nome_produto, POSITION(' ' IN nome_produto) - 1);

-- Passo 2: só DEPOIS de salvar o código, removê-lo do nome. A ordem dos
-- dois UPDATEs é crítica — se o passo 2 viesse primeiro, o código seria
-- perdido para sempre.
UPDATE dim_produto
SET nome_produto = SUBSTRING(nome_produto, POSITION(' ' IN nome_produto) + 1);

-- Com a coluna já preenchida, MODIFY aperta as regras: NOT NULL (nenhuma
-- linha sem código) e UNIQUE (código repetido não entra). O MySQL só
-- aceita o NOT NULL porque não existe mais linha com NULL na coluna.
ALTER TABLE dim_produto
MODIFY codigo_produto VARCHAR(10) NOT NULL UNIQUE;

-- O mesmo aperto para o preço: DECIMAL(10, 2) e NOT NULL — dinheiro com
-- casas decimais controladas e nunca vazio.
ALTER TABLE dim_produto
MODIFY preco_lista DECIMAL(10, 2) NOT NULL;

-- ============================================================================
-- 11. FAXINA - PARTE 5: O CLIENTE SENTINELA (-1) E O FIM DOS NULL
-- ============================================================================

-- INSERT completo: primeiro a lista de colunas, depois o VALUES na MESMA
-- ordem. O id_cliente -1 é o CLIENTE SENTINELA: um registro explícito de
-- 'não identificado' que substituirá o NULL nas vendas órfãs. O id
-- negativo garante que ele nunca conflite com os ids reais do
-- AUTO_INCREMENT.
INSERT INTO dim_cliente
       (id_cliente, nome, email, telefone, genero, data_nascimento, cidade, estado, data_cadastro)
VALUES (-1, 'Cliente não identificado', 'nao.informado@semcadastro.com', '00000000000',
        'Não informado', '1900-01-01', 'Não informado', 'NA', '1900-01-01');

-- As vendas sem cliente (id_cliente IS NULL — os órfãos da aula 05) passam
-- a apontar para o sentinela. Depois deste UPDATE, não existe mais nenhum
-- NULL na coluna id_cliente de fato_vendas.
UPDATE fato_vendas
SET id_cliente = -1
WHERE id_cliente IS NULL;

-- Conferência: as vendas transferidas para o sentinela.
SELECT * FROM fato_vendas
WHERE id_cliente = -1;

-- Sem NULL na coluna, o MODIFY id_cliente INT NOT NULL finalmente passa:
-- a estrutura passa a PROIBIR venda sem cliente — a regra vira garantia
-- do banco, não promessa do código da aplicação.
ALTER TABLE fato_vendas
MODIFY id_cliente INT NOT NULL;

-- Conferência final da estrutura de fato_vendas.
DESCRIBE fato_vendas;

-- Quanto vale a receita acumulada do "cliente não identificado"? O número
-- que os relatórios precisam saber isolar (aulas 04 e 06 na prática): a
-- faxina não apagou a informação — apenas etiquetou.
SELECT SUM(valor_total) AS receita FROM fato_vendas
WHERE id_cliente = -1;
