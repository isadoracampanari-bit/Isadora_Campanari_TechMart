DROP DATABASE IF EXISTS db_techmart;
CREATE DATABASE db_techmart;
USE db_techmart;

/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Isadora Costa Campanari]CREATE TABLE regioes (
   TURMA: [2 ano] | DATA: [09/12]id_regioes INT PRIMARY KEY AUTO_INCREMENT,
   ARQUIVO: [Ex: 01_sprint1_ddl.sql]nome_regioes VARCHAR(50) NOT NULL UNIQUE
   ===================================================================== */

-- 1. Atuação Geográfica
CREATE TABLE regioes (
    id_regiao INT AUTO_INCREMENT PRIMARY KEY,
    nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE filiais (
    id_filial INT PRIMARY KEY,
    nome_filial VARCHAR(100) NOT NULL UNIQUE,
    cidade VARCHAR(80) NOT NULL,
    id_regiao INT NOT NULL,
    CONSTRAINT fk_filial_regiao FOREIGN KEY (id_regiao) REFERENCES regioes(id_regiao)
);

-- 2. Estrutura de Pessoas e Liderança
CREATE TABLE departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nome_departamento VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE colaboradores (
    matricula INT PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    email_corporativo VARCHAR(100) NOT NULL UNIQUE,
    cargo VARCHAR(80) NOT NULL,
    salario DECIMAL(10, 2) NOT NULL CHECK (salario > 0),
    id_filial INT NOT NULL,
    id_departamento INT NULL, -- Permite NULL para estagiários/trainees em rotação
    id_supervisor INT NULL,   -- Permite NULL para a Diretoria Geral
    CONSTRAINT fk_colab_filial FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    CONSTRAINT fk_colab_depto FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento),
    CONSTRAINT fk_colab_supervisor FOREIGN KEY (id_supervisor) REFERENCES colaboradores(matricula)
);

-- 3. Carteira de Clientes
CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,
    nome_razao_social VARCHAR(150) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    cidade VARCHAR(80) NOT NULL
);

-- 4. Catálogo de Mercadorias
CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE produtos (
    id_produto INT PRIMARY KEY,
    nome_comercial VARCHAR(120) NOT NULL UNIQUE,
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario > 0),
    qtd_estoque INT NOT NULL DEFAULT 0 CHECK (qtd_estoque >= 0),
    id_categoria INT NOT NULL,
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

-- 5. Operação de Vendas
CREATE TABLE pedidos (
    id_pedido INT PRIMARY KEY,
    data_pedido DATE NOT NULL,
    id_filial INT NOT NULL,
    matricula_vendedor INT NOT NULL,
    id_cliente INT NULL, -- Permite NULL para vendas anônimas de balcão
    valor_total DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_pedido_filial FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    CONSTRAINT fk_pedido_vendedor FOREIGN KEY (matricula_vendedor) REFERENCES colaboradores(matricula),
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_praticado DECIMAL(10, 2) NOT NULL CHECK (preco_praticado >= 0),
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
);

-- 6. Rastreabilidade do Sistema
CREATE TABLE log_auditoria_operacoes (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);
