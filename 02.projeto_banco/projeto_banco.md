# Projeto de Banco de Dados – RetailMax DW

## 1. Modelo do Ambiente Operacional (OLTP) – Esquema: oltp

### Entidades e Relacionamentos

```
[Categoria] 1 ---< [Produto] >--- 1 [Fornecedor]
                      |
                      |
[Loja] 1 --------< [Funcionario]
  |                    |
  |                    |
  +--------< [Venda] >-+
               |  \
               |   +--- 1 [Cliente]
               |
             >---< [ItemVenda] >--- 1 [Produto]
```

### Dicionário de Dados – OLTP

#### Tabela: oltp.Categoria
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_categoria | INT | PK, IDENTITY | Identificador único |
| nome | VARCHAR(100) | NOT NULL | Nome da categoria |
| descricao | VARCHAR(255) | NULL | Descrição da categoria |

#### Tabela: oltp.Fornecedor
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_fornecedor | INT | PK, IDENTITY | Identificador único |
| nome | VARCHAR(150) | NOT NULL | Razão social |
| cnpj | CHAR(18) | UNIQUE, NOT NULL | CNPJ formatado |
| cidade | VARCHAR(100) | NOT NULL | Cidade sede |
| estado | CHAR(2) | NOT NULL | UF |

#### Tabela: oltp.Produto
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_produto | INT | PK, IDENTITY | Identificador único |
| id_categoria | INT | FK → Categoria | Categoria do produto |
| id_fornecedor | INT | FK → Fornecedor | Fornecedor do produto |
| nome | VARCHAR(150) | NOT NULL | Nome do produto |
| descricao | VARCHAR(255) | NULL | Descrição |
| preco_custo | DECIMAL(10,2) | NOT NULL | Preço de custo |
| preco_venda | DECIMAL(10,2) | NOT NULL | Preço de venda sugerido |
| estoque | INT | DEFAULT 0 | Quantidade em estoque |

#### Tabela: oltp.Loja
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_loja | INT | PK, IDENTITY | Identificador único |
| nome | VARCHAR(150) | NOT NULL | Nome da loja |
| cidade | VARCHAR(100) | NOT NULL | Cidade da loja |
| estado | CHAR(2) | NOT NULL | UF |
| gerente | VARCHAR(150) | NULL | Nome do gerente |

#### Tabela: oltp.Funcionario
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_funcionario | INT | PK, IDENTITY | Identificador único |
| id_loja | INT | FK → Loja | Loja onde trabalha |
| nome | VARCHAR(150) | NOT NULL | Nome completo |
| cargo | VARCHAR(80) | NOT NULL | Cargo |
| data_admissao | DATE | NOT NULL | Data de admissão |

#### Tabela: oltp.Cliente
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_cliente | INT | PK, IDENTITY | Identificador único |
| nome | VARCHAR(150) | NOT NULL | Nome completo |
| cpf | CHAR(14) | UNIQUE, NOT NULL | CPF formatado |
| data_nascimento | DATE | NULL | Data de nascimento |
| sexo | CHAR(1) | CHECK(M/F) | Sexo |
| cidade | VARCHAR(100) | NULL | Cidade |
| estado | CHAR(2) | NULL | UF |

#### Tabela: oltp.Venda
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_venda | INT | PK, IDENTITY | Identificador único |
| id_cliente | INT | FK → Cliente | Cliente |
| id_funcionario | INT | FK → Funcionario | Funcionário |
| id_loja | INT | FK → Loja | Loja |
| data_venda | DATETIME | NOT NULL | Data/hora da venda |

#### Tabela: oltp.ItemVenda
| Coluna | Tipo | Restrições | Descrição |
|--------|------|------------|-----------|
| id_item | INT | PK, IDENTITY | Identificador único |
| id_venda | INT | FK → Venda | Venda pai |
| id_produto | INT | FK → Produto | Produto vendido |
| quantidade | INT | NOT NULL, > 0 | Quantidade |
| valor_unitario | DECIMAL(10,2) | NOT NULL | Preço praticado |
| desconto | DECIMAL(10,2) | DEFAULT 0 | Desconto aplicado |

---

## 2. Modelo da Área de Staging (STG) – Esquema: stg

A área de Staging recebe os dados brutos extraídos do OLTP antes da carga no DW.
Apenas os Fatos possuem tabela de violações (conforme especificação).

### Tabelas de Staging
- stg.stg_Produto
- stg.stg_Cliente
- stg.stg_Loja
- stg.stg_Funcionario
- stg.stg_Fato_Venda

### Tabela de Violações (apenas para Fatos)
- stg.stg_vio_Fato_Venda

---

## 3. Modelo Dimensional (DW) – Esquema: dw

### Esquema Estrela – Fato_Venda

```
                    [Dim_Tempo]
                        |
          [Dim_Produto]--+--[Dim_Cliente]
                        |
                  [Fato_Venda]
                        |
          [Dim_Loja]----+----[Dim_Funcionario]
```

### Agregados
- dw.Agg_Venda_Mensal
- dw.Agg_Venda_Produto_Mensal
