# O Modelo Star Schema na Análise de Dados

## 1. Introdução

Na análise de dados, frequentemente precisamos combinar informações de diferentes áreas para responder a perguntas como:

- Qual foi o faturamento por mês?
- Quais produtos tiveram maior volume de vendas?
- Qual região apresentou o melhor resultado?
- Quais clientes realizaram mais compras?
- Como as vendas se comportaram ao longo do ano?

Para responder a essas perguntas, os dados precisam estar organizados de forma que facilite sua consulta, combinação e análise. Uma das estruturas mais utilizadas para isso é o **Star Schema**, também conhecido como **Modelo Estrela**.

Esse modelo é comum em projetos de Business Intelligence (BI), Data Warehousing e construção de dashboards. Seu objetivo é organizar os dados para que possam ser analisados por diferentes perspectivas.

## 2. O que é Star Schema?

Star Schema é um modelo de organização de dados composto por uma tabela central, chamada **Tabela Fato**, conectada a outras tabelas, chamadas **Tabelas Dimensão**.

Recebe o nome de Modelo Estrela porque a tabela fato fica no centro, enquanto as dimensões ficam ao seu redor.

Imagine uma empresa que deseja analisar suas vendas. Ela pode querer descobrir quanto vendeu, quais produtos foram vendidos, quem realizou as compras, em quais lojas e em quais datas.

Nesse cenário:

- A tabela fato registra as vendas.
- As dimensões apresentam os detalhes sobre clientes, produtos, lojas e calendário.

<div align="center"><img src="../base/diagramas/star_schema_02.svg" title="source: imgur.com" /></div>

*O diagrama apresenta a tabela fato no centro e as dimensões conectadas a ela.*

## 3. Conhecendo os componentes do Star Schema

O modelo possui dois componentes principais: Tabelas Fato e Tabelas Dimensão.

### 3.1. Tabela Fato (Fact Table)

A **Tabela Fato** fica no centro do modelo e registra os acontecimentos que desejamos analisar. Em um cenário de vendas, cada registro representa uma ocorrência de venda ou uma linha de item vendido, conforme a granularidade definida para a tabela.

Geralmente, contém:

- **Chaves estrangeiras (FK):** identificam as dimensões relacionadas ao registro.
- **Medidas:** valores numéricos que podem ser analisados, como quantidade, preço e valor total.
- **Outros atributos do evento:** informações complementares, quando necessárias.

Exemplo de campos de uma tabela `fato_vendas`:

| Campo | Descrição |
|---|---|
| id_venda | Identificador da venda |
| id_cliente | Referência ao cliente |
| id_produto | Referência ao produto |
| id_loja | Referência à loja |
| id_data | Referência à data |
| quantidade | Quantidade vendida |
| preco_unitario | Preço por unidade |
| desconto | Desconto aplicado |
| valor_total | Valor total da venda |

As medidas permitem realizar análises como faturamento total, quantidade vendida, valor médio das vendas e descontos concedidos.

**Atenção à granularidade:** ela define o que cada linha da tabela fato representa. Por exemplo, uma linha pode representar uma venda inteira ou um item vendido dentro de uma venda. Essa definição é importante para evitar contagens duplicadas e cálculos incorretos.

### 3.2. Tabelas Dimensão (Dimension Tables)

As **Tabelas Dimensão** armazenam informações descritivas que ajudam a contextualizar os registros da tabela fato.

Enquanto a tabela fato concentra os acontecimentos e as medidas, as dimensões ajudam a responder perguntas como: quem?, o quê?, onde? e quando?

No exemplo de vendas, temos quatro dimensões:

#### Dimensão Cliente (`dim_cliente`)

Armazena informações sobre os clientes, como:

- id_cliente
- nome
- email
- telefone
- cidade
- estado
- data_nascimento

Permite analisar as vendas por cliente, cidade ou estado.

#### Dimensão Produto (`dim_produto`)

Armazena informações sobre os produtos comercializados, como:

- id_produto
- nome_produto
- categoria
- subcategoria
- marca
- custo
- preço de lista

Permite analisar o desempenho por produto, categoria ou marca.

#### Dimensão Loja (`dim_loja`)

Armazena informações sobre as lojas da empresa, como:

- id_loja
- nome_loja
- canal
- cidade
- estado
- região

Permite comparar o desempenho entre lojas, canais e regiões.

#### Dimensão Calendário (`dim_calendario`)

Armazena informações relacionadas ao tempo, como:

- id_data
- data
- ano
- trimestre
- mês
- nome_mes
- dia
- dia_semana
- fim_de_semana

Permite analisar as vendas por dia, mês, trimestre ou ano.

<div align="center"><img src="../base/diagramas/contextos_de_analise.svg" title="source: imgur.com" /></div>

*As dimensões Cliente, Produto, Loja e Calendário permitem observar as vendas por diferentes perspectivas.*

## 4. Como funciona o relacionamento entre as tabelas?

No Star Schema, a tabela fato se conecta às tabelas dimensão por meio de chaves. Em geral, esses relacionamentos seguem a cardinalidade **um para muitos (1:N)**.

Isso significa que um registro de uma dimensão pode estar associado a vários registros da tabela fato. Por exemplo:

- Um cliente pode realizar várias compras.
- Um produto pode aparecer em várias vendas.
- Uma loja pode registrar várias vendas.
- Uma data pode estar associada a várias vendas.

As dimensões possuem uma **chave primária (PK)**, que identifica cada registro de maneira única. A tabela fato utiliza **chaves estrangeiras (FK)** para fazer referência a essas chaves.

| Tabela | Tipo de chave | Campo |
|---|---|---|
| dim_cliente | PK | id_cliente |
| dim_produto | PK | id_produto |
| dim_loja | PK | id_loja |
| dim_calendario | PK | id_data |
| fato_vendas | FK | id_cliente, id_produto, id_loja, id_data |

A tabela fato também pode possuir uma chave própria, como `id_venda`, para identificar o evento registrado.

<div align="center"><img src="../base/diagramas/star_schema_01.svg" title="source: imgur.com" /></div>

*O diagrama destaca as relações entre a tabela fato e as dimensões, incluindo suas cardinalidades.*

### 4.1. Do modelo conceitual ao modelo físico

Antes de implementar um banco de dados, é possível representar sua estrutura em diferentes níveis:

- **Modelo conceitual:** apresenta as entidades do negócio e como elas se relacionam, sem detalhar os campos técnicos.
- **Modelo lógico:** detalha as entidades, seus atributos, identificadores e relacionamentos.
- **Modelo físico:** apresenta como as tabelas e os campos serão implementados no banco de dados, incluindo tipos de dados e restrições.

## 5. Como o Star Schema ajuda na análise de dados?

Imagine que uma empresa deseja descobrir quanto vendeu por categoria de produto em cada mês.

Para responder a essa pergunta, precisamos combinar informações de diferentes partes do modelo:

- A tabela fato fornece os valores das vendas.
- A dimensão Produto informa a categoria de cada produto.
- A dimensão Calendário informa o mês e o ano da venda.

Ao relacionar essas informações, podemos agrupar os valores e comparar o faturamento por categoria e período.

O mesmo princípio permite responder a outras perguntas:

| Pergunta de análise | Dimensão utilizada |
|---|---|
| Quanto foi vendido por mês? | Calendário |
| Quais categorias venderam mais? | Produto |
| Quais clientes compraram mais? | Cliente |
| Qual loja teve maior faturamento? | Loja |
| Qual região apresentou melhor resultado? | Loja |

Essas análises podem ser apresentadas em gráficos, indicadores e dashboards, permitindo acompanhar resultados e identificar padrões.

## 6. Vantagens do Star Schema

O Star Schema é bastante utilizado em projetos de análise de dados porque oferece vantagens importantes:

**1. Organização dos dados**  
Separa os acontecimentos das informações descritivas, tornando a estrutura mais fácil de compreender.

**2. Facilidade de análise**  
Permite observar os mesmos indicadores por diferentes perspectivas, como período, produto, cliente e região.

**3. Consultas mais simples**  
A estrutura direta de relacionamentos facilita a combinação das tabelas nas consultas e ferramentas de análise.

**4. Apoio à construção de dashboards**  
As dimensões permitem criar filtros, segmentações e agrupamentos para explorar os indicadores.

**5. Integração com ferramentas de BI**  
É uma estrutura amplamente utilizada em ferramentas como Power BI, Tableau e outras soluções de análise de dados.

## 7. Cuidados importantes ao construir um Star Schema

- **Defina a granularidade:** estabeleça exatamente o que cada linha da tabela fato representa.
- **Evite duplicidades:** cada registro de uma dimensão deve possuir uma identificação única.
- **Utilize as chaves corretamente:** as chaves estrangeiras da tabela fato devem corresponder às chaves primárias das dimensões.
- **Organize as dimensões:** mantenha nelas as informações descritivas relacionadas ao contexto analisado.
- **Cuide das medidas:** verifique se os valores podem ser somados ou se exigem regras específicas de cálculo.
- **Trate informações ausentes:** defina como serão representados registros sem uma dimensão correspondente, como vendas sem identificação de cliente.

## 8. Resumo: como interpretar o Star Schema?

Para compreender o modelo, lembre-se:

- **Tabela Fato:** registra o que aconteceu e armazena as medidas que queremos analisar.
- **Tabela Dimensão:** fornece o contexto necessário para interpretar os acontecimentos.
- **Chave Primária (PK):** identifica unicamente um registro.
- **Chave Estrangeira (FK):** conecta uma tabela à outra.
- **Relacionamento 1:N:** permite que um registro de dimensão esteja associado a vários registros da tabela fato.

No exemplo de vendas:

| Pergunta | Onde encontrar a informação? |
|---|---|
| Quanto foi vendido? | fato_vendas |
| Qual produto foi vendido? | dim_produto |
| Quem comprou? | dim_cliente |
| Onde ocorreu a venda? | dim_loja |
| Quando ocorreu a venda? | dim_calendario |

### Conclusão

O Star Schema é uma forma de organizar dados para facilitar sua análise. Ao separar fatos e dimensões, conseguimos relacionar informações de diferentes contextos e responder a perguntas importantes para o negócio.

Mais do que conhecer a estrutura das tabelas, entender o Star Schema significa compreender como os dados podem ser organizados para gerar informações úteis e apoiar a tomada de decisões.
