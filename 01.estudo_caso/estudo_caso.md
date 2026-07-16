# Estudo de Caso – Sistema de Vendas RetailMax

## 1. Descrição do Cenário (Ambiente Operacional – OLTP)

A **RetailMax** é uma rede de lojas de varejo que comercializa produtos de diversas categorias
(eletrônicos, vestuário, alimentos, utilidades domésticas, entre outros) por meio de lojas físicas
distribuídas em diferentes cidades.

O sistema operacional (OLTP) da RetailMax registra, em tempo real, todas as transações de
vendas realizadas, além de gerenciar o cadastro de clientes, produtos, funcionários, lojas e
fornecedores.

### 1.1 Entidades do Ambiente Operacional

| Entidade         | Descrição |
|------------------|-----------|
| **Categoria**    | Classifica os produtos em grupos (ex.: Eletrônicos, Vestuário). |
| **Fornecedor**   | Empresa que fornece os produtos vendidos nas lojas. |
| **Produto**      | Item comercializado, pertencente a uma categoria e a um fornecedor. |
| **Loja**         | Unidade física da rede RetailMax em uma cidade. |
| **Funcionario**  | Colaborador responsável pelas vendas em uma loja. |
| **Cliente**      | Pessoa física que realiza compras nas lojas. |
| **Venda**        | Transação comercial registrada, associada a um cliente, funcionário e loja. |
| **ItemVenda**    | Linha de produto dentro de uma venda, com quantidade e preço praticado. |

### 1.2 Regras de Negócio do OLTP

- Cada venda é realizada em uma única loja, por um único funcionário, para um único cliente.
- Uma venda pode conter um ou mais itens (produtos).
- O preço unitário do item é registrado no momento da venda (pode diferir do preço cadastrado).
- Cada produto pertence a exactamente uma categoria e a um fornecedor.
- Um funcionário pertence a uma única loja.

---

## 2. Indicadores para o Ambiente de Suporte à Decisão (DW)

Os seguintes indicadores de desempenho foram identificados como estratégicos para a RetailMax:

| # | Indicador | Descrição |
|---|-----------|-----------|
| 1 | **Total de Vendas (R$)** | Valor total faturado em um período. |
| 2 | **Quantidade de Itens Vendidos** | Total de unidades vendidas. |
| 3 | **Ticket Médio por Venda** | Valor médio por transação de venda. |
| 4 | **Vendas por Categoria de Produto** | Faturamento agrupado por categoria. |
| 5 | **Vendas por Loja** | Faturamento por unidade da rede. |
| 6 | **Vendas por Funcionário** | Desempenho individual de vendas. |
| 7 | **Vendas por Período (dia/mês/ano)** | Evolução temporal do faturamento. |
| 8 | **Vendas por Cidade/Estado** | Análise geográfica do faturamento. |

---

## 3. Definição dos Fatos, Granularidade e Dimensões

### 3.1 Fato: Fato_Venda

- **Descrição:** Registra cada item de venda realizado, permitindo análises ao nível de linha de pedido.
- **Granularidade:** Um registro por item de venda (uma linha de `ItemVenda`).

#### Medidas (Métricas):
| Medida | Tipo | Descrição |
|--------|------|-----------|
| `valor_unitario` | DECIMAL | Preço unitário praticado na venda. |
| `quantidade` | INT | Quantidade do produto vendida. |
| `valor_total` | DECIMAL (calculado) | `valor_unitario * quantidade`. |
| `desconto` | DECIMAL | Desconto aplicado no item (padrão 0). |

#### Dimensões relacionadas:
| Dimensão | Papel |
|----------|-------|
| Dim_Tempo | Quando a venda ocorreu. |
| Dim_Cliente | Quem comprou. |
| Dim_Produto | O que foi vendido. |
| Dim_Loja | Onde foi vendido. |
| Dim_Funcionario | Quem realizou a venda. |

---

### 3.2 Dimensões

#### Dim_Tempo
Granularidade: dia. Atributos: data, dia, mês, trimestre, semestre, ano, dia da semana, nome do mês, flag de fim de semana.

#### Dim_Cliente
Atributos: nome, CPF (mascarado), cidade, estado, sexo, faixa etária.

#### Dim_Produto
Atributos: nome, descrição, categoria, fornecedor, preço de custo, preço de venda.

#### Dim_Loja
Atributos: nome, cidade, estado, gerente responsável.

#### Dim_Funcionario
Atributos: nome, cargo, data de admissão, loja de origem.

---

### 3.3 Agregados

| Agregado | Descrição | Granularidade |
|----------|-----------|---------------|
| `Agg_Venda_Mensal` | Total de vendas agrupado por mês/ano, loja e categoria. | Mensal |
| `Agg_Venda_Produto_Mensal` | Total vendido por produto, por mês/ano. | Produto × Mês |

---

## 4. Resumo da Arquitetura

```
[OLTP - Esquema oltp]          [Staging - Esquema stg]          [DW - Esquema dw]
  Categoria                      stg_Produto                      Dim_Tempo
  Fornecedor                     stg_Cliente                      Dim_Cliente
  Produto          --ETL-->      stg_Loja          --ETL-->       Dim_Produto
  Loja                           stg_Funcionario                  Dim_Loja
  Funcionario                    stg_Fato_Venda                   Dim_Funcionario
  Cliente                        stg_vio_Fato_Venda               Fato_Venda
  Venda                                                           Agg_Venda_Mensal
  ItemVenda                                                       Agg_Venda_Produto_Mensal
```
