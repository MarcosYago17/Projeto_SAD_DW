-- ============================================================
-- POVOAMENTO DO AMBIENTE OPERACIONAL (OLTP)
-- Projeto: RetailMax Data Warehouse
-- SGBD: SQL Server
-- ============================================================

-- ============================================================
-- 1. Categorias
-- ============================================================
INSERT INTO oltp.Categoria (nome, descricao) VALUES
('Eletrônicos',         'Dispositivos eletrônicos e acessórios'),
('Vestuário',           'Roupas e calçados em geral'),
('Alimentos',           'Produtos alimentícios e bebidas'),
('Utilidades Domésticas','Itens para uso doméstico'),
('Informática',         'Computadores, periféricos e acessórios'),
('Esportes',            'Artigos esportivos e lazer'),
('Beleza e Saúde',      'Cosméticos, higiene e saúde'),
('Brinquedos',          'Brinquedos e jogos infantis');
GO

-- ============================================================
-- 2. Fornecedores
-- ============================================================
INSERT INTO oltp.Fornecedor (nome, cnpj, cidade, estado) VALUES
('TechSupply Ltda.',       '11.111.111/0001-11', 'São Paulo',   'SP'),
('ModaFashion S.A.',       '22.222.222/0001-22', 'Rio de Janeiro','RJ'),
('AlimFresh Distribuidora','33.333.333/0001-33', 'Campinas',    'SP'),
('CasaIdeal Ind. Com.',    '44.444.444/0001-44', 'Belo Horizonte','MG'),
('InfoTech Brasil',        '55.555.555/0001-55', 'Curitiba',    'PR'),
('SportMax Dist.',         '66.666.666/0001-66', 'Porto Alegre','RS'),
('BeautyWorld',            '77.777.777/0001-77', 'Fortaleza',   'CE'),
('KidsToys Fabricação',    '88.888.888/0001-88', 'Recife',      'PE');
GO

-- ============================================================
-- 3. Lojas
-- ============================================================
INSERT INTO oltp.Loja (nome, cidade, estado, gerente) VALUES
('RetailMax Centro SP',   'São Paulo',     'SP', 'Ana Paula Souza'),
('RetailMax Shopping RJ', 'Rio de Janeiro','RJ', 'Carlos Mendes'),
('RetailMax BH Sul',      'Belo Horizonte','MG', 'Fernanda Lima'),
('RetailMax Curitiba',    'Curitiba',      'PR', 'Roberto Alves'),
('RetailMax Porto Alegre','Porto Alegre',  'RS', 'Juliana Costa');
GO

-- ============================================================
-- 4. Funcionários
-- ============================================================
INSERT INTO oltp.Funcionario (id_loja, nome, cargo, data_admissao) VALUES
(1, 'Lucas Pereira',     'Vendedor',   '2021-03-10'),
(1, 'Maria Clara Rocha', 'Vendedora',  '2020-06-15'),
(1, 'Diego Santos',      'Caixa',      '2022-01-20'),
(2, 'Patricia Oliveira', 'Vendedora',  '2019-09-05'),
(2, 'Rafael Gomes',      'Vendedor',   '2021-11-12'),
(3, 'Aline Ferreira',    'Vendedora',  '2020-04-22'),
(3, 'Bruno Nascimento',  'Caixa',      '2023-02-01'),
(4, 'Camila Teixeira',   'Vendedora',  '2021-07-30'),
(4, 'Thiago Cardoso',    'Vendedor',   '2022-09-14'),
(5, 'Larissa Martins',   'Gerente',    '2018-12-01'),
(5, 'Eduardo Ribeiro',   'Vendedor',   '2023-05-20');
GO

-- ============================================================
-- 5. Clientes
-- ============================================================
INSERT INTO oltp.Cliente (nome, cpf, data_nascimento, sexo, cidade, estado) VALUES
('Joao Alves',         '001.001.001-01', '1990-05-14', 'M', 'São Paulo',     'SP'),
('Renata Borges',      '002.002.002-02', '1985-11-22', 'F', 'São Paulo',     'SP'),
('Felipe Castro',      '003.003.003-03', '1978-02-08', 'M', 'Rio de Janeiro','RJ'),
('Simone Duarte',      '004.004.004-04', '1995-07-30', 'F', 'Belo Horizonte','MG'),
('Alexandre Furtado',  '005.005.005-05', '2000-03-19', 'M', 'Curitiba',      'PR'),
('Tatiana Guimaraes',  '006.006.006-06', '1988-09-01', 'F', 'Porto Alegre',  'RS'),
('Gustavo Henrique',   '007.007.007-07', '1975-12-15', 'M', 'São Paulo',     'SP'),
('Vanessa Ivo',        '008.008.008-08', '1993-04-27', 'F', 'Rio de Janeiro','RJ'),
('Marcelo Junqueira',  '009.009.009-09', '1982-08-11', 'M', 'Campinas',      'SP'),
('Cristina Klein',     '010.010.010-10', '1997-06-03', 'F', 'Salvador',      'BA'),
('Rodrigo Lima',       '011.011.011-11', '1980-01-25', 'M', 'Fortaleza',     'CE'),
('Amanda Meireles',    '012.012.012-12', '2001-10-09', 'F', 'Recife',        'PE'),
('Fabio Nunes',        '013.013.013-13', '1970-03-17', 'M', 'Manaus',        'AM'),
('Priscila Oliveira',  '014.014.014-14', '1992-05-21', 'F', 'Belém',         'PA'),
('Henrique Pires',     '015.015.015-15', '1987-11-30', 'M', 'Natal',         'RN');
GO

-- ============================================================
-- 6. Produtos
-- ============================================================
INSERT INTO oltp.Produto (id_categoria, id_fornecedor, nome, descricao, preco_custo, preco_venda, estoque) VALUES
-- Eletrônicos (cat=1, forn=1)
(1, 1, 'Smartphone X10',     'Smartphone 64GB RAM 6GB',  700.00, 1200.00, 50),
(1, 1, 'Fone Bluetooth Z3',  'Fone sem fio com ANC',      80.00,  180.00, 100),
(1, 1, 'Tablet Pro 10"',     'Tablet 128GB, tela 10 pol.',400.00,  850.00, 30),
-- Vestuário (cat=2, forn=2)
(2, 2, 'Calça Jeans Slim',   'Calça jeans masculina',     50.00,  120.00, 200),
(2, 2, 'Camiseta Polo',      'Camiseta polo feminina',    25.00,   65.00, 300),
(2, 2, 'Tênis Runner',       'Tênis esportivo unissex',   90.00,  220.00, 150),
-- Alimentos (cat=3, forn=3)
(3, 3, 'Café Premium 500g',  'Café arábica torrado',       8.00,   22.00, 500),
(3, 3, 'Azeite Extra Virgem','Azeite 500ml português',    15.00,   42.00, 300),
(3, 3, 'Barra de Cereal',    'Pack c/ 6 unidades',         6.00,   15.00, 800),
-- Utilidades Domésticas (cat=4, forn=4)
(4, 4, 'Panela Antiaderente','Panela 24cm antiaderente',  30.00,   89.00, 120),
(4, 4, 'Jogo de Toalhas',    'Kit 4 toalhas de banho',    40.00,   95.00, 80),
-- Informática (cat=5, forn=5)
(5, 5, 'Mouse Sem Fio',      'Mouse óptico 1600 DPI',     20.00,   59.00, 200),
(5, 5, 'Teclado Mecânico',   'Teclado ABNT2 retroiluminado',60.00, 159.00, 80),
-- Esportes (cat=6, forn=6)
(6, 6, 'Bola de Futebol',    'Bola campo tamanho 5',      30.00,   75.00, 100),
(6, 6, 'Raquete de Tênis',   'Raquete grafite iniciante', 80.00,  180.00, 40),
-- Beleza e Saúde (cat=7, forn=7)
(7, 7, 'Perfume Elegance',   'Perfume EDP 100ml',         60.00,  189.00, 60),
(7, 7, 'Protetor Solar FPS50','Protetor solar 120ml',     12.00,   39.00, 250),
-- Brinquedos (cat=8, forn=8)
(8, 8, 'LEGO Cidade 500pcs', 'Kit de construção 500 peças',70.00, 189.00, 45),
(8, 8, 'Boneca Interativa',  'Boneca que fala e canta',   40.00,  109.00, 60);
GO

-- ============================================================
-- 7. Vendas e Itens de Venda (dados de 2023 e 2024)
-- ============================================================

-- Venda 1 - Jan/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (1, 1, 1, '2023-01-10 10:30:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(1, 1, 1, 1200.00, 0.00),
(1, 2, 2,  180.00, 0.00);

-- Venda 2
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (2, 2, 1, '2023-01-15 14:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(2, 4, 2, 120.00, 10.00),
(2, 5, 3,  65.00,  5.00);

-- Venda 3 - Fev/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (3, 4, 2, '2023-02-05 09:15:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(3, 7, 2,  22.00, 0.00),
(3, 8, 1,  42.00, 0.00);

-- Venda 4
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (4, 6, 3, '2023-02-18 16:45:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(4, 3,  1, 850.00, 50.00),
(4, 12, 1,  59.00,  0.00);

-- Venda 5 - Mar/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (5, 8, 4, '2023-03-02 11:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(5, 14, 1,  75.00, 0.00),
(5,  6, 1, 220.00, 0.00);

-- Venda 6
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (6, 11, 5, '2023-03-20 13:30:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(6, 16, 1, 189.00,  0.00),
(6, 17, 2,  39.00,  0.00);

-- Venda 7 - Abr/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (7, 1, 1, '2023-04-05 10:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(7, 13, 1, 159.00, 0.00),
(7, 12, 1,  59.00, 0.00);

-- Venda 8
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (8, 5, 2, '2023-05-11 15:20:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(8, 18, 1, 189.00, 20.00),
(8, 19, 1, 109.00,  0.00);

-- Venda 9 - Jun/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (9, 6, 3, '2023-06-22 09:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(9, 10, 1, 89.00, 0.00),
(9, 11, 1, 95.00, 0.00);

-- Venda 10 - Jul/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (10, 9, 4, '2023-07-15 14:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(10, 1, 1, 1200.00, 100.00),
(10, 6, 1,  220.00,   0.00);

-- Venda 11 - Ago/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (11, 11, 5, '2023-08-03 10:45:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(11, 9, 5, 15.00, 0.00),
(11, 7, 3, 22.00, 0.00);

-- Venda 12 - Set/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (12, 2, 1, '2023-09-19 16:30:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(12, 15, 1, 180.00, 0.00);

-- Venda 13 - Out/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (13, 4, 2, '2023-10-08 11:15:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(13, 2, 1, 180.00, 10.00),
(13, 5, 2,  65.00,  0.00);

-- Venda 14 - Nov/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (14, 8, 4, '2023-11-25 13:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(14, 1, 2, 1150.00, 0.00),
(14, 3,  1,  800.00, 0.00);

-- Venda 15 - Dez/2023
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (15, 6, 3, '2023-12-20 17:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(15, 18, 2, 189.00,  0.00),
(15, 19, 1, 109.00,  0.00),
(15, 16, 1, 189.00, 20.00);

-- Venda 16 - Jan/2024
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (1, 1, 1, '2024-01-08 09:30:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(16, 13, 1, 159.00,  0.00),
(16, 12, 2,  59.00,  0.00);

-- Venda 17 - Fev/2024
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (3, 5, 2, '2024-02-14 11:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(17, 4, 3, 120.00, 15.00),
(17, 6, 1, 220.00,  0.00);

-- Venda 18 - Mar/2024
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (5, 9, 4, '2024-03-22 14:30:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(18,  1, 1, 1200.00, 0.00),
(18, 12, 1,   59.00, 0.00);

-- Venda 19 - Abr/2024
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (7, 2, 1, '2024-04-10 10:00:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(19, 10, 2, 89.00, 0.00),
(19, 11, 1, 95.00, 5.00);

-- Venda 20 - Mai/2024
INSERT INTO oltp.Venda (id_cliente, id_funcionario, id_loja, data_venda) VALUES (9, 6, 3, '2024-05-15 15:45:00');
INSERT INTO oltp.ItemVenda (id_venda, id_produto, quantidade, valor_unitario, desconto) VALUES
(20, 8, 2, 42.00, 0.00),
(20, 7, 4, 22.00, 0.00);

PRINT 'Povoamento do ambiente OLTP concluído com sucesso.';
GO
