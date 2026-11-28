-- ============================================================================
-- AULA 02 - CRIANDO O BANCO DE DADOS E CONSULTAS SQL (MySQL)
-- Temas: CREATE DATABASE/TABLE, INSERT, SELECT (projeção, WHERE, ORDER BY),
--        UPDATE e DELETE — e, na seção extra final, os comandos DDL de
--        alteração de estrutura (ALTER TABLE: ADD, MODIFY, RENAME e
--        DROP COLUMN) e as exclusões: DROP TABLE e DROP DATABASE.
-- ============================================================================

-- ============================================================================
-- 1. CRIAÇÃO E SELEÇÃO DO BANCO DE DADOS
-- ============================================================================

-- CREATE DATABASE: cria um novo banco de dados — o "container" que abriga
-- as tabelas. Alternativa mais segura para não dar erro em nova execução:
-- CREATE DATABASE IF NOT EXISTS db_vendas;
CREATE DATABASE db_vendas;

-- USE: seleciona o banco que receberá os comandos seguintes (CREATE, SELECT,
-- INSERT...). Sem o USE, o MySQL não sabe em qual banco trabalhar.
USE db_vendas;

-- SHOW TABLES: lista as tabelas do banco selecionado.
-- Neste momento o banco ainda está vazio, por isso o resultado é "Empty set"
-- (a tabela tb_clientes só será criada na seção 2).
SHOW TABLES;

-- ============================================================================
-- 2. CRIAÇÃO DA TABELA (CREATE TABLE)
-- ============================================================================

-- CREATE TABLE: define a estrutura de uma tabela. Para cada coluna informamos:
--   NOME   TIPO   [RESTRIÇÕES]
-- Tipos usados aqui:
--   INT        -> números inteiros
--   VARCHAR(n) -> texto de tamanho variável, até n caracteres
--   DATE       -> data, gravada no formato 'AAAA-MM-DD'
-- Restrições (constraints) usadas aqui:
--   PRIMARY KEY    -> chave primária: identifica cada linha de forma ÚNICA,
--                     não pode repetir nem ser NULL
--   AUTO_INCREMENT -> o MySQL numera a coluna sozinho (1, 2, 3...) a cada
--                     INSERT, sem precisar passar o valor
--   NOT NULL       -> preenchimento obrigatório (rejeita a linha sem valor)
CREATE TABLE tb_clientes (
    id_cliente    INT AUTO_INCREMENT PRIMARY KEY,
    nome          VARCHAR(100)  NOT NULL,
    email         VARCHAR(120),
    cidade        VARCHAR(60),
    estado        VARCHAR(2),
    data_cadastro DATE
);

-- ============================================================================
-- 3. INSERÇÃO DE DADOS (INSERT)
-- ============================================================================

-- INSERT INTO ... VALUES: grava linhas (registros) na tabela.
--   - A lista de colunas entre parênteses define quais colunas recebem
--     valores e em que ordem; colunas fora da lista ficam NULL — aqui é o
--     caso do id_cliente, que o AUTO_INCREMENT preenche sozinho.
--   - Textos e datas sempre entre aspas simples '...'.
--   - Um único INSERT pode gravar VÁRIAS linhas de uma vez: cada tupla
--     (...), separada por vírgula, é uma linha — mais rápido que vários
--     INSERTs individuais.
INSERT INTO tb_clientes (nome, email, cidade, estado, data_cadastro)
VALUES ('Carla Mendes',  'carla.mendes@email.com',  'Belo Horizonte', 'MG', '2024-02-20'),
       ('Diego Ramos',   'diego.ramos@email.com',   'Curitiba',       'PR', '2024-03-08'),
       ('Elisa Prado',   'elisa.prado@email.com',   'São Paulo',      'SP', '2024-03-25'),
       ('Fábio Nunes',   'fabio.nunes@email.com',   'Salvador',       'BA', '2024-04-10'),
       ('Giovana Reis',  'giovana.reis@email.com',  'Recife',         'PE', '2024-05-02');

-- ============================================================================
-- 4. CONSULTAS COM SELECT
-- ============================================================================

-- SELECT *: o asterisco representa TODAS as colunas; sem WHERE, retorna
-- TODAS as linhas. Confira os 5 clientes gravados acima.
SELECT * FROM tb_clientes;

-- Projeção: em vez de *, lista-se só as colunas desejadas — o resultado
-- vem mais enxuto (aqui, apenas nome e cidade de cada cliente).
SELECT nome, cidade FROM tb_clientes;

-- WHERE: filtra as linhas — retorna somente os registros que atendem à
-- condição (clientes do estado de Pernambuco).
-- Obs. de sintaxe: o MySQL aceita aspas duplas "PE" para texto, mas o padrão
-- SQL — e o mais portável — é usar aspas simples: estado = 'PE'.
SELECT nome, cidade FROM tb_clientes WHERE estado = "PE";

-- ORDER BY: ordena o resultado pela coluna indicada em ordem CRESCENTE
-- (A -> Z). ASC é o padrão e pode ser omitido.
SELECT * FROM tb_clientes ORDER BY cidade;

-- ORDER BY ... DESC: mesma consulta em ordem DECRESCENTE (Z -> A).
SELECT * FROM tb_clientes ORDER BY cidade DESC;

-- ============================================================================
-- 5. ATUALIZANDO E APAGANDO REGISTROS (UPDATE / DELETE)
-- ============================================================================

-- UPDATE ... SET: altera o valor de colunas nos registros selecionados.
-- ATENÇÃO: o WHERE define QUEM será atualizado. Sem WHERE, o MySQL aplica
-- o novo e-mail a TODAS as linhas da tabela — um dos erros mais clássicos!
UPDATE tb_clientes
SET email = 'diego@email.com'
WHERE id_cliente = 2;

-- DELETE: remove registros da tabela (a ESTRUTURA permanece).
-- Novamente o WHERE define quem será apagado — sem ele, TODOS os registros
-- são excluídos (a tabela fica vazia, mas continua existindo).
DELETE FROM tb_clientes
WHERE id_cliente = 2;

-- Complemento: para esvaziar a tabela inteira de uma só vez (mais rápido
-- que DELETE sem WHERE), existe o comando TRUNCATE TABLE tb_clientes;

-- ============================================================================
-- 6. SEÇÃO EXTRA - ALTERAR ESTRUTURA, EXCLUIR TABELA E EXCLUIR BANCO (DDL)
-- ============================================================================

-- DDL (Data Definition Language) = linguagem de DEFINIÇÃO de dados: os
-- comandos que criam, alteram ou excluem ESTRUTURAS (bancos e tabelas):
-- CREATE, ALTER e DROP. Já os comandos usados até aqui (INSERT, UPDATE,
-- DELETE) são DML (Data Manipulation Language): manipulam os DADOS dentro
-- dessas estruturas.
-- ATENÇÃO: o DROP apaga de forma DEFINITIVA — sem pedir confirmação e sem
-- como desfazer. Como este banco é material de prática e será apagado no
-- final, os comandos reais ficam descomentados; em um banco de produção,
-- o cuidado precisa ser redobrado.
-- ORDEM DA SEÇÃO: primeiro o ALTER (a tabela precisa existir) e, por
-- último, as exclusões — a tabela e, só então, o banco.

-- ----------------------------------------------------------------------------
-- 6.1) ALTERAR A ESTRUTURA DA TABELA: ALTER TABLE
-- ----------------------------------------------------------------------------

-- ALTER TABLE: muda a estrutura de uma tabela SEM apagar os dados já
-- gravados. Ciclo completo abaixo usando o atributo telefone:
--   criar -> alterar estrutura -> renomear -> apagar.

-- 6.1.1) Criar um NOVO atributo (coluna) com ADD COLUMN:
-- todas as linhas já existentes recebem NULL na nova coluna.
ALTER TABLE tb_clientes ADD COLUMN telefone VARCHAR(20);

-- Conferindo: a coluna telefone aparece ao final, com NULL em todas as linhas.
SELECT * FROM tb_clientes;

-- Variação: para posicionar a coluna em outro lugar da tabela, use AFTER:
-- ALTER TABLE tb_clientes ADD COLUMN telefone VARCHAR(20) AFTER email;

-- 6.1.2) Alterar a ESTRUTURA da coluna (tipo/tamanho) com MODIFY COLUMN:
-- aqui o limite do telefone passa de 20 para 25 caracteres.
-- MODIFY muda tipo e restrições, mas NÃO muda o nome da coluna.
ALTER TABLE tb_clientes MODIFY COLUMN telefone VARCHAR(25);

-- Conferindo a nova definição da coluna telefone:
DESCRIBE tb_clientes;

-- 6.1.3) Alterar o NOME da coluna com RENAME COLUMN (MySQL 8.0+):
ALTER TABLE tb_clientes RENAME COLUMN telefone TO telefone_celular;

-- Conferindo o novo nome do atributo:
SELECT * FROM tb_clientes;

-- Em versões antigas (MySQL 5.x / MariaDB < 10.5), a alternativa é o CHANGE,
-- que renomeia e redefine a coluna de uma só vez:
-- ALTER TABLE tb_clientes CHANGE COLUMN telefone telefone_celular VARCHAR(25);

-- 6.1.4) Apagar o atributo da tabela com DROP COLUMN:
ALTER TABLE tb_clientes DROP COLUMN telefone_celular;

-- Conferindo: a coluna desapareceu e a estrutura voltou ao original.
SELECT * FROM tb_clientes;
DESCRIBE tb_clientes;

-- ----------------------------------------------------------------------------
-- 6.2) EXCLUIR TABELA: DROP TABLE
-- ----------------------------------------------------------------------------

-- DROP TABLE: exclui a TABELA inteira — a estrutura E os dados.
-- Diferença em relação ao DELETE (seção 5): o DELETE apaga linhas e mantém
-- a estrutura; o DROP apaga a própria tabela do banco.
DROP TABLE tb_clientes;

-- Conferindo: SHOW TABLES agora retorna "Empty set", pois tb_clientes era
-- a única tabela do banco.
SHOW TABLES;

-- ----------------------------------------------------------------------------
-- 6.3) EXCLUIR BANCO: DROP DATABASE
-- ----------------------------------------------------------------------------

-- DROP DATABASE: exclui o banco INTEIRO — todas as tabelas e todos os dados
-- de uma vez. É o "apagar no final": depois deste comando, db_vendas deixa
-- de existir (SHOW DATABASES; confirma que ele sumiu da lista).
DROP DATABASE db_vendas;
