# Documentação da Base de Dados  — Compre+

## 1. Visão geral

<div align="center"><img width="50%" src="logo_compre_mais.png" title="source: imgur.com" /></div>

A **Compre+** é uma marca fictícia utilizada como cenário de negócio para esta base de dados. O projeto representa uma operação de varejo com presença em diferentes canais de venda, incluindo **lojas físicas, site e aplicativo**.

O cenário combina características de **e-commerce e operação omnichannel (multicanal integrado)**, permitindo analisar as vendas sob diferentes perspectivas, como produtos, clientes, datas, lojas, regiões e canais de venda.

A base de dados `db_vendas` representa esse cenário utilizando o modelo dimensional **Star Schema**, adequado para consultas analíticas e construção de indicadores de negócio.

O modelo é composto por uma tabela fato central e quatro dimensões:

- `fato_vendas`
- `dim_calendario`
- `dim_cliente`
- `dim_produto`
- `dim_loja`

A estrutura é compatível com **MySQL 8.x** e contém aproximadamente **12 mil registros**, distribuídos entre as tabelas de dimensão e a tabela fato.

A base foi criada como uma **base de vendas "suja"**, contendo algumas inconsistências intencionais que podem ser utilizadas em exercícios de exploração, tratamento e preparação de dados.

O script de criação também desativa temporariamente a verificação das chaves estrangeiras durante a carga e recria as tabelas existentes com os mesmos nomes.

### Cenário de negócio

A Compre+ é uma empresa fictícia de varejo que comercializa produtos por diferentes canais. Um cliente pode realizar uma compra pelo site, pelo aplicativo ou em uma loja física.

Cada venda registra informações como:

- produto adquirido;
- quantidade;
- preço praticado;
- desconto;
- data da venda;
- loja ou canal utilizado;
- status do pedido.

Esse cenário permite realizar análises como:

- Quanto a Compre+ vendeu em determinado período?
- Quais produtos ou categorias apresentam maior volume de vendas?
- Qual canal apresenta maior faturamento?
- Quais regiões apresentam melhor desempenho?
- Quais clientes realizam mais compras?
- Qual é o impacto dos pedidos devolvidos nos resultados?

A dimensão `dim_loja` representa os pontos de venda e os canais utilizados pela empresa. Dessa forma, o modelo contempla **lojas físicas, site e aplicativo**, caracterizando um cenário omnichannel.

## 2. Arquitetura do modelo

O banco de dados segue a arquitetura **Star Schema**, ou modelo estrela.

<div align="center"><img src="diagramas/star_schema_01.svg" title="source: imgur.com" /></div>

A tabela `fato_vendas` ocupa o centro do modelo e mantém relacionamentos diretos com as quatro dimensões.

Essa organização caracteriza uma estrela: a **tabela fato fica no centro** e as **dimensões ficam ao seu redor**, fornecendo os diferentes contextos para análise.

### 2.1 DER — Modelo Conceitual

<div align="center"><img src="diagramas/der_modelo.svg" title="source: imgur.com" /></div>

### 2.2 DER — Modelo Lógico

<div align="center"><img src="diagramas/der_logico.svg" title="source: imgur.com" /></div>

### 2.3 DER — Modelo ísico MySQL

<div align="center"><img src="diagramas/der_fisico.svg" title="source: imgur.com" /></div>

## 3. Tabela fato e granularidade

### `fato_vendas`

A tabela `fato_vendas` registra os eventos de venda.

A **granularidade** da tabela é:

> **Uma linha representa uma ocorrência de venda de um produto, em uma loja, para uma determinada data.**

A definição da granularidade é fundamental para interpretar corretamente os registros e realizar análises sobre a tabela fato.

### Chave primária

| Coluna     | Tabela        |
| ---------- | ------------- |
| `id_venda` | `fato_vendas` |

Identifica exclusivamente cada registro de venda.

### Chaves estrangeiras

| Coluna       | Referência               |
| ------------ | ------------------------ |
| `id_cliente` | `dim_cliente.id_cliente` |
| `id_produto` | `dim_produto.id_produto` |
| `id_loja`    | `dim_loja.id_loja`       |
| `id_data`    | `dim_calendario.id_data` |

A coluna `id_cliente` permite valores `NULL`, pois a base prevê situações em que uma venda não possui cliente identificado.

### Medidas

| Coluna           | Tipo            | Descrição                            |
| ---------------- | --------------- | ------------------------------------ |
| `quantidade`     | `INT`           | Quantidade de unidades vendidas      |
| `preco_unitario` | `DECIMAL(10,2)` | Preço unitário praticado na venda    |
| `desconto`       | `DECIMAL(4,2)`  | Percentual de desconto aplicado      |
| `valor_total`    | `DECIMAL(12,2)` | Valor total da venda após o desconto |

O `valor_total` é calculado conforme:
$$
\text{valor\_total} = \text{quantidade} \times \text{preco\_unitario} \times (1 - \text{desconto})
$$


### Outros atributos da venda

| Coluna          | Descrição                                          |
| --------------- | -------------------------------------------------- |
| `data_venda`    | Data efetiva da venda                              |
| `data_entrega`  | Data da entrega                                    |
| `status_pedido` | Situação do pedido, como `Entregue` ou `Devolvido` |

## 4. Dimensões

### 4.1 `dim_calendario`

A dimensão calendário permite analisar as vendas sob diferentes perspectivas de tempo.

| Atributo            | Descrição                               |
| ------------------- | --------------------------------------- |
| `id_data`           | Chave da dimensão no formato `AAAAMMDD` |
| `data`              | Data completa                           |
| `ano`               | Ano                                     |
| `trimestre`         | Número do trimestre                     |
| `mes`               | Número do mês                           |
| `nome_mes`          | Nome do mês                             |
| `dia`               | Dia do mês                              |
| `dia_semana`        | Nome do dia da semana                   |
| `numero_dia_semana` | Número do dia da semana                 |
| `fim_de_semana`     | Indicador de fim de semana              |

A dimensão possui **1.096 registros**, cobrindo o período de 2023 a 2025.

### 4.2 `dim_cliente`

Armazena as características dos clientes utilizadas nas análises das vendas.

| Atributo          | Descrição                    |
| ----------------- | ---------------------------- |
| `id_cliente`      | Chave do cliente             |
| `nome`            | Nome do cliente              |
| `email`           | E-mail                       |
| `telefone`        | Telefone                     |
| `genero`          | Gênero informado no cadastro |
| `data_nascimento` | Data de nascimento           |
| `cidade`          | Cidade                       |
| `estado`          | Unidade federativa           |
| `data_cadastro`   | Data de cadastro             |

A dimensão possui **500 clientes**.

### 4.3 `dim_produto`

Armazena as características dos produtos comercializados.

| Atributo       | Descrição        |
| -------------- | ---------------- |
| `id_produto`   | Chave do produto |
| `nome_produto` | Nome do produto  |
| `categoria`    | Categoria        |
| `subcategoria` | Subcategoria     |
| `marca`        | Marca            |
| `custo`        | Custo do produto |
| `preco_lista`  | Preço de lista   |

A dimensão possui **500 produtos**.

### 4.4 `dim_loja`

Representa os locais e canais de venda da operação.

| Atributo    | Descrição                                   |
| ----------- | ------------------------------------------- |
| `id_loja`   | Chave da loja                               |
| `nome_loja` | Nome da loja ou canal                       |
| `canal`     | Canal de venda: `Online`, `App` ou `Física` |
| `cidade`    | Cidade                                      |
| `estado`    | Unidade federativa                          |
| `regiao`    | Região do Brasil                            |

A dimensão possui **30 lojas/canais**.

## 5. Relacionamentos

O modelo possui quatro relacionamentos principais entre as dimensões e a tabela fato.

| Dimensão         | Chave        | Tabela fato              | Cardinalidade |
| ---------------- | ------------ | ------------------------ | ------------- |
| `dim_calendario` | `id_data`    | `fato_vendas.id_data`    | 1:N           |
| `dim_cliente`    | `id_cliente` | `fato_vendas.id_cliente` | 1:N           |
| `dim_produto`    | `id_produto` | `fato_vendas.id_produto` | 1:N           |
| `dim_loja`       | `id_loja`    | `fato_vendas.id_loja`    | 1:N           |

No modelo, as dimensões se relacionam **diretamente com a tabela fato** e não entre si.

## 6. Características do Star Schema

O modelo apresenta as principais características de um **Star Schema**:

1. Uma **tabela fato central**;
2. Medidas armazenadas na tabela fato;
3. Dimensões que representam os diferentes contextos de análise;
4. Relacionamentos diretos entre fato e dimensões;
5. Estrutura simples para consultas analíticas;
6. Possibilidade de analisar os dados por diferentes perspectivas.

As dimensões permitem analisar as vendas por:

- tempo;
- cliente;
- produto;
- loja;
- canal;
- região.

Com esse modelo, é possível responder perguntas de negócio como:

- Qual foi o faturamento por mês?
- Qual produto vendeu mais unidades?
- Qual categoria apresentou maior faturamento?
- Qual loja apresentou melhor desempenho?
- Como as vendas se distribuem por região?
- Qual canal apresentou maior volume de vendas?
- Qual foi o valor das vendas devolvidas?
- Como as vendas evoluíram ao longo dos anos?

## 7. Características da base

| Elemento         | Quantidade       |
| ---------------- | ---------------- |
| `dim_calendario` | 1.096 registros  |
| `dim_cliente`    | 500 registros    |
| `dim_produto`    | 500 registros    |
| `dim_loja`       | 30 registros     |
| `fato_vendas`    | 10.000 registros |

As vendas estão distribuídas entre **01/01/2023 e 31/12/2025**.

A `data_entrega` pode avançar para 2026, pois algumas vendas realizadas no final de 2025 possuem entrega posterior à data da venda.

## 8. Convenções e nomenclatura

A estrutura utiliza uma convenção simples para facilitar a identificação das tabelas e de seus papéis no modelo dimensional:

- prefixo `dim_` para tabelas dimensão;
- prefixo `fato_` para a tabela fato;
- nomes utilizando `snake_case`;
- prefixo `id_` para chaves identificadoras;
- nomes correspondentes para chaves primárias e estrangeiras relacionadas.

Exemplo:

```mermaid
flowchart TD
    A["dim_cliente.id_cliente<br/>PK"] -->|FK| B["fato_vendas.id_cliente"]
```

Essa convenção facilita a leitura do modelo e a identificação dos relacionamentos.

## 9. Modelo físico MySQL

A implementação utiliza:

| Característica                 | Configuração      | Descrição                                                    |
| ------------------------------ | ----------------- | ------------------------------------------------------------ |
| **SGBD**                       | MySQL 8.x         | Sistema Gerenciador de Banco de Dados Relacional.            |
| **Mecanismo de armazenamento** | InnoDB            | É o mecanismo de armazenamento padrão do MySQL. Oferece recursos importantes para bancos de dados, como **transações**, **controle de concorrência** e **chaves estrangeiras**, ajudando a garantir a integridade dos dados. |
| **Codificação de caracteres**  | UTF-8 / `utf8mb4` | É a codificação utilizada para armazenar textos. O `utf8mb4` oferece suporte completo a caracteres Unicode, permitindo armazenar **acentos, caracteres especiais, símbolos e emojis**. |

As chaves primárias das dimensões de cliente, produto e loja utilizam `AUTO_INCREMENT`.

A chave da dimensão calendário utiliza o próprio valor da data no formato `AAAAMMDD`.

A tabela fato utiliza `id_venda` como chave primária com `AUTO_INCREMENT`.

As chaves estrangeiras estão declaradas explicitamente na tabela `fato_vendas`.

## 10. Observações de modelagem

O modelo apresenta uma estrutura adequada para um **ambiente analítico baseado em Star Schema**.

Em um modelo dimensional, atributos descritivos como categoria, marca, cidade e região podem permanecer diretamente nas dimensões. Isso evita a necessidade de criar tabelas adicionais apenas para normalizar esses atributos e mantém as consultas analíticas mais simples.

O objetivo do modelo dimensional é facilitar a análise dos dados. Por isso, sua estrutura não precisa reproduzir necessariamente o mesmo nível de normalização de um sistema transacional.

De forma simplificada:

<div align="center"><img src="diagramas/contextos_de_analise.svg" title="source: imgur.com" /></div>

A tabela `fato_vendas` concentra os eventos e medidas, enquanto as dimensões fornecem os diferentes contextos utilizados nas análises.

## 11. Resumo do modelo

| Tipo         | Tabela           | Função                                    |
| ------------ | ---------------- | ----------------------------------------- |
| **Fato**     | `fato_vendas`    | Registra as vendas e suas medidas         |
| **Dimensão** | `dim_calendario` | Permite análises temporais                |
| **Dimensão** | `dim_cliente`    | Permite análises por cliente              |
| **Dimensão** | `dim_produto`    | Permite análises por produto              |
| **Dimensão** | `dim_loja`       | Permite análises por loja, canal e região |

### Estrutura conceitual

<div align="center"><img src="diagramas/star_schema_02.svg" title="source: imgur.com" /></div>

A estrutura representa um **Star Schema**, no qual `fato_vendas` ocupa o centro e as quatro dimensões fornecem os diferentes contextos para análise.