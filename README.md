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

A tabela será atualizada conforme novas aulas forem adicionadas ao repositório.

## 🗂️ Estrutura do repositório

```text
mysql_ad/
│
├── aula_01/
│
├── aulas_02_03/
│
├── aula_04/
│
├── base/
│
├── lab_01/
│
├── lab_02/
│
├── wb_dark_theme/
│
└── README.md
```

A estrutura será ampliada conforme novas aulas forem adicionadas.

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