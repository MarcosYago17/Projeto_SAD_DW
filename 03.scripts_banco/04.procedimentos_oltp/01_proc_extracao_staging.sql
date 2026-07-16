-- ============================================================
-- PROCEDIMENTOS OLTP → ÁREA DE STAGING (STG)
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- Descrição: Procedimentos de extração do OLTP para o STG
--            (um por dimensão e um para o fato).
-- ============================================================

-- ============================================================
-- 1. Extração: Produto → stg.stg_Produto
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Produto', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Produto;
GO

CREATE PROCEDURE stg.usp_Extrai_Produto
AS
BEGIN
    SET NOCOUNT ON;

    -- Limpa a staging antes de carregar
    TRUNCATE TABLE stg.stg_Produto;

    INSERT INTO stg.stg_Produto (
        id_produto,
        id_categoria,
        nome_categoria,
        id_fornecedor,
        nome_fornecedor,
        nome,
        descricao,
        preco_custo,
        preco_venda,
        estoque,
        dt_carga
    )
    SELECT
        p.id_produto,
        p.id_categoria,
        c.nome         AS nome_categoria,
        p.id_fornecedor,
        f.nome         AS nome_fornecedor,
        p.nome,
        p.descricao,
        p.preco_custo,
        p.preco_venda,
        p.estoque,
        GETDATE()      AS dt_carga
    FROM oltp.Produto    p
    INNER JOIN oltp.Categoria  c ON c.id_categoria  = p.id_categoria
    INNER JOIN oltp.Fornecedor f ON f.id_fornecedor = p.id_fornecedor;

    PRINT 'Extração de Produto para STG concluída. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 2. Extração: Cliente → stg.stg_Cliente
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Cliente', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Cliente;
GO

CREATE PROCEDURE stg.usp_Extrai_Cliente
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE stg.stg_Cliente;

    INSERT INTO stg.stg_Cliente (
        id_cliente,
        nome,
        cpf,
        data_nascimento,
        sexo,
        cidade,
        estado,
        dt_carga
    )
    SELECT
        id_cliente,
        nome,
        cpf,
        data_nascimento,
        sexo,
        cidade,
        estado,
        GETDATE()
    FROM oltp.Cliente;

    PRINT 'Extração de Cliente para STG concluída. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 3. Extração: Loja → stg.stg_Loja
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Loja', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Loja;
GO

CREATE PROCEDURE stg.usp_Extrai_Loja
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE stg.stg_Loja;

    INSERT INTO stg.stg_Loja (
        id_loja,
        nome,
        cidade,
        estado,
        gerente,
        dt_carga
    )
    SELECT
        id_loja,
        nome,
        cidade,
        estado,
        gerente,
        GETDATE()
    FROM oltp.Loja;

    PRINT 'Extração de Loja para STG concluída. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 4. Extração: Funcionario → stg.stg_Funcionario
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Funcionario', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Funcionario;
GO

CREATE PROCEDURE stg.usp_Extrai_Funcionario
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE stg.stg_Funcionario;

    INSERT INTO stg.stg_Funcionario (
        id_funcionario,
        id_loja,
        nome_loja,
        nome,
        cargo,
        data_admissao,
        dt_carga
    )
    SELECT
        f.id_funcionario,
        f.id_loja,
        l.nome         AS nome_loja,
        f.nome,
        f.cargo,
        f.data_admissao,
        GETDATE()
    FROM oltp.Funcionario f
    INNER JOIN oltp.Loja l ON l.id_loja = f.id_loja;

    PRINT 'Extração de Funcionario para STG concluída. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 5. Extração: Fato Venda → stg.stg_Fato_Venda
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Fato_Venda', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Fato_Venda;
GO

CREATE PROCEDURE stg.usp_Extrai_Fato_Venda
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE stg.stg_Fato_Venda;

    INSERT INTO stg.stg_Fato_Venda (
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
        dt_carga
    )
    SELECT
        iv.id_item,
        v.id_venda,
        v.data_venda,
        v.id_cliente,
        v.id_funcionario,
        v.id_loja,
        iv.id_produto,
        iv.quantidade,
        iv.valor_unitario,
        iv.desconto,
        GETDATE()
    FROM oltp.ItemVenda iv
    INNER JOIN oltp.Venda v ON v.id_venda = iv.id_venda;

    PRINT 'Extração de Fato_Venda para STG concluída. Linhas: ' + CAST(@@ROWCOUNT AS VARCHAR);
END;
GO

-- ============================================================
-- 6. Procedure Master: executa todas as extrações
-- ============================================================
IF OBJECT_ID('stg.usp_Extrai_Tudo_OLTP', 'P') IS NOT NULL
    DROP PROCEDURE stg.usp_Extrai_Tudo_OLTP;
GO

CREATE PROCEDURE stg.usp_Extrai_Tudo_OLTP
AS
BEGIN
    SET NOCOUNT ON;
    PRINT '=== INÍCIO DA EXTRAÇÃO OLTP → STG ===';

    EXEC stg.usp_Extrai_Produto;
    EXEC stg.usp_Extrai_Cliente;
    EXEC stg.usp_Extrai_Loja;
    EXEC stg.usp_Extrai_Funcionario;
    EXEC stg.usp_Extrai_Fato_Venda;

    PRINT '=== EXTRAÇÃO OLTP → STG CONCLUÍDA ===';
END;
GO

-- Executa a extração completa
EXEC stg.usp_Extrai_Tudo_OLTP;
GO
