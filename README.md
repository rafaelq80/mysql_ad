# SQL com MySQL para Análise de Dados

<div align="center"><img width="250px" src="https://i.imgur.com/zx4aW9R.png" title="source: imgur.com" /></div>

Repositório com os materiais das aulas de **SQL utilizando MySQL**, desenvolvidos para a formação em **Análise de Dados**.

Os conteúdos apresentam os comandos de forma progressiva, utilizando exemplos práticos para que os alunos possam compreender como consultar, inserir, alterar e excluir dados, além de explorar recursos de filtragem e organização de resultados.

## 🎯 Objetivo

O objetivo do material é desenvolver, de forma gradual, a capacidade de **ler, escrever e compreender comandos SQL**, utilizando o MySQL para trabalhar com dados em situações práticas de Análise de Dados.

## 📚 Conteúdo das aulas

| Aula | Principais conteúdos | Material |
|---|---|---|
| **Base de Dados** | Base de dados utilizada nas aulas. O banco `**db_vendas**` reúne dados de vendas realizadas entre **2023 e 2025** pela empresa fictícia **Compre +**, uma rede varejista com operações por meio de **lojas físicas, aplicativo e comércio online**, atendendo clientes em todo o Brasil. | 📁 [`base`](./base) |
| **Tutorial - Modo Dark** | Tutorial de configuração do Modo Dark do editor do MySQL Workbench | 📁 [`wb_dark_theme`](./wb_dark_theme) |
| **Aula 01** | Criação e seleção de banco de dados; criação de tabelas; inserção, consulta, atualização e exclusão de registros; alteração da estrutura de tabelas; exclusão de tabelas e bancos | 📁 [`aula_01`](./aula_01) |
| **Aulas 02 e 03** | Exploração de tabelas; `SELECT`; `WHERE`; `ORDER BY`; `LIMIT`; `AS`; operadores aritméticos e de comparação; `AND`, `OR` e `NOT`; `COUNT()`; `IN`, `NOT IN` e `BETWEEN`; tratamento de `NULL`; `LIKE`; Collation | 📁 [`aulas_02_03`](./aulas_02_03) |
| **Aula 04** | funções de agregação (COUNT, SUM, AVG, MAX, MIN), valores únicos com DISTINCT, arredondamento com ROUND, agrupamento com GROUP BY, filtragem de grupos com HAVING (WHERE × HAVING) e formatação de números e datas (FORMAT, CONCAT, REPLACE, DATE_FORMAT). | 📁 [`aula_04`](./aula_04) |
| **Aula 05** | **Laboratório 01 - Entregar no Canvas** | 📁 [`laba_01`](./lab_01) |
| **Aula 06** | INNER JOIN (só linhas com correspondência nos dois lados), LEFT JOIN e RIGHT JOIN (preserva um dos lados mesmo sem par), ANTI-JOIN com IS NULL (encontrar as linhas sem correspondência) e simulação do FULL JOIN com UNION (o MySQL não tem esse comando pronto). **Extras:** alias de tabela com AS e filtro usando colunas de qualquer tabela da junção. | 📁 [`aula_06`](./aula_06) |
| **Aula 07** | JOIN combinado com funções de agregação (COUNT, SUM, AVG), GROUP BY       sobre colunas de outras tabelas, rankings com ORDER BY + LIMIT, filtragem de grupos com HAVING, esquema estrela com 2, 3 e 4 tabelas (a nova dimensão dim_calendario), LEFT JOIN + agregação (COUNT(*) vs COUNT(coluna), COALESCE e IFNULL para tratar NULL). | 📁 [`aula_07`](./aula_07) |
| **Aula 08** | **Laboratório 02 - Entregar no Canvas** | 📁 [`laba_02`](./lab_02) |
| **Aula 09** | CASE na forma pesquisada (WHEN ... THEN ... ELSE ... END), a ordem das condições (o primeiro WHEN verdadeiro vence), condições compostas com AND, CASE com IN, CASE aninhado, CASE na forma simples dentro do ORDER BY (ordenação personalizada), função IF() e IFNULL() para substituir valores NULL. | 📁 [`aula_09`](./aula_09) |
| **Aula 10** | Sub Consulta escalar no WHERE e no HAVING, IN (subconsulta que devolve uma lista), EXISTS e NOT EXISTS (subconsulta correlacionada e alternativa ao anti-join), UNION para combinar dois rankings e os quantificadores ANY e ALL. | 📁 [`aula_10`](./aula_10) |
| **Aula 11** | - Funções de texto (LOWER, UPPER, TRIM, CONCAT, LEFT, RIGHT, POSITION, SUBSTRING, CHAR_LENGTH), conversão de tipos (CAST)<br/>- Funções de data  (NOW, CURDATE, DATEDIFF, YEAR, MONTH, DAY) e formatação de saída (DATE_FORMAT, FORMAT). <br/>- FAXINA DOS DADOS:  backup com CREATE TABLE AS SELECT, UPDATE em massa, ALTER TABLE  (ADD COLUMN / MODIFY), diagnóstico de duplicatas com COLLATE, correção com CASE e o cliente sentinela -1 eliminando os NULL. | 📁 [`aula_11`](./aula_11) |

A tabela será atualizada conforme novas aulas forem adicionadas ao repositório.

## 🐬 Ferramentas

| Ferramenta | Descrição | Link |
|---|---|---|
| **MySQL Community Server** | Sistema gerenciador de banco de dados utilizado nas aulas | [Download MySQL Community Server](https://dev.mysql.com/downloads/mysql/?utm_source=chatgpt.com) |
| **MySQL Workbench** | Ferramenta utilizada para executar comandos SQL, visualizar resultados e trabalhar com bancos de dados | [Download MySQL Workbench](https://dev.mysql.com/downloads/workbench/?utm_source=chatgpt.com) |

## 📖 Documentação oficial

Consulte a documentação oficial do MySQL para pesquisar comandos, cláusulas, funções, tipos de dados e outros recursos do sistema.

| Recurso | Descrição | Link |
|---|---|---|
| **W3Schools - SQL** | Tutorial sobre SQL | [W3Schools](https://www.w3schools.com/sql/) |
| **MySQL 8.4 Reference Manual** | Documentação oficial de referência do MySQL | [MySQL 8.4 Reference Manual](https://dev.mysql.com/doc/refman/8.4/en/?utm_source=chatgpt.com) |
| **Tutorial do MySQL** | Introdução ao uso do MySQL, incluindo conexão, consultas e criação de bancos de dados | [MySQL Tutorial](https://dev.mysql.com/doc/refman/8.4/en/tutorial.html?utm_source=chatgpt.com) |

> **Dica:** durante as aulas, utilize a documentação oficial como fonte de consulta para entender a sintaxe e o funcionamento dos comandos apresentados.