-- Apagar se já existirem (para testes)
DROP TABLE IF EXISTS item_comanda;
DROP TABLE IF EXISTS comanda;
DROP TABLE IF EXISTS cardapio;

-- Criar tabelas
CREATE TABLE cardapio (
    id_cardapio SERIAL PRIMARY KEY,
    nome        VARCHAR(100) UNIQUE NOT NULL,
    descricao   TEXT,
    preco       NUMERIC(10,2) NOT NULL CHECK (preco >= 0)
);

CREATE TABLE comanda (
    id_comanda  SERIAL PRIMARY KEY,
    data        DATE NOT NULL,
    mesa        INT NOT NULL CHECK (mesa > 0),
    cliente     VARCHAR(100) NOT NULL
);

CREATE TABLE item_comanda (
    id_comanda   INT NOT NULL REFERENCES comanda(id_comanda) ON DELETE CASCADE,
    id_cardapio  INT NOT NULL REFERENCES cardapio(id_cardapio),
    quantidade   INT NOT NULL CHECK (quantidade > 0),
    PRIMARY KEY (id_comanda, id_cardapio)
);

-- Cardápio
INSERT INTO cardapio (nome, descricao, preco) VALUES
('Espresso', 'Café espresso curto', 6.00),
('Cappuccino', 'Espresso com leite vaporizado e espuma', 10.00),
('Latte', 'Espresso com bastante leite vaporizado', 9.50),
('Mocha', 'Espresso com chocolate e leite', 11.00);

-- Comandas
INSERT INTO comanda (data, mesa, cliente) VALUES
('2025-10-25', 3, 'Ana'),
('2025-10-25', 7, 'Bruno'),
('2025-10-26', 2, 'Carla'),
('2025-10-27', 5, 'Diego');

-- Itens das comandas
INSERT INTO item_comanda (id_comanda, id_cardapio, quantidade) VALUES
((SELECT id_comanda FROM comanda WHERE cliente = 'Ana'),    (SELECT id_cardapio FROM cardapio WHERE nome = 'Espresso'), 2),
((SELECT id_comanda FROM comanda WHERE cliente = 'Ana'),    (SELECT id_cardapio FROM cardapio WHERE nome = 'Latte'),    1),

((SELECT id_comanda FROM comanda WHERE cliente = 'Bruno'),  (SELECT id_cardapio FROM cardapio WHERE nome = 'Cappuccino'), 1),

((SELECT id_comanda FROM comanda WHERE cliente = 'Carla'),  (SELECT id_cardapio FROM cardapio WHERE nome = 'Mocha'),    2),
((SELECT id_comanda FROM comanda WHERE cliente = 'Carla'),  (SELECT id_cardapio FROM cardapio WHERE nome = 'Espresso'), 1),

((SELECT id_comanda FROM comanda WHERE cliente = 'Diego'),  (SELECT id_cardapio FROM cardapio WHERE nome = 'Latte'),    3);

DELETE FROM item_comanda;
DELETE FROM comanda;
DELETE FROM cardapio;

-- Listagem do cardápio ordenada por nome
SELECT id_cardapio, nome, descricao, preco
FROM cardapio
ORDER BY nome;

-- Comandas com itens e preços
SELECT 
    c.id_comanda,
    c.data,
    c.mesa,
    c.cliente,
    ca.nome AS cafe,
    ca.descricao,
    i.quantidade,
    ca.preco AS preco_unitario,
    (i.quantidade * ca.preco) AS preco_total
FROM comanda c
JOIN item_comanda i ON c.id_comanda = i.id_comanda
JOIN cardapio ca ON i.id_cardapio = ca.id_cardapio
ORDER BY c.data, c.id_comanda, ca.nome;

-- Comandas com valor total
SELECT 
    c.id_comanda,
    c.data,
    c.mesa,
    c.cliente,
    SUM(i.quantidade * ca.preco) AS valor_total
FROM comanda c
JOIN item_comanda i ON c.id_comanda = i.id_comanda
JOIN cardapio ca ON i.id_cardapio = ca.id_cardapio
GROUP BY c.id_comanda, c.data, c.mesa, c.cliente
ORDER BY c.data;

-- Comandas com mais de um tipo de café
SELECT 
    c.id_comanda,
    c.data,
    c.mesa,
    c.cliente,
    SUM(i.quantidade * ca.preco) AS valor_total
FROM comanda c
JOIN item_comanda i ON c.id_comanda = i.id_comanda
JOIN cardapio ca ON i.id_cardapio = ca.id_cardapio
GROUP BY c.id_comanda, c.data, c.mesa, c.cliente
HAVING COUNT(DISTINCT i.id_cardapio) > 1
ORDER BY c.data;

-- Faturamento por data
SELECT 
    c.data,
    SUM(i.quantidade * ca.preco) AS faturamento_total
FROM comanda c
JOIN item_comanda i ON c.id_comanda = i.id_comanda
JOIN cardapio ca ON i.id_cardapio = ca.id_cardapio
GROUP BY c.data
ORDER BY c.data;