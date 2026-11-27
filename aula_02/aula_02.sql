-- Criar o Banco de dados db_vendas
CREATE DATABASE db_vendas;

-- Selecionar Banco de dados
USE db_vendas;

-- Visualizar as tabelas do Banco de dados
SHOW TABLES;

-- Criar a tabela clientes
CREATE TABLE tb_clientes (
    id_cliente    INT AUTO_INCREMENT PRIMARY KEY,
    nome          VARCHAR(100)  NOT NULL,
    email         VARCHAR(120),
    cidade        VARCHAR(60),
    estado        VARCHAR(2),
    data_cadastro DATE
);

-- Inserir dados na tabela
INSERT INTO tb_clientes (nome, email, cidade, estado, data_cadastro)
VALUES ('Carla Mendes',  'carla.mendes@email.com',  'Belo Horizonte', 'MG', '2024-02-20'),
       ('Diego Ramos',   'diego.ramos@email.com',   'Curitiba',       'PR', '2024-03-08'),
       ('Elisa Prado',   'elisa.prado@email.com',   'São Paulo',      'SP', '2024-03-25'),
       ('Fábio Nunes',   'fabio.nunes@email.com',   'Salvador',       'BA', '2024-04-10'),
       ('Giovana Reis',  'giovana.reis@email.com',  'Recife',         'PE', '2024-05-02');
       
-- Listar todos os dados da tabela
SELECT * FROM tb_clientes;

-- Listar apenas o nome e a cidade
SELECT nome, cidade FROM tb_clientes;

-- Listar apenas o nome e a cidade, cujo estado seja = PE
SELECT nome, cidade FROM tb_clientes WHERE estado = "PE";

-- Listar todos os dados da tabela ordenandos por cidade em ordem crescente
SELECT * FROM tb_clientes ORDER BY cidade;

-- Listar todos os dados da tabela ordenandos por cidade em ordem decrescente
SELECT * FROM tb_clientes ORDER BY cidade DESC;

-- Atualizar o e-mail do cliente cujo id = 2
UPDATE tb_clientes
SET email = 'diego@email.com'
WHERE id_cliente = 2;

-- Apagar o cliente cujo id = 2
DELETE FROM tb_clientes
WHERE id_cliente = 2;
