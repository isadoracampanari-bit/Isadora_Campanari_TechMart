/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Isadora Costa Campanari]
   TURMA: [2 ano] | DATA: [09/12]
   ARQUIVO: [Ex: 03_sprint3_automacao_dcl.sql]
   ===================================================================== */
USE db_techmart;

DELIMITER 

-- 1. Stored Procedure: Campanha Promocional Automatizada
CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetados INT DEFAULT 0;

    -- Trava de segurança: bloqueia <= 0 ou > 50%
    IF p_percentual <= 0 OR p_percentual > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    -- Atualiza preços da categoria
    UPDATE produtos
    SET preco_unitario = ROUND(preco_unitario * (1 - (p_percentual / 100)), 2)
    WHERE id_categoria = p_id_categoria;

    SET v_qtd_afetados = ROW_COUNT();

    -- Registra no log de auditoria
    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'PROMOCAO_CATEGORIA',
        CONCAT('Aplicado desconto de ', p_percentual, '% na categoria ID ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetados),
        CURRENT_USER()
    );
END

-- 2. Function: Classificador Automático de Clientes
CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(12,2);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    IF v_total_gasto > 10000.00 THEN
        RETURN 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        RETURN 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'PROSPECT (SEM COMPRAS)';
    END IF;
END

DELIMITER ;


-- =======================================================
-- 3.2 = BLINDAGEM REATIVA DE ESTOQUE E FATURAMENTO
-- =======================================================

USE db_techmart;

DELIMITER 

-- 1. BEFORE INSERT: Barreira contra furo de estoque + preenchimento automático de preço
CREATE TRIGGER trg_before_insert_item_pedido
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_tabela DECIMAL(10,2);

    SELECT qtd_estoque, preco_unitario
    INTO v_estoque_atual, v_preco_tabela
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    -- Verifica se há estoque suficiente
    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Estoque insuficiente para concluir a venda deste produto.';
    END IF;

    -- Se preço praticado vier zero ou nulo, assume o preço oficial de tabela
    IF NEW.preco_praticado IS NULL OR NEW.preco_praticado <= 0 THEN
        SET NEW.preco_praticado = v_preco_tabela;
    END IF;
END

-- 2. AFTER INSERT: Baixa de prateleira, soma no pedido e log de auditoria
CREATE TRIGGER trg_after_insert_item_pedido
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    -- Desconta do estoque
    UPDATE produtos
    SET qtd_estoque = qtd_estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    -- Soma o valor do item no valor_total do pedido
    UPDATE pedidos
    SET valor_total = valor_total + (NEW.quantidade * NEW.preco_praticado)
    WHERE id_pedido = NEW.id_pedido;

    -- Registra auditoria
    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'VENDA_ITEM',
        CONCAT('Baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' no pedido ', NEW.id_pedido),
        CURRENT_USER()
    );
END

-- 3. AFTER DELETE: Devolução de mercadoria, abatimento no pedido e log de estorno
CREATE TRIGGER trg_after_delete_item_pedido
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    -- Devolve ao estoque
    UPDATE produtos
    SET qtd_estoque = qtd_estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    -- Abate o valor no pedido
    UPDATE pedidos
    SET valor_total = valor_total - (OLD.quantidade * OLD.preco_praticado)
    WHERE id_pedido = OLD.id_pedido;

    -- Registra auditoria
    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_banco)
    VALUES (
        'ESTORNO_ITEM',
        CONCAT('Estorno de ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto, ' devolvidas ao estoque (Pedido ', OLD.id_pedido, ')'),
        CURRENT_USER()
    );
END

DELIMITER ;


-- ================================================
-- 3.3 = PERFIS DE ACESSO E SEGURANÇA DA INFORMAÇÃO
-- ================================================

-- Criação dos usuários locais
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';

-- 1. Permissões do Administrador (controle total + repasse de permissões)
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 2. Permissões iniciais do Gerente Comercial
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 3. Permissões do Operador de Caixa (PDV)
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

-- 4. Ajuste de Auditoria: Revogar alteração direta na tabela de produtos do Gerente Comercial
REVOKE UPDATE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;
