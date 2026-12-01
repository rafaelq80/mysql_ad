-- ============================================================================
-- AULA 09 - LÓGICA CONDICIONAL NAS CONSULTAS: CASE, IF E IFNULL (MySQL)
-- Temas: CASE na forma pesquisada (WHEN ... THEN ... ELSE ... END), a ordem
--        das condições (o primeiro WHEN verdadeiro vence), condições
--        compostas com AND, CASE com IN, CASE aninhado, CASE na forma
--        simples dentro do ORDER BY (ordenação personalizada), função IF()
--        e IFNULL() para substituir valores NULL.
-- Banco de dados utilizado: db_vendas (modelo estrela com tabelas
-- dim_loja, dim_cliente, dim_produto e fato_vendas).
-- ============================================================================

-- USE: seleciona o banco de dados ativo para todas as consultas seguintes.
USE db_vendas;

-- ============================================================================
-- 1. PONTO DE PARTIDA: OS DADOS SEM CLASSIFICAÇÃO
-- ============================================================================

-- Consulta-base: id_venda e valor_total "cru", sem nenhuma classificação.
-- É esta coluna valor_total que as próximas consultas vão transformar em
-- categorias (Alto Valor, Médio Valor, Normal...) usando lógica condicional.
-- LIMIT 10: apenas uma amostra, para acompanhar cada transformação.
SELECT id_venda, valor_total
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 2. CASE (FORMA PESQUISADA): CRIANDO UMA COLUNA CLASSIFICADA
-- ============================================================================

-- CASE é a estrutura de decisão do SQL, escrita direto na lista do SELECT.
-- Para CADA linha ele avalia as condições de cima para baixo, devolve o
-- valor do primeiro WHEN verdadeiro e para — o ELSE é o plano B quando
-- nenhuma condição casa, e o END fecha a estrutura. O AS dá nome à coluna
-- nova (faixa_valor); a coluna original valor_total continua lá, intacta.
-- Atenção à ordem dos WHEN: uma venda de 1.500 também satisfaz >= 200, mas
-- como a primeira condição já casou, as seguintes são ignoradas. Por isso a
-- condição mais restritiva (>= 1000) vem sempre primeiro.
SELECT id_venda, valor_total,
        CASE
                WHEN valor_total >= 1000 THEN 'Alto Valor'
        WHEN valor_total >= 200 THEN 'Médio Valor'
        ELSE 'Normal'
        END AS faixa_valor
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 3. CONDIÇÕES COMPOSTAS: O WHEN ACEITA AND — E A ORDEM IMPORTA
-- ============================================================================

-- Cada WHEN aceita qualquer condição válida de WHERE — aqui, um AND que
-- combina DUAS colunas (status_pedido e valor_total). A regra continua a
-- mesma: avaliação de cima para baixo, parada no primeiro WHEN verdadeiro.
-- 'Devolução grande' só tem chance porque aparece ANTES do WHEN genérico
-- ('Devolvido' sozinho); se a ordem trocasse, toda devolução casaria no
-- segundo WHEN e a condição mais específica nunca seria alcançada.
SELECT id_venda, status_pedido, valor_total,
       CASE
         WHEN status_pedido = 'Devolvido' AND valor_total >= 1000 THEN 'Devolução grande'
         WHEN status_pedido = 'Devolvido' THEN 'Devolução'
         ELSE 'Venda mantida'
       END AS situacao
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 4. CASE COM IN: AGRUPANDO CANAIS EM MACROCATEGORIAS
-- ============================================================================

-- O IN (revisão da aula 03) encurta a condição: em vez de
-- canal = 'Online' OR canal = 'App', escreve-se IN('Online', 'App').
-- O CASE transforma os canais de venda em duas macros: Digital (site e
-- aplicativo) e Presencial (tudo o que não é digital). Sem LIMIT: dim_loja
-- é uma tabela pequena, dá para ver a classificação de todas as lojas.
SELECT nome_loja, canal,
        CASE
                WHEN canal IN('Online', 'App') THEN 'Digital'
        ELSE 'Presencial'
        END AS tipo_de_venda
FROM dim_loja;

-- ============================================================================
-- 5. IF(): O ATALHO PARA DECISÕES DE DOIS CAMINHOS
-- ============================================================================

-- IF(condição, valor_se_verdadeiro, valor_se_falso): quando a decisão tem
-- só DUAS saídas, a função IF() resume o CASE de um WHEN + ELSE em uma
-- linha só. O resultado é o mesmo da seção 2 (com os mesmos limites de
-- faixa). Observação de portabilidade: IF() é função do MySQL/MariaDB —
-- em outros SGBDs (PostgreSQL, SQL Server...), a construção portável é
-- sempre o CASE.
SELECT id_venda, valor_total,
        IF(valor_total >= 1000, 'Alto Valor', 'Normal') AS faixa_valor
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 6. IFNULL(): TROCANDO O NULL POR UM VALOR PADRÃO
-- ============================================================================

-- IFNULL(coluna, substituto): devolve o próprio valor quando ele existe e o
-- SUBSTITUTO quando é NULL. A coluna id_cliente é NULL nas vendas sem
-- cliente identificado — os órfãos que a aula 05 localizou com LEFT JOIN +
-- IS NULL. Aqui cada uma dessas linhas passa a exibir 0 no lugar do NULL.
-- O ORDER BY id_cliente ajuda a ver o efeito: no MySQL, o NULL vem PRIMEIRO
-- na ordenação crescente — então as linhas substituídas aparecem no topo da
-- lista, antes de qualquer id_cliente real.
SELECT id_venda, IFNULL(id_cliente, 0) AS id_cliente_ou_zero
FROM fato_vendas
ORDER BY id_cliente
LIMIT 10;

-- ============================================================================
-- 7. CASE ANINHADO: UMA DECISÃO DENTRO DE OUTRA
-- ============================================================================

-- Um CASE pode aparecer em qualquer lugar onde caberia um valor — inclusive
-- dentro do THEN de outro CASE. Aqui o CASE externo separa primeiro o
-- status (Entregue × Devolvido); apenas as linhas 'Entregue' descem para o
-- CASE interno, que refina pelo valor. O ELSE do CASE externo nunca vê o
-- interno: devolução tem classificação única. A mesma lógica caberia em um
-- CASE único com AND, mas o aninhamento espelha a hierarquia da regra de
-- negócio: primeiro o status, depois o valor.
SELECT id_venda, status_pedido, valor_total,
       CASE
         WHEN status_pedido = 'Entregue' THEN
              CASE
                WHEN valor_total >= 1000 THEN 'Entregue - alto valor'
                ELSE 'Entregue - valor normal'
              END
         ELSE 'Devolvido'
       END AS classificacao
FROM fato_vendas
LIMIT 10;

-- ============================================================================
-- 8. CASE NO ORDER BY: ORDENAÇÃO EM UMA ORDEM PRÓPRIA
-- ============================================================================

-- CASE também funciona fora do SELECT: aqui ele define a ordem personalizada
-- dentro do ORDER BY. Esta é a FORMA SIMPLES do CASE — depois do CASE vem
-- uma expressão (canal) e cada WHEN compara esse valor por IGUALDADE:
-- Online vale 1, App vale 2 e o ELSE 3 empurra os demais canais para o fim
-- da fila. Resultado: lojas com canal digital primeiro, presenciais depois —
-- e o segundo critério (nome_loja) ordena alfabeticamente DENTRO de cada
-- grupo. Compare com a FORMA PESQUISADA das seções anteriores (CASE sem
-- expressão logo depois do CASE): ela aceita qualquer condição; a simples
-- só aceita igualdade.
SELECT nome_loja, canal
FROM dim_loja
ORDER BY CASE canal
           WHEN 'Online' THEN 1
           WHEN 'App'    THEN 2
           ELSE 3
         END,
         nome_loja
LIMIT 6;
