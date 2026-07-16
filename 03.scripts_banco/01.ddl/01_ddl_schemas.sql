-- ============================================================
-- DDL - Criação dos Esquemas OLTP, STG e DW
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- ============================================================

-- ============================================================
-- 1. CRIAÇÃO DOS SCHEMAS
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'oltp')
    EXEC('CREATE SCHEMA oltp');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
    EXEC('CREATE SCHEMA stg');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dw')
    EXEC('CREATE SCHEMA dw');
GO

-- ============================================================
-- 2. AMBIENTE OPERACIONAL (OLTP)
-- ============================================================

-- Tabela: Categoria
IF OBJECT_ID('oltp.Categoria', 'U') IS NOT NULL
    DROP TABLE oltp.Categoria;
GO

CREATE TABLE oltp.Categoria (
    id_categoria  INT           IDENTITY(1,1) PRIMARY KEY,
    nome          VARCHAR(100)  NOT NULL,
    descricao     VARCHAR(255)  NULL
);
GO

-- Tabela: Fornecedor
IF OBJECT_ID('oltp.Fornecedor', 'U') IS NOT NULL
    DROP TABLE oltp.Fornecedor;
GO

CREATE TABLE oltp.Fornecedor (
    id_fornecedor INT           IDENTITY(1,1) PRIMARY KEY,
    nome          VARCHAR(150)  NOT NULL,
    cnpj          CHAR(18)      NOT NULL,
    cidade        VARCHAR(100)  NOT NULL,
    estado        CHAR(2)       NOT NULL,
    CONSTRAINT uq_fornecedor_cnpj UNIQUE (cnpj)
);
GO

-- Tabela: Produto
IF OBJECT_ID('oltp.Produto', 'U') IS NOT NULL
    DROP TABLE oltp.Produto;
GO

CREATE TABLE oltp.Produto (
    id_produto    INT            IDENTITY(1,1) PRIMARY KEY,
    id_categoria  INT            NOT NULL,
    id_fornecedor INT            NOT NULL,
    nome          VARCHAR(150)   NOT NULL,
    descricao     VARCHAR(255)   NULL,
    preco_custo   DECIMAL(10,2)  NOT NULL,
    preco_venda   DECIMAL(10,2)  NOT NULL,
    estoque       INT            NOT NULL DEFAULT 0,
    CONSTRAINT fk_produto_categoria  FOREIGN KEY (id_categoria)  REFERENCES oltp.Categoria(id_categoria),
    CONSTRAINT fk_produto_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES oltp.Fornecedor(id_fornecedor),
    CONSTRAINT ck_produto_preco      CHECK (preco_venda >= 0 AND preco_custo >= 0),
    CONSTRAINT ck_produto_estoque    CHECK (estoque >= 0)
);
GO

-- Tabela: Loja
IF OBJECT_ID('oltp.Loja', 'U') IS NOT NULL
    DROP TABLE oltp.Loja;
GO

CREATE TABLE oltp.Loja (
    id_loja   INT           IDENTITY(1,1) PRIMARY KEY,
    nome      VARCHAR(150)  NOT NULL,
    cidade    VARCHAR(100)  NOT NULL,
    estado    CHAR(2)       NOT NULL,
    gerente   VARCHAR(150)  NULL
);
GO

-- Tabela: Funcionario
IF OBJECT_ID('oltp.Funcionario', 'U') IS NOT NULL
    DROP TABLE oltp.Funcionario;
GO

CREATE TABLE oltp.Funcionario (
    id_funcionario INT          IDENTITY(1,1) PRIMARY KEY,
    id_loja        INT          NOT NULL,
    nome           VARCHAR(150) NOT NULL,
    cargo          VARCHAR(80)  NOT NULL,
    data_admissao  DATE         NOT NULL,
    CONSTRAINT fk_funcionario_loja FOREIGN KEY (id_loja) REFERENCES oltp.Loja(id_loja)
);
GO

-- Tabela: Cliente
IF OBJECT_ID('oltp.Cliente', 'U') IS NOT NULL
    DROP TABLE oltp.Cliente;
GO

CREATE TABLE oltp.Cliente (
    id_cliente      INT           IDENTITY(1,1) PRIMARY KEY,
    nome            VARCHAR(150)  NOT NULL,
    cpf             CHAR(14)      NOT NULL,
    data_nascimento DATE          NULL,
    sexo            CHAR(1)       NULL,
    cidade          VARCHAR(100)  NULL,
    estado          CHAR(2)       NULL,
    CONSTRAINT uq_cliente_cpf UNIQUE (cpf),
    CONSTRAINT ck_cliente_sexo CHECK (sexo IN ('M', 'F'))
);
GO

-- Tabela: Venda
IF OBJECT_ID('oltp.Venda', 'U') IS NOT NULL
    DROP TABLE oltp.Venda;
GO

CREATE TABLE oltp.Venda (
    id_venda       INT      IDENTITY(1,1) PRIMARY KEY,
    id_cliente     INT      NOT NULL,
    id_funcionario INT      NOT NULL,
    id_loja        INT      NOT NULL,
    data_venda     DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT fk_venda_cliente     FOREIGN KEY (id_cliente)     REFERENCES oltp.Cliente(id_cliente),
    CONSTRAINT fk_venda_funcionario FOREIGN KEY (id_funcionario) REFERENCES oltp.Funcionario(id_funcionario),
    CONSTRAINT fk_venda_loja        FOREIGN KEY (id_loja)        REFERENCES oltp.Loja(id_loja)
);
GO

-- Tabela: ItemVenda
IF OBJECT_ID('oltp.ItemVenda', 'U') IS NOT NULL
    DROP TABLE oltp.ItemVenda;
GO

CREATE TABLE oltp.ItemVenda (
    id_item        INT            IDENTITY(1,1) PRIMARY KEY,
    id_venda       INT            NOT NULL,
    id_produto     INT            NOT NULL,
    quantidade     INT            NOT NULL,
    valor_unitario DECIMAL(10,2)  NOT NULL,
    desconto       DECIMAL(10,2)  NOT NULL DEFAULT 0,
    CONSTRAINT fk_itemvenda_venda   FOREIGN KEY (id_venda)   REFERENCES oltp.Venda(id_venda),
    CONSTRAINT fk_itemvenda_produto FOREIGN KEY (id_produto) REFERENCES oltp.Produto(id_produto),
    CONSTRAINT ck_item_quantidade   CHECK (quantidade > 0),
    CONSTRAINT ck_item_desconto     CHECK (desconto >= 0),
    CONSTRAINT ck_item_valor        CHECK (valor_unitario >= 0)
);
GO

-- ============================================================
-- 3. ÁREA DE STAGING (STG)
-- ============================================================

-- stg_Produto
IF OBJECT_ID('stg.stg_Produto', 'U') IS NOT NULL
    DROP TABLE stg.stg_Produto;
GO

CREATE TABLE stg.stg_Produto (
    id_produto    INT            NULL,
    id_categoria  INT            NULL,
    nome_categoria VARCHAR(100)  NULL,
    id_fornecedor INT            NULL,
    nome_fornecedor VARCHAR(150) NULL,
    nome          VARCHAR(150)   NULL,
    descricao     VARCHAR(255)   NULL,
    preco_custo   DECIMAL(10,2)  NULL,
    preco_venda   DECIMAL(10,2)  NULL,
    estoque       INT            NULL,
    dt_carga      DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- stg_Cliente
IF OBJECT_ID('stg.stg_Cliente', 'U') IS NOT NULL
    DROP TABLE stg.stg_Cliente;
GO

CREATE TABLE stg.stg_Cliente (
    id_cliente      INT           NULL,
    nome            VARCHAR(150)  NULL,
    cpf             CHAR(14)      NULL,
    data_nascimento DATE          NULL,
    sexo            CHAR(1)       NULL,
    cidade          VARCHAR(100)  NULL,
    estado          CHAR(2)       NULL,
    dt_carga        DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

-- stg_Loja
IF OBJECT_ID('stg.stg_Loja', 'U') IS NOT NULL
    DROP TABLE stg.stg_Loja;
GO

CREATE TABLE stg.stg_Loja (
    id_loja   INT           NULL,
    nome      VARCHAR(150)  NULL,
    cidade    VARCHAR(100)  NULL,
    estado    CHAR(2)       NULL,
    gerente   VARCHAR(150)  NULL,
    dt_carga  DATETIME      NOT NULL DEFAULT GETDATE()
);
GO

-- stg_Funcionario
IF OBJECT_ID('stg.stg_Funcionario', 'U') IS NOT NULL
    DROP TABLE stg.stg_Funcionario;
GO

CREATE TABLE stg.stg_Funcionario (
    id_funcionario INT          NULL,
    id_loja        INT          NULL,
    nome_loja      VARCHAR(150) NULL,
    nome           VARCHAR(150) NULL,
    cargo          VARCHAR(80)  NULL,
    data_admissao  DATE         NULL,
    dt_carga       DATETIME     NOT NULL DEFAULT GETDATE()
);
GO

-- stg_Fato_Venda
IF OBJECT_ID('stg.stg_Fato_Venda', 'U') IS NOT NULL
    DROP TABLE stg.stg_Fato_Venda;
GO

CREATE TABLE stg.stg_Fato_Venda (
    id_item        INT            NULL,
    id_venda       INT            NULL,
    data_venda     DATETIME       NULL,
    id_cliente     INT            NULL,
    id_funcionario INT            NULL,
    id_loja        INT            NULL,
    id_produto     INT            NULL,
    quantidade     INT            NULL,
    valor_unitario DECIMAL(10,2)  NULL,
    desconto       DECIMAL(10,2)  NULL,
    dt_carga       DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- stg_vio_Fato_Venda (Tabela de Violações do Fato)
IF OBJECT_ID('stg.stg_vio_Fato_Venda', 'U') IS NOT NULL
    DROP TABLE stg.stg_vio_Fato_Venda;
GO

CREATE TABLE stg.stg_vio_Fato_Venda (
    id_item        INT            NULL,
    id_venda       INT            NULL,
    data_venda     DATETIME       NULL,
    id_cliente     INT            NULL,
    id_funcionario INT            NULL,
    id_loja        INT            NULL,
    id_produto     INT            NULL,
    quantidade     INT            NULL,
    valor_unitario DECIMAL(10,2)  NULL,
    desconto       DECIMAL(10,2)  NULL,
    motivo_violacao VARCHAR(255)  NOT NULL,
    dt_carga       DATETIME       NOT NULL DEFAULT GETDATE()
);
GO

-- ============================================================
-- 4. AMBIENTE DIMENSIONAL (DW)
-- ============================================================

-- Dim_Tempo
IF OBJECT_ID('dw.Dim_Tempo', 'U') IS NOT NULL
    DROP TABLE dw.Dim_Tempo;
GO

CREATE TABLE dw.Dim_Tempo (
    sk_tempo       INT          IDENTITY(1,1) PRIMARY KEY,
    data_completa  DATE         NOT NULL,
    dia            TINYINT      NOT NULL,
    mes            TINYINT      NOT NULL,
    nome_mes       VARCHAR(20)  NOT NULL,
    trimestre      TINYINT      NOT NULL,
    semestre       TINYINT      NOT NULL,
    ano            SMALLINT     NOT NULL,
    dia_semana     TINYINT      NOT NULL,  -- 1=Dom, 2=Seg, ..., 7=Sab
    nome_dia_semana VARCHAR(20) NOT NULL,
    fim_de_semana  BIT          NOT NULL DEFAULT 0,
    CONSTRAINT uq_dimtempo_data UNIQUE (data_completa)
);
GO

-- Dim_Cliente
IF OBJECT_ID('dw.Dim_Cliente', 'U') IS NOT NULL
    DROP TABLE dw.Dim_Cliente;
GO

CREATE TABLE dw.Dim_Cliente (
    sk_cliente      INT          IDENTITY(1,1) PRIMARY KEY,
    nk_cliente      INT          NOT NULL,  -- natural key: id_cliente do OLTP
    nome            VARCHAR(150) NOT NULL,
    cpf_mascarado   CHAR(14)     NOT NULL,  -- ex.: ***.XXX.XXX-**
    sexo            CHAR(1)      NULL,
    faixa_etaria    VARCHAR(30)  NULL,
    cidade          VARCHAR(100) NULL,
    estado          CHAR(2)      NULL
);
GO

-- Dim_Produto
IF OBJECT_ID('dw.Dim_Produto', 'U') IS NOT NULL
    DROP TABLE dw.Dim_Produto;
GO

CREATE TABLE dw.Dim_Produto (
    sk_produto      INT            IDENTITY(1,1) PRIMARY KEY,
    nk_produto      INT            NOT NULL,
    nome            VARCHAR(150)   NOT NULL,
    descricao       VARCHAR(255)   NULL,
    categoria       VARCHAR(100)   NOT NULL,
    fornecedor      VARCHAR(150)   NOT NULL,
    preco_custo     DECIMAL(10,2)  NULL,
    preco_venda     DECIMAL(10,2)  NULL
);
GO

-- Dim_Loja
IF OBJECT_ID('dw.Dim_Loja', 'U') IS NOT NULL
    DROP TABLE dw.Dim_Loja;
GO

CREATE TABLE dw.Dim_Loja (
    sk_loja   INT          IDENTITY(1,1) PRIMARY KEY,
    nk_loja   INT          NOT NULL,
    nome      VARCHAR(150) NOT NULL,
    cidade    VARCHAR(100) NOT NULL,
    estado    CHAR(2)      NOT NULL,
    gerente   VARCHAR(150) NULL
);
GO

-- Dim_Funcionario
IF OBJECT_ID('dw.Dim_Funcionario', 'U') IS NOT NULL
    DROP TABLE dw.Dim_Funcionario;
GO

CREATE TABLE dw.Dim_Funcionario (
    sk_funcionario INT          IDENTITY(1,1) PRIMARY KEY,
    nk_funcionario INT          NOT NULL,
    nome           VARCHAR(150) NOT NULL,
    cargo          VARCHAR(80)  NOT NULL,
    data_admissao  DATE         NOT NULL,
    loja_origem    VARCHAR(150) NULL
);
GO

-- Fato_Venda
IF OBJECT_ID('dw.Fato_Venda', 'U') IS NOT NULL
    DROP TABLE dw.Fato_Venda;
GO

CREATE TABLE dw.Fato_Venda (
    sk_fato_venda  INT            IDENTITY(1,1) PRIMARY KEY,
    sk_tempo       INT            NOT NULL,
    sk_cliente     INT            NOT NULL,
    sk_produto     INT            NOT NULL,
    sk_loja        INT            NOT NULL,
    sk_funcionario INT            NOT NULL,
    nk_venda       INT            NOT NULL,  -- id_venda do OLTP
    nk_item        INT            NOT NULL,  -- id_item do OLTP
    quantidade     INT            NOT NULL,
    valor_unitario DECIMAL(10,2)  NOT NULL,
    desconto       DECIMAL(10,2)  NOT NULL DEFAULT 0,
    valor_total    AS (quantidade * valor_unitario - desconto) PERSISTED,
    CONSTRAINT fk_fato_tempo       FOREIGN KEY (sk_tempo)       REFERENCES dw.Dim_Tempo(sk_tempo),
    CONSTRAINT fk_fato_cliente     FOREIGN KEY (sk_cliente)     REFERENCES dw.Dim_Cliente(sk_cliente),
    CONSTRAINT fk_fato_produto     FOREIGN KEY (sk_produto)     REFERENCES dw.Dim_Produto(sk_produto),
    CONSTRAINT fk_fato_loja        FOREIGN KEY (sk_loja)        REFERENCES dw.Dim_Loja(sk_loja),
    CONSTRAINT fk_fato_funcionario FOREIGN KEY (sk_funcionario) REFERENCES dw.Dim_Funcionario(sk_funcionario)
);
GO

-- Agg_Venda_Mensal
IF OBJECT_ID('dw.Agg_Venda_Mensal', 'U') IS NOT NULL
    DROP TABLE dw.Agg_Venda_Mensal;
GO

CREATE TABLE dw.Agg_Venda_Mensal (
    sk_agg         INT            IDENTITY(1,1) PRIMARY KEY,
    mes            TINYINT        NOT NULL,
    ano            SMALLINT       NOT NULL,
    sk_loja        INT            NOT NULL,
    categoria      VARCHAR(100)   NOT NULL,
    total_vendas   DECIMAL(14,2)  NOT NULL DEFAULT 0,
    qtd_itens      INT            NOT NULL DEFAULT 0,
    qtd_transacoes INT            NOT NULL DEFAULT 0
);
GO

-- Agg_Venda_Produto_Mensal
IF OBJECT_ID('dw.Agg_Venda_Produto_Mensal', 'U') IS NOT NULL
    DROP TABLE dw.Agg_Venda_Produto_Mensal;
GO

CREATE TABLE dw.Agg_Venda_Produto_Mensal (
    sk_agg       INT            IDENTITY(1,1) PRIMARY KEY,
    mes          TINYINT        NOT NULL,
    ano          SMALLINT       NOT NULL,
    sk_produto   INT            NOT NULL,
    total_vendas DECIMAL(14,2)  NOT NULL DEFAULT 0,
    qtd_itens    INT            NOT NULL DEFAULT 0
);
GO

PRINT 'DDL executado com sucesso. Schemas oltp, stg e dw criados.';
GO
