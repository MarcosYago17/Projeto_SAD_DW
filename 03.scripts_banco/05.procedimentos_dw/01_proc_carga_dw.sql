-- ============================================================
-- PROCEDIMENTOS DW: Carga das Dimensões e Fato
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- Descrição: Procedimentos de carga da STG para o esquema DW
--            (dimensões, fato e agregados).
-- ============================================================

-- ============================================================
-- 1. Carga: Dim_Cliente
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Dim_Cliente', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Dim_Cliente;
GO

CREATE PROCEDURE dw.usp_Carga_Dim_Cliente
AS
BEGIN
    SET NOCOUNT ON;

    -- Truncate e recarrega (carga completa SCD tipo 0)
    TRUNCATE TABLE dw.Dim_Cliente;

    INSERT INTO dw.Dim_Cliente (
        nk_cliente,
        nome,
        cpf_mascarado,
        sexo,
        faixa_etaria,
        cidade,
        estado
    )
    SELECT
        id_cliente,
        nome,
        -- Mascara o CPF: mantém apenas os dígitos centrais visíveis
        '***.' + SUBSTRING(cpf, 5, 3) + '.' + SUBSTRING(cpf, 9, 3) + '-**' AS cpf_mascarado,
        sexo,
        CASE
            WHEN DATEDIFF(YEAR, data_nascimento, GETDATE()) < 18 THEN 'Menor de 18'
            WHEN DATEDIFF(YEAR, data_nascimento, GETDATE()) BETWEEN 18 AND 29 THEN '18 a 29 anos'
            WHEN DATEDIFF(YEAR, data_nascimento, GETDATE()) BETWEEN 30 AND 44 THEN '30 a 44 anos'
            WHEN DATEDIFF(YEAR, data_nascimento, GETDATE()) BETWEEN 45 AND 59 THEN '45 a 59 anos'
            ELSE '60 anos ou mais'
        END AS faixa_etaria,
        cidade,
        estado
    FROM stg.stg_Cliente;

    PRINT 'Dim_Cliente carregada. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 2. Carga: Dim_Produto
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Dim_Produto', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Dim_Produto;
GO

CREATE PROCEDURE dw.usp_Carga_Dim_Produto
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.Dim_Produto;

    INSERT INTO dw.Dim_Produto (
        nk_produto,
        nome,
        descricao,
        categoria,
        fornecedor,
        preco_custo,
        preco_venda
    )
    SELECT
        id_produto,
        nome,
        descricao,
        nome_categoria,
        nome_fornecedor,
        preco_custo,
        preco_venda
    FROM stg.stg_Produto;

    PRINT 'Dim_Produto carregada. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 3. Carga: Dim_Loja
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Dim_Loja', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Dim_Loja;
GO

CREATE PROCEDURE dw.usp_Carga_Dim_Loja
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.Dim_Loja;

    INSERT INTO dw.Dim_Loja (nk_loja, nome, cidade, estado, gerente)
    SELECT id_loja, nome, cidade, estado, gerente
    FROM stg.stg_Loja;

    PRINT 'Dim_Loja carregada. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 4. Carga: Dim_Funcionario
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Dim_Funcionario', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Dim_Funcionario;
GO

CREATE PROCEDURE dw.usp_Carga_Dim_Funcionario
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.Dim_Funcionario;

    INSERT INTO dw.Dim_Funcionario (nk_funcionario, nome, cargo, data_admissao, loja_origem)
    SELECT id_funcionario, nome, cargo, data_admissao, nome_loja
    FROM stg.stg_Funcionario;

    PRINT 'Dim_Funcionario carregada. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 5. Carga: Fato_Venda (com validação e violações)
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Fato_Venda', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Fato_Venda;
GO

CREATE PROCEDURE dw.usp_Carga_Fato_Venda
AS
BEGIN
    SET NOCOUNT ON;

    -- Limpa tabelas de violação e fato
    TRUNCATE TABLE stg.stg_vio_Fato_Venda;
    TRUNCATE TABLE dw.Fato_Venda;

    -- -------------------------------------------------------
    -- 5.1 Registra violações: linhas com chaves sem
    --     correspondência nas dimensões
    -- -------------------------------------------------------
    INSERT INTO stg.stg_vio_Fato_Venda (
        id_item, id_venda, data_venda, id_cliente, id_funcionario,
        id_loja, id_produto, quantidade, valor_unitario, desconto,
        motivo_violacao, dt_carga
    )
    SELECT
        s.id_item, s.id_venda, s.data_venda, s.id_cliente,
        s.id_funcionario, s.id_loja, s.id_produto,
        s.quantidade, s.valor_unitario, s.desconto,
        -- Concatena os motivos de violação encontrados
        ISNULL(
            NULLIF(
                CONCAT(
                    CASE WHEN t.sk_tempo        IS NULL THEN 'Data sem correspondência na Dim_Tempo; '       ELSE '' END,
                    CASE WHEN c.sk_cliente      IS NULL THEN 'Cliente sem correspondência na Dim_Cliente; '  ELSE '' END,
                    CASE WHEN p.sk_produto      IS NULL THEN 'Produto sem correspondência na Dim_Produto; '  ELSE '' END,
                    CASE WHEN l.sk_loja         IS NULL THEN 'Loja sem correspondência na Dim_Loja; '        ELSE '' END,
                    CASE WHEN f.sk_funcionario  IS NULL THEN 'Funcionario sem correspondência na Dim_Func; ' ELSE '' END,
                    CASE WHEN s.quantidade      <= 0   THEN 'Quantidade inválida (<= 0); '                   ELSE '' END,
                    CASE WHEN s.valor_unitario  < 0    THEN 'Valor unitário negativo; '                      ELSE '' END
                ), ''
            ), 'Violação desconhecida'
        ) AS motivo_violacao,
        GETDATE()
    FROM stg.stg_Fato_Venda s
    LEFT JOIN dw.Dim_Tempo       t ON t.data_completa  = CAST(s.data_venda AS DATE)
    LEFT JOIN dw.Dim_Cliente     c ON c.nk_cliente      = s.id_cliente
    LEFT JOIN dw.Dim_Produto     p ON p.nk_produto      = s.id_produto
    LEFT JOIN dw.Dim_Loja        l ON l.nk_loja         = s.id_loja
    LEFT JOIN dw.Dim_Funcionario f ON f.nk_funcionario  = s.id_funcionario
    WHERE
        t.sk_tempo        IS NULL OR
        c.sk_cliente      IS NULL OR
        p.sk_produto      IS NULL OR
        l.sk_loja         IS NULL OR
        f.sk_funcionario  IS NULL OR
        s.quantidade      <= 0    OR
        s.valor_unitario  < 0;

    PRINT 'Violações registradas: ' + CAST(@@ROWCOUNT AS VARCHAR);

    -- -------------------------------------------------------
    -- 5.2 Carga das linhas válidas no Fato_Venda
    -- -------------------------------------------------------
    INSERT INTO dw.Fato_Venda (
        sk_tempo,
        sk_cliente,
        sk_produto,
        sk_loja,
        sk_funcionario,
        nk_venda,
        nk_item,
        quantidade,
        valor_unitario,
        desconto
    )
    SELECT
        t.sk_tempo,
        c.sk_cliente,
        p.sk_produto,
        l.sk_loja,
        f.sk_funcionario,
        s.id_venda,
        s.id_item,
        s.quantidade,
        s.valor_unitario,
        s.desconto
    FROM stg.stg_Fato_Venda s
    INNER JOIN dw.Dim_Tempo       t ON t.data_completa  = CAST(s.data_venda AS DATE)
    INNER JOIN dw.Dim_Cliente     c ON c.nk_cliente      = s.id_cliente
    INNER JOIN dw.Dim_Produto     p ON p.nk_produto      = s.id_produto
    INNER JOIN dw.Dim_Loja        l ON l.nk_loja         = s.id_loja
    INNER JOIN dw.Dim_Funcionario f ON f.nk_funcionario  = s.id_funcionario
    WHERE s.quantidade > 0
      AND s.valor_unitario >= 0;

    PRINT 'Fato_Venda carregado. Linhas válidas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 6. Carga: Agg_Venda_Mensal
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Agg_Venda_Mensal', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Agg_Venda_Mensal;
GO

CREATE PROCEDURE dw.usp_Carga_Agg_Venda_Mensal
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.Agg_Venda_Mensal;

    INSERT INTO dw.Agg_Venda_Mensal (mes, ano, sk_loja, categoria, total_vendas, qtd_itens, qtd_transacoes)
    SELECT
        t.mes,
        t.ano,
        fv.sk_loja,
        p.categoria,
        SUM(fv.valor_total)             AS total_vendas,
        SUM(fv.quantidade)              AS qtd_itens,
        COUNT(DISTINCT fv.nk_venda)     AS qtd_transacoes
    FROM dw.Fato_Venda fv
    INNER JOIN dw.Dim_Tempo    t ON t.sk_tempo   = fv.sk_tempo
    INNER JOIN dw.Dim_Produto  p ON p.sk_produto = fv.sk_produto
    GROUP BY t.mes, t.ano, fv.sk_loja, p.categoria;

    PRINT 'Agg_Venda_Mensal carregado. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 7. Carga: Agg_Venda_Produto_Mensal
-- ============================================================
IF OBJECT_ID('dw.usp_Carga_Agg_Venda_Produto_Mensal', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Agg_Venda_Produto_Mensal;
GO

CREATE PROCEDURE dw.usp_Carga_Agg_Venda_Produto_Mensal
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE dw.Agg_Venda_Produto_Mensal;

    INSERT INTO dw.Agg_Venda_Produto_Mensal (mes, ano, sk_produto, total_vendas, qtd_itens)
    SELECT
        t.mes,
        t.ano,
        fv.sk_produto,
        SUM(fv.valor_total) AS total_vendas,
        SUM(fv.quantidade)  AS qtd_itens
    FROM dw.Fato_Venda fv
    INNER JOIN dw.Dim_Tempo t ON t.sk_tempo = fv.sk_tempo
    GROUP BY t.mes, t.ano, fv.sk_produto;

    PRINT 'Agg_Venda_Produto_Mensal carregado. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 8. Procedure Master ETL: executa a carga completa no DW
-- ============================================================
IF OBJECT_ID('dw.usp_ETL_Carga_DW', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_ETL_Carga_DW;
GO

CREATE PROCEDURE dw.usp_ETL_Carga_DW
AS
BEGIN
    SET NOCOUNT ON;
    PRINT '=== INÍCIO DO PROCESSO ETL STG → DW ===';

    -- Passo 1: Dimensões
    EXEC dw.usp_Carga_Dim_Cliente;
    EXEC dw.usp_Carga_Dim_Produto;
    EXEC dw.usp_Carga_Dim_Loja;
    EXEC dw.usp_Carga_Dim_Funcionario;

    -- Passo 2: Fato
    EXEC dw.usp_Carga_Fato_Venda;

    -- Passo 3: Agregados
    EXEC dw.usp_Carga_Agg_Venda_Mensal;
    EXEC dw.usp_Carga_Agg_Venda_Produto_Mensal;

    PRINT '=== ETL STG → DW CONCLUÍDO ===';
END;
GO

-- Executa o ETL completo
EXEC dw.usp_ETL_Carga_DW;
GO
