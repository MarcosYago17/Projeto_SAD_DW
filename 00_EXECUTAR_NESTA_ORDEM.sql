-- ============================================================
-- SCRIPT MESTRE DE EXECUÇÃO COMPLETA
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- Descrição: Execute este arquivo para criar e popular todo
--            o ambiente DW em ordem correta.
-- ============================================================
-- ORDEM DE EXECUÇÃO:
-- 1. DDL (schemas, tabelas)
-- 2. Povoamento OLTP
-- 3. Carga Dim_Tempo
-- 4. Extração OLTP → STG
-- 5. ETL STG → DW (dimensões, fato, agregados)
-- 6. Verificação
-- ============================================================

PRINT '============================================';
PRINT ' RetailMax DW - Instalação Completa';
PRINT '============================================';

-- Passo 1: Execute o arquivo:
-- 03.scripts_banco\01.ddl\01_ddl_schemas.sql

-- Passo 2: Execute o arquivo:
-- 03.scripts_banco\02.povoamento_operacional\01_povoamento_oltp.sql

-- Passo 3: Execute o arquivo:
-- 03.scripts_banco\03.povoamento_dimensao_tempo\01_carga_dim_tempo.sql

-- Passo 4: Execute o arquivo:
-- 03.scripts_banco\04.procedimentos_oltp\01_proc_extracao_staging.sql

-- Passo 5: Execute o arquivo:
-- 03.scripts_banco\05.procedimentos_dw\01_proc_carga_dw.sql

-- Passo 6 (opcional - verificação):
-- 03.scripts_banco\06.verificacao\01_verificacao_indicadores.sql

PRINT 'Execute os arquivos na ordem indicada nos comentários acima.';
GO
