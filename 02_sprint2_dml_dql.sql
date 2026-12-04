/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Isadora Costa Campanari]
   TURMA: [2 ano] | DATA: [09/12]
   ARQUIVO: [Ex: 02_sprint2_dml_dql.sql]
   ===================================================================== */
USE db_techmart;

USE db_techmart;

-- Regiões
INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

-- Filiais
INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

-- Departamentos
INSERT INTO departamentos (id_departamento, nome_departamento) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

-- Colaboradores (respeitando ordem da hierarquia)
INSERT INTO colaboradores (matricula, nome_completo, email_corporativo, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

-- Clientes
INSERT INTO clientes (id_cliente, nome_razao_social, documento, tipo_pessoa, cidade) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

-- Categorias
INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

-- Produtos
INSERT INTO produtos (id_produto, nome_comercial, preco_unitario, qtd_estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

-- Pedidos
INSERT INTO pedidos (id_pedido, data_pedido, id_filial, matricula_vendedor, id_cliente, valor_total) VALUES
(5001, '2026-10-01', 10, 4, 101, 13000.00),
(5002, '2026-10-03', 10, 4, 102, 600.00),
(5003, '2026-10-05', 20, 6, 103, 3000.00),
(5004, '2026-10-10', 30, 7, 104, 1600.00),
(5005, '2026-10-12', 10, 4, 101, 1500.00),
(5006, '2026-10-15', 20, 6, NULL, 400.00);

-- Itens do Pedido
INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_praticado) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);



-- 1. Desempenho das Lojas
SELECT 
    f.nome_filial AS Filial,
    COUNT(p.id_pedido) AS Total_Pedidos,
    SUM(p.valor_total) AS Faturamento_Total,
    ROUND(AVG(p.valor_total), 2) AS Ticket_Medio
FROM filiais f
INNER JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY Faturamento_Total DESC;

-- 2. Capital Parado em Estoque (> R$ 25.000,00)
SELECT 
    c.nome_categoria AS Categoria,
    COUNT(pr.id_produto) AS Qtd_Produtos_Diferentes,
    SUM(pr.preco_unitario * pr.qtd_estoque) AS Valor_Total_Estoque
FROM categorias c
INNER JOIN produtos pr ON c.id_categoria = pr.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING SUM(pr.preco_unitario * pr.qtd_estoque) > 25000.00;

-- 3. Auditoria de Vendas Identificadas (exclui vendas anônimas)
SELECT 
    p.id_pedido AS Pedido,
    p.data_pedido AS Data_Compra,
    c.nome_razao_social AS Cliente,
    c.tipo_pessoa AS Tipo,
    f.nome_filial AS Filial,
    col.nome_completo AS Vendedor,
    p.valor_total AS Valor_Total
FROM pedidos p
INNER JOIN clientes c ON p.id_cliente = c.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores col ON p.matricula_vendedor = col.matricula
ORDER BY p.data_pedido;

-- 4. Custo de Pessoal por Área (inclui departamentos vazios)
SELECT 
    d.nome_departamento AS Departamento,
    COUNT(c.matricula) AS Qtd_Funcionarios,
    COALESCE(SUM(c.salario), 0.00) AS Custo_Total_Folha
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento;

-- 5. Revisão do Catálogo de Categorias (produtos à esquerda, categorias à direita com RIGHT JOIN)
SELECT 
    c.nome_categoria AS Categoria,
    pr.nome_comercial AS Produto,
    pr.preco_unitario AS Preco
FROM produtos pr
RIGHT JOIN categorias c ON pr.id_categoria = c.id_categoria;

-- 6. Mapa de Liderança (Autorrelacionamento / Self Join)
SELECT 
    c.nome_completo AS Colaborador,
    c.cargo AS Cargo_Colaborador,
    c.salario AS Salario,
    COALESCE(s.nome_completo, 'Sem Supervisor (Topo)') AS Supervisor,
    COALESCE(s.cargo, '-') AS Cargo_Supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.matricula;

-- 7. Salários Acima do Padrão da Empresa (Subconsulta escalar)
SELECT 
    c.nome_completo AS Colaborador,
    c.cargo AS Cargo,
    c.salario AS Salario,
    f.nome_filial AS Filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM colaboradores);

-- 8a. Campanha de Marketing — Clientes Ativos (Fidelização com EXISTS)
SELECT 
    c.id_cliente AS Codigo,
    c.nome_razao_social AS Nome,
    c.cidade AS Cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1 FROM pedidos p WHERE p.id_cliente = c.id_cliente
);

-- 8b. Campanha de Marketing — Clientes Inativos (Reativação com NOT EXISTS)
SELECT 
    c.id_cliente AS Codigo,
    c.nome_razao_social AS Nome,
    c.cidade AS Cidade
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1 FROM pedidos p WHERE p.id_cliente = c.id_cliente
);

-- 9. Mapeamento Geográfico Unificado (UNION ALL)
SELECT nome_razao_social AS Nome, cidade AS Cidade, 'Cliente' AS Origem FROM clientes
UNION ALL
SELECT nome_filial AS Nome, cidade AS Cidade, 'Filial' AS Origem FROM filiais;

-- 10. Premiação de Vendedores Destaque (CTE / Tabela Temporária)
WITH VendasPorColaborador AS (
    SELECT 
        c.matricula,
        c.nome_completo,
        SUM(p.valor_total) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.matricula = p.matricula_vendedor
    GROUP BY c.matricula, c.nome_completo
)
SELECT 
    nome_completo AS Vendedor_Destaque,
    total_vendido AS Total_Vendido
FROM VendasPorColaborador
WHERE total_vendido > (SELECT AVG(total_vendido) FROM VendasPorColaborador);
