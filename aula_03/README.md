# Documentação da Base de Dados `db_vendas` — Compre+

## 1. Visão geral

### Compre+

![Logo Compre+](logo_compre_mais.png)

A **Compre+** é uma marca fictícia utilizada como cenário de negócio para esta base de dados. O projeto representa uma operação de varejo com forte presença no comércio eletrônico, permitindo analisar vendas realizadas por diferentes canais, como **loja física, site e aplicativo**.

O cenário combina as características de um e-commerce com uma operação **omnichannel**. Dessa forma, a empresa pode acompanhar o desempenho das vendas considerando produtos, clientes, datas, lojas, regiões e canais de venda.

A base `db_vendas` representa esse cenário de vendas estruturado segundo o padrão **Star Schema**, adequado para análises e construção de indicadores de negócio.

O modelo possui uma tabela fato central, `fato_vendas`, e quatro tabelas dimensão:

- `dim_calendario`
- `dim_cliente`
- `dim_produto`
- `dim_loja`

A estrutura original é compatível com **MySQL 8.x** e contém aproximadamente 12 mil registros distribuídos entre as dimensões e a tabela fato. O script informa que a base foi gerada como uma **base de vendas "suja"**, ou seja, contém algumas inconsistências intencionais para exercícios de tratamento e preparação de dados.

O script também desativa temporariamente a verificação de chaves estrangeiras durante a carga e recria as tabelas existentes com os mesmos nomes.

### Cenário de negócio

Imagine a Compre+ como uma empresa de varejo que vende produtos para seus clientes por diferentes canais. Um cliente pode realizar uma compra pelo site, pelo aplicativo ou em uma loja física. Cada venda registra o produto adquirido, a quantidade, o preço praticado, o desconto, a data da venda, a loja ou canal utilizado e o status do pedido.

Esse cenário permite responder perguntas de negócio como:

- Quanto a Compre+ vendeu em determinado período?
- Quais produtos e categorias apresentam maior volume de vendas?
- Qual canal gera maior faturamento: site, aplicativo ou loja física?
- Quais regiões apresentam melhor desempenho?
- Quais clientes realizam mais compras?
- Qual é o impacto dos pedidos devolvidos nos resultados?

A dimensão `dim_loja` representa os pontos de venda e canais da operação. Portanto, embora o projeto tenha como foco o comércio eletrônico, o modelo também contempla os canais físicos e o aplicativo, caracterizando um cenário omnichannel.

### Identidade visual

A logo abaixo representa a marca fictícia **Compre+** e pode ser utilizada na documentação, nos dashboards e nas atividades relacionadas ao projeto.



## 2. Arquitetura do modelo

O modelo segue a arquitetura de **Star Schema**:

```text
                         dim_calendario
                               |
                               | 1:N
                               |
dim_cliente  ---- 1:N ----  fato_vendas  ---- N:1 ---- dim_produto
                               |
                               | 1:N
                               |
                           dim_loja
```

A tabela `fato_vendas` ocupa o centro do modelo e mantém relacionamentos diretos com todas as dimensões. Esse desenho caracteriza uma estrela: a tabela fato está no centro e as dimensões ficam ao seu redor.

### Imagem 1 — DER somente com as entidades



```mermaid
erDiagram
    DIM_CALENDARIO ||--o{ FATO_VENDAS : "1:N"
    DIM_CLIENTE ||--o{ FATO_VENDAS : "1:N"
    DIM_PRODUTO ||--o{ FATO_VENDAS : "1:N"
    DIM_LOJA ||--o{ FATO_VENDAS : "1:N"
```



### Imagem 2 — DER com atributos, modelo lógico



```mermaid
erDiagram
    DIM_CALENDARIO ||--o{ FATO_VENDAS : "1:N"
    DIM_CLIENTE ||--o{ FATO_VENDAS : "1:N"
    DIM_PRODUTO ||--o{ FATO_VENDAS : "1:N"
    DIM_LOJA ||--o{ FATO_VENDAS : "1:N"

    DIM_CALENDARIO {
        int id_data PK
        date data
        smallint ano
        tinyint trimestre
        tinyint mes
        string nome_mes
        tinyint dia
        string dia_semana
        tinyint numero_dia_semana
        boolean fim_de_semana
    }

    DIM_CLIENTE {
        int id_cliente PK
        string nome
        string email
        string telefone
        string genero
        date data_nascimento
        string cidade
        string estado
        string data_cadastro
    }

    DIM_PRODUTO {
        int id_produto PK
        string nome_produto
        string categoria
        string subcategoria
        string marca
        decimal custo
        decimal preco_lista
    }

    DIM_LOJA {
        int id_loja PK
        string nome_loja
        string canal
        string cidade
        string estado
        string regiao
    }

    FATO_VENDAS {
        int id_venda PK
        int id_cliente FK
        int id_produto FK
        int id_loja FK
        int id_data FK
        date data_venda
        date data_entrega
        int quantidade
        decimal preco_unitario
        decimal desconto
        decimal valor_total
        string status_pedido
    }
```



### Imagem 3 — DER com atributos, modelo físico MySQL



```mermaid
erDiagram
    DIM_CALENDARIO ||--o{ FATO_VENDAS : "1:N"
    DIM_CLIENTE ||--o{ FATO_VENDAS : "1:N"
    DIM_PRODUTO ||--o{ FATO_VENDAS : "1:N"
    DIM_LOJA ||--o{ FATO_VENDAS : "1:N"

    DIM_CALENDARIO {
        INT id_data PK
        DATE data
        SMALLINT ano
        TINYINT trimestre
        TINYINT mes
        VARCHAR(15) nome_mes
        TINYINT dia
        VARCHAR(15) dia_semana
        TINYINT numero_dia_semana
        TINYINT fim_de_semana
    }

    DIM_CLIENTE {
        INT id_cliente PK
        VARCHAR(100) nome
        VARCHAR(120) email
        VARCHAR(20) telefone
        VARCHAR(15) genero
        DATE data_nascimento
        VARCHAR(60) cidade
        CHAR(2) estado
        VARCHAR(10) data_cadastro
    }

    DIM_PRODUTO {
        INT id_produto PK
        VARCHAR(120) nome_produto
        VARCHAR(40) categoria
        VARCHAR(40) subcategoria
        VARCHAR(40) marca
        DECIMAL(10_2) custo
        VARCHAR(12) preco_lista
    }

    DIM_LOJA {
        INT id_loja PK
        VARCHAR(60) nome_loja
        VARCHAR(20) canal
        VARCHAR(60) cidade
        CHAR(2) estado
        VARCHAR(20) regiao
    }

    FATO_VENDAS {
        INT id_venda PK
        INT id_cliente FK
        INT id_produto FK
        INT id_loja FK
        INT id_data FK
        DATE data_venda
        DATE data_entrega
        INT quantidade
        DECIMAL(10_2) preco_unitario
        DECIMAL(4_2) desconto
        DECIMAL(12_2) valor_total
        VARCHAR(15) status_pedido
    }
```



## 3. Tabela fato e granularidade

### `fato_vendas`

A tabela `fato_vendas` registra os eventos de venda.

A **granularidade** da tabela é:

> **Uma linha representa uma ocorrência de venda de um produto, em uma loja, para uma determinada data.**

Essa definição é importante porque determina o significado de cada registro e evita interpretações incorretas durante as análises.

### Chave primária

`id_venda`

Identifica exclusivamente cada registro de venda.

### Chaves estrangeiras

- `id_cliente` → `dim_cliente.id_cliente`
- `id_produto` → `dim_produto.id_produto`
- `id_loja` → `dim_loja.id_loja`
- `id_data` → `dim_calendario.id_data`

`id_cliente` permite valor `NULL`, pois a própria base prevê vendas sem cliente identificado.

### Medidas

As principais medidas disponíveis são:

| Coluna | Tipo | Descrição |
|---|---|---|
| `quantidade` | INT | Quantidade de unidades vendidas |
| `preco_unitario` | DECIMAL(10,2) | Preço unitário praticado na venda |
| `desconto` | DECIMAL(4,2) | Percentual de desconto aplicado |
| `valor_total` | DECIMAL(12,2) | Valor total da venda após o desconto |

O `valor_total` é documentado no script como:

```text
quantidade × preco_unitario × (1 - desconto)
```

### Outros atributos da venda

| Coluna | Descrição |
|---|---|
| `data_venda` | Data efetiva da venda |
| `data_entrega` | Data da entrega |
| `status_pedido` | Situação do pedido, como `Entregue` ou `Devolvido` |

## 4. Dimensões

### 4.1 `dim_calendario`

A dimensão calendário permite analisar as vendas por diferentes perspectivas de tempo.

| Atributo | Descrição |
|---|---|
| `id_data` | Chave da dimensão no formato `AAAAMMDD` |
| `data` | Data completa |
| `ano` | Ano |
| `trimestre` | Número do trimestre |
| `mes` | Número do mês |
| `nome_mes` | Nome do mês |
| `dia` | Dia do mês |
| `dia_semana` | Nome do dia da semana |
| `numero_dia_semana` | Número do dia da semana |
| `fim_de_semana` | Indicador de fim de semana |

A dimensão possui **1.096 registros**, cobrindo o período de 2023 a 2025.

### 4.2 `dim_cliente`

Armazena as características dos clientes utilizadas para segmentação das vendas.

| Atributo | Descrição |
|---|---|
| `id_cliente` | Chave do cliente |
| `nome` | Nome do cliente |
| `email` | E-mail |
| `telefone` | Telefone |
| `genero` | Gênero informado no cadastro |
| `data_nascimento` | Data de nascimento |
| `cidade` | Cidade |
| `estado` | Unidade federativa |
| `data_cadastro` | Data de cadastro |

A dimensão possui **500 clientes**.

### 4.3 `dim_produto`

Armazena as características dos produtos comercializados.

| Atributo | Descrição |
|---|---|
| `id_produto` | Chave do produto |
| `nome_produto` | Nome do produto |
| `categoria` | Categoria |
| `subcategoria` | Subcategoria |
| `marca` | Marca |
| `custo` | Custo do produto |
| `preco_lista` | Preço de lista |

A dimensão possui **500 produtos**.

### 4.4 `dim_loja`

Representa os canais e locais de venda.

| Atributo | Descrição |
|---|---|
| `id_loja` | Chave da loja |
| `nome_loja` | Nome da loja ou canal |
| `canal` | Canal de venda: `Online`, `App` ou `Física` |
| `cidade` | Cidade |
| `estado` | Unidade federativa |
| `regiao` | Região do Brasil |

A dimensão possui **30 lojas/canais**.

## 5. Relacionamentos

O modelo possui quatro relacionamentos principais, todos partindo de uma dimensão para a tabela fato.

| Dimensão | Chave | Fato | Cardinalidade |
|---|---|---|---|
| `dim_calendario` | `id_data` | `fato_vendas.id_data` | 1:N |
| `dim_cliente` | `id_cliente` | `fato_vendas.id_cliente` | 1:N |
| `dim_produto` | `id_produto` | `fato_vendas.id_produto` | 1:N |
| `dim_loja` | `id_loja` | `fato_vendas.id_loja` | 1:N |

Esse desenho é uma característica importante do Star Schema: **as dimensões se relacionam diretamente com a fato e não entre si**.

## 6. Por que este modelo é um Star Schema?

O modelo atende aos principais elementos de um Star Schema:

1. Existe uma **tabela fato central**.
2. A fato contém as **medidas** utilizadas nos cálculos analíticos.
3. As dimensões armazenam os **contextos de análise**.
4. As dimensões possuem relacionamento direto com a fato.
5. Não existem dimensões intermediárias entre a fato e as dimensões apresentadas.
6. O modelo permite análises por tempo, cliente, produto e loja.

Na prática, consultas analíticas podem responder perguntas como:

- Qual foi o faturamento por mês?
- Qual produto vendeu mais unidades?
- Qual categoria gerou maior receita?
- Qual loja teve maior faturamento?
- Como as vendas se distribuem por região?
- Qual foi o volume de vendas por canal?
- Qual o valor de vendas devolvidas?
- Como as vendas evoluíram ao longo dos anos?

## 7. Características da base

A base contém:

| Elemento | Quantidade |
|---|---:|
| `dim_calendario` | 1.096 registros |
| `dim_cliente` | 500 registros |
| `dim_produto` | 500 registros |
| `dim_loja` | 30 registros |
| `fato_vendas` | 10.000 registros |

As vendas estão distribuídas entre **01/01/2023 e 31/12/2025**. A data de entrega pode avançar para 2026, pois algumas vendas realizadas no final de 2025 possuem entrega posterior à data da venda.



## 8. Convenções e nomenclatura

A estrutura utiliza uma convenção simples e adequada para um modelo dimensional:

- prefixo `dim_` para dimensões;
- prefixo `fato_` para tabelas fato;
- nomes em `snake_case`;
- chaves identificadas pelo prefixo `id_`;
- chaves primárias e estrangeiras com nomes correspondentes entre as tabelas.

Essa convenção facilita a leitura do modelo e a identificação do papel de cada tabela.

## 9. Modelo físico MySQL

A implementação utiliza:

```text
MySQL 8.x
InnoDB
UTF-8 / utf8mb4
```

As chaves primárias das dimensões de cliente, produto e loja utilizam `AUTO_INCREMENT`. A chave da dimensão calendário é formada pelo próprio valor da data no formato `AAAAMMDD`.

A tabela fato possui `id_venda` como chave primária `AUTO_INCREMENT`.

As chaves estrangeiras estão declaradas explicitamente no `CREATE TABLE` de `fato_vendas`.

## 10. Observações de modelagem

O modelo atual já apresenta uma estrutura adequada para um **ambiente analítico baseado em Star Schema**.

Não é necessário transformar as dimensões em novas tabelas apenas para normalizar atributos como categoria, marca, cidade ou região. Em um modelo dimensional, manter atributos descritivos dentro das dimensões é frequentemente desejável porque simplifica as consultas analíticas.

Portanto, a documentação deve preservar a distinção:

```text
                 CONTEXTO DE ANÁLISE
                        |
        +---------------+---------------+
        |               |               |
     Cliente          Produto          Loja
        |               |               |
        +---------------+---------------+
                        |
                   Calendário
                        |
                        v
                  Fato Vendas
```

O objetivo do modelo dimensional é facilitar a análise, e não reproduzir necessariamente a estrutura altamente normalizada de um sistema transacional.

## 11. Resumo do modelo

| Tipo | Tabela | Função |
|---|---|---|
| Fato | `fato_vendas` | Registra as vendas e suas medidas |
| Dimensão | `dim_calendario` | Permite análise temporal |
| Dimensão | `dim_cliente` | Permite análise por cliente |
| Dimensão | `dim_produto` | Permite análise por produto |
| Dimensão | `dim_loja` | Permite análise por loja, canal e região |

### Estrutura conceitual

```text
dim_calendario
      |
      |
dim_cliente ---- fato_vendas ---- dim_produto
      |
      |
   dim_loja
```

A estrutura deve ser interpretada como uma estrela em que `fato_vendas` é o centro e as quatro dimensões fornecem os diferentes contextos para análise.
