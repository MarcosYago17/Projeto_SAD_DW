-- ============================================================
-- PROCEDURE: Carga da Dimensão Tempo
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- Descrição: Procedimento armazenado para efetuar a carga
--            inicial (e incremental) da Dim_Tempo no DW.
-- ============================================================

IF OBJECT_ID('dw.usp_Carga_Dim_Tempo', 'P') IS NOT NULL
    DROP PROCEDURE dw.usp_Carga_Dim_Tempo;
GO

CREATE PROCEDURE dw.usp_Carga_Dim_Tempo
    @dt_inicio DATE = '2023-01-01',
    @dt_fim    DATE = '2025-12-31'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @dt_atual DATE = @dt_inicio;
    DECLARE @dia          TINYINT;
    DECLARE @mes          TINYINT;
    DECLARE @nome_mes     VARCHAR(20);
    DECLARE @trimestre    TINYINT;
    DECLARE @semestre     TINYINT;
    DECLARE @ano          SMALLINT;
    DECLARE @dia_semana   TINYINT;
    DECLARE @nome_dia     VARCHAR(20);
    DECLARE @fim_semana   BIT;

    WHILE @dt_atual <= @dt_fim
    BEGIN
        -- Verifica se a data já existe na dimensão
        IF NOT EXISTS (SELECT 1 FROM dw.Dim_Tempo WHERE data_completa = @dt_atual)
        BEGIN
            SET @dia        = DAY(@dt_atual);
            SET @mes        = MONTH(@dt_atual);
            SET @ano        = YEAR(@dt_atual);
            SET @dia_semana = DATEPART(WEEKDAY, @dt_atual);  -- 1=Dom ... 7=Sab (depende do SET DATEFIRST)

            -- Nome do Mês
            SET @nome_mes = CASE @mes
                WHEN  1 THEN 'Janeiro'
                WHEN  2 THEN 'Fevereiro'
                WHEN  3 THEN 'Março'
                WHEN  4 THEN 'Abril'
                WHEN  5 THEN 'Maio'
                WHEN  6 THEN 'Junho'
                WHEN  7 THEN 'Julho'
                WHEN  8 THEN 'Agosto'
                WHEN  9 THEN 'Setembro'
                WHEN 10 THEN 'Outubro'
                WHEN 11 THEN 'Novembro'
                WHEN 12 THEN 'Dezembro'
            END;

            -- Trimestre
            SET @trimestre = CEILING(@mes / 3.0);

            -- Semestre
            SET @semestre = CASE WHEN @mes <= 6 THEN 1 ELSE 2 END;

            -- Nome do dia da semana (usando DATEFIRST=7, padrão US: 1=Dom)
            SET @nome_dia = CASE DATEPART(WEEKDAY, @dt_atual)
                WHEN 1 THEN 'Domingo'
                WHEN 2 THEN 'Segunda-feira'
                WHEN 3 THEN 'Terça-feira'
                WHEN 4 THEN 'Quarta-feira'
                WHEN 5 THEN 'Quinta-feira'
                WHEN 6 THEN 'Sexta-feira'
                WHEN 7 THEN 'Sábado'
            END;

            -- Fim de semana (Sábado=7 ou Domingo=1 no padrão US DATEFIRST=7)
            SET @fim_semana = CASE
                WHEN DATEPART(WEEKDAY, @dt_atual) IN (1, 7) THEN 1
                ELSE 0
            END;

            INSERT INTO dw.Dim_Tempo (
                data_completa,
                dia,
                mes,
                nome_mes,
                trimestre,
                semestre,
                ano,
                dia_semana,
                nome_dia_semana,
                fim_de_semana
            )
            VALUES (
                @dt_atual,
                @dia,
                @mes,
                @nome_mes,
                @trimestre,
                @semestre,
                @ano,
                @dia_semana,
                @nome_dia,
                @fim_semana
            );
        END;

        -- Avança um dia
        SET @dt_atual = DATEADD(DAY, 1, @dt_atual);
    END;

    PRINT 'Carga da Dim_Tempo concluída. Período: ' 
        + CONVERT(VARCHAR, @dt_inicio, 103) 
        + ' a ' 
        + CONVERT(VARCHAR, @dt_fim, 103);
END;
GO

-- ============================================================
-- Execução da carga da Dimensão Tempo
-- ============================================================
EXEC dw.usp_Carga_Dim_Tempo
    @dt_inicio = '2023-01-01',
    @dt_fim    = '2025-12-31';
GO

PRINT 'Procedimento usp_Carga_Dim_Tempo executado com sucesso.';
GO
