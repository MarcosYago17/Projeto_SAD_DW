# RetailMax – Projeto Data Warehouse

## Visão Geral
Projeto de Data Warehouse desenvolvido para a rede de varejo **RetailMax**, utilizando **SQL Server**.
O ambiente é composto por três esquemas: `oltp`, `stg` e `dw`.

---

## Estrutura de Pastas

```
Projeto_DW/
├── 00_EXECUTAR_NESTA_ORDEM.sql          ← Guia de execução
├── 01.estudo_caso/
│   └── estudo_caso.md                   ← Cenário, indicadores e modelagem
├── 02.projeto_banco/
│   └── projeto_banco.md                 ← Dicionário de dados completo
└── 03.scripts_banco/
    ├── 01.ddl/
    │   └── 01_ddl_schemas.sql           ← Criação de schemas e tabelas
    ├── 02.povoamento_operacional/
    │   └── 01_povoamento_oltp.sql       ← Dados do ambiente OLTP
    ├── 03.povoamento_dimensao_tempo/
    │   └── 01_carga_dim_tempo.sql       ← Procedure + carga da Dim_Tempo
    ├── 04.procedimentos_oltp/
    │   └── 01_proc_extracao_staging.sql ← Extração OLTP → STG
    ├── 05.procedimentos_dw/
    │   └── 01_proc_carga_dw.sql         ← ETL STG → DW + Agregados
    └── 06.verificacao/
        └── 01_verificacao_indicadores.sql ← Consultas dos indicadores
```

---

## Como Executar (SQL Server Management Studio)

Execute os arquivos **na ordem abaixo**, conectado ao banco de dados desejado:

| # | Arquivo | O que faz |
|---|---------|-----------|
| 1 | `03.scripts_banco/01.ddl/01_ddl_schemas.sql` | Cria schemas `oltp`, `stg`, `dw` e todas as tabelas |
| 2 | `03.scripts_banco/02.povoamento_operacional/01_povoamento_oltp.sql` | Insere dados no OLTP |
| 3 | `03.scripts_banco/03.povoamento_dimensao_tempo/01_carga_dim_tempo.sql` | Cria e executa procedure da Dim_Tempo |
| 4 | `03.scripts_banco/04.procedimentos_oltp/01_proc_extracao_staging.sql` | Cria e executa extração OLTP→STG |
| 5 | `03.scripts_banco/05.procedimentos_dw/01_proc_carga_dw.sql` | Cria e executa carga STG→DW |
| 6 | `03.scripts_banco/06.verificacao/01_verificacao_indicadores.sql` | Executa consultas de verificação |

---

## Indicadores Implementados

1. Total de Vendas (R$) por Ano
2. Total de Vendas por Mês/Ano
3. Ticket Médio por Venda
4. Vendas por Categoria de Produto
5. Vendas por Loja
6. Desempenho de Vendas por Funcionário
7. Vendas por Cidade/Estado do Cliente
8. Top 5 Produtos Mais Vendidos
9. Vendas por Trimestre
10. Agregado Mensal por Loja e Categoria
11. Melhor Produto por Mês
