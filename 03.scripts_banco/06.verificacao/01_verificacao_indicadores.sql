-- ============================================================
-- VERIFICAÇÃO – Consultas SQL dos Indicadores
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- Descrição: Consultas que demonstram a possibilidade de
--            apresentação dos indicadores sugeridos no DW.
-- ============================================================

-- ============================================================
-- INDICADOR 1: Total de Vendas (R$) por Ano
-- ============================================================
SELECT
    t.ano,
    SUM(fv.valor_total)         AS total_faturado,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas,
    SUM(fv.quantidade)          AS qtd_itens_vendidos
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Tempo t ON t.sk_tempo = fv.sk_tempo
GROUP BY t.ano
ORDER BY t.ano;
GO

-- ============================================================
-- INDICADOR 2: Total de Vendas por Mês/Ano
-- ============================================================
SELECT
    t.ano,
    t.mes,
    t.nome_mes,
    SUM(fv.valor_total)         AS total_faturado,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Tempo t ON t.sk_tempo = fv.sk_tempo
GROUP BY t.ano, t.mes, t.nome_mes
ORDER BY t.ano, t.mes;
GO

-- ============================================================
-- INDICADOR 3: Ticket Médio por Venda (por Mês/Ano)
-- ============================================================
SELECT
    t.ano,
    t.mes,
    t.nome_mes,
    COUNT(DISTINCT fv.nk_venda)          AS qtd_vendas,
    SUM(fv.valor_total)                  AS total_faturado,
    SUM(fv.valor_total) /
        NULLIF(COUNT(DISTINCT fv.nk_venda), 0) AS ticket_medio
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Tempo t ON t.sk_tempo = fv.sk_tempo
GROUP BY t.ano, t.mes, t.nome_mes
ORDER BY t.ano, t.mes;
GO

-- ============================================================
-- INDICADOR 4: Vendas por Categoria de Produto
-- ============================================================
SELECT
    p.categoria,
    SUM(fv.valor_total)         AS total_faturado,
    SUM(fv.quantidade)          AS qtd_itens,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Produto p ON p.sk_produto = fv.sk_produto
GROUP BY p.categoria
ORDER BY total_faturado DESC;
GO

-- ============================================================
-- INDICADOR 5: Vendas por Loja
-- ============================================================
SELECT
    l.nome                      AS loja,
    l.cidade,
    l.estado,
    SUM(fv.valor_total)         AS total_faturado,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas,
    SUM(fv.quantidade)          AS qtd_itens
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Loja l ON l.sk_loja = fv.sk_loja
GROUP BY l.nome, l.cidade, l.estado
ORDER BY total_faturado DESC;
GO

-- ============================================================
-- INDICADOR 6: Desempenho de Vendas por Funcionário
-- ============================================================
SELECT
    f.nome                      AS funcionario,
    f.cargo,
    f.loja_origem               AS loja,
    SUM(fv.valor_total)         AS total_vendido,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas,
    SUM(fv.quantidade)          AS qtd_itens
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Funcionario f ON f.sk_funcionario = fv.sk_funcionario
GROUP BY f.nome, f.cargo, f.loja_origem
ORDER BY total_vendido DESC;
GO

-- ============================================================
-- INDICADOR 7: Vendas por Cidade/Estado do Cliente
-- ============================================================
SELECT
    c.estado,
    c.cidade,
    SUM(fv.valor_total)         AS total_faturado,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Cliente c ON c.sk_cliente = fv.sk_cliente
GROUP BY c.estado, c.cidade
ORDER BY c.estado, total_faturado DESC;
GO

-- ============================================================
-- INDICADOR 8: Top 5 Produtos Mais Vendidos (valor total)
-- ============================================================
SELECT TOP 5
    p.nome                      AS produto,
    p.categoria,
    SUM(fv.valor_total)         AS total_faturado,
    SUM(fv.quantidade)          AS qtd_itens
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Produto p ON p.sk_produto = fv.sk_produto
GROUP BY p.nome, p.categoria
ORDER BY total_faturado DESC;
GO

-- ============================================================
-- INDICADOR 9: Vendas por Trimestre
-- ============================================================
SELECT
    t.ano,
    t.trimestre,
    SUM(fv.valor_total)         AS total_faturado,
    COUNT(DISTINCT fv.nk_venda) AS qtd_vendas,
    SUM(fv.quantidade)          AS qtd_itens
FROM dw.Fato_Venda fv
INNER JOIN dw.Dim_Tempo t ON t.sk_tempo = fv.sk_tempo
GROUP BY t.ano, t.trimestre
ORDER BY t.ano, t.trimestre;
GO

-- ============================================================
-- INDICADOR 10: Agregado Mensal por Loja e Categoria
--               (usando tabela de agregação)
-- ============================================================
SELECT
    agg.ano,
    agg.mes,
    l.nome        AS loja,
    l.cidade,
    agg.categoria,
    agg.total_vendas,
    agg.qtd_itens,
    agg.qtd_transacoes
FROM dw.Agg_Venda_Mensal agg
INNER JOIN dw.Dim_Loja l ON l.sk_loja = agg.sk_loja
ORDER BY agg.ano, agg.mes, l.nome, agg.categoria;
GO

-- ============================================================
-- INDICADOR 11: Melhor Produto por Mês
--               (usando tabela de agregação de produto)
-- ============================================================
SELECT
    agg.ano,
    agg.mes,
    p.nome        AS produto,
    p.categoria,
    agg.total_vendas,
    agg.qtd_itens
FROM dw.Agg_Venda_Produto_Mensal agg
INNER JOIN dw.Dim_Produto p ON p.sk_produto = agg.sk_produto
ORDER BY agg.ano, agg.mes, agg.total_vendas DESC;
GO

-- ============================================================
-- VERIFICAÇÃO DE VIOLAÇÕES: Linhas rejeitadas na carga do fato
-- ============================================================
SELECT
    id_item,
    id_venda,
    data_venda,
    id_cliente,
    id_funcionario,
    id_loja,
    id_produto,
    quantidade,
    valor_unitario,
    desconto,
    motivo_violacao,
    dt_carga
FROM stg.stg_vio_Fato_Venda
ORDER BY dt_carga DESC;
GO

PRINT 'Consultas de verificação executadas com sucesso.';
GO
