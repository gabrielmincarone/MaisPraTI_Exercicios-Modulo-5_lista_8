# ☕ Sistema de Comandas de Cafeteria

Este projeto contém um script SQL para criação e manipulação de um banco de dados simples de **cafeteria**, incluindo **cardápio**, **comandas** e **itens das comandas**.  
O objetivo é demonstrar conceitos de modelagem relacional, chaves primárias/estrangeiras, integridade referencial e consultas SQL.

---

## 📋 Estrutura do Banco de Dados

O banco é composto por três tabelas principais:

### `cardapio`
- `id_cardapio` (PK) – Identificador único do item  
- `nome` – Nome do café (único e obrigatório)  
- `descricao` – Descrição do item  
- `preco` – Preço unitário (não negativo)  

### `comanda`
- `id_comanda` (PK) – Identificador único da comanda  
- `data` – Data da comanda  
- `mesa` – Número da mesa (maior que zero)  
- `cliente` – Nome do cliente  

### `item_comanda`
- `id_comanda` (FK) – Referência à comanda  
- `id_cardapio` (FK) – Referência ao cardápio  
- `quantidade` – Quantidade do item (maior que zero)  
- **Chave primária composta**: (`id_comanda`, `id_cardapio`)  

---

## 🚀 Funcionalidades do Script

- **Criação das tabelas** com restrições de integridade.  
- **Inserção de dados iniciais** no cardápio e em algumas comandas de exemplo.  
- **Consultas úteis**, como:
  - Listagem do cardápio ordenado por nome.  
  - Itens de cada comanda com preços unitários e totais.  
  - Valor total de cada comanda.  
  - Comandas que possuem mais de um tipo de café.  
  - Faturamento total por data.  

---

## 📊 Exemplos de Consultas

### Listagem do cardápio
```sql
SELECT id_cardapio, nome, descricao, preco
FROM cardapio
ORDER BY nome;
```

### Comandas com itens e preços
```sql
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
```

### Faturamento por data
```sql
SELECT 
    c.data,
    SUM(i.quantidade * ca.preco) AS faturamento_total
FROM comanda c
JOIN item_comanda i ON c.id_comanda = i.id_comanda
JOIN cardapio ca ON i.id_cardapio = ca.id_cardapio
GROUP BY c.data
ORDER BY c.data;
```

## 🛠️ Tecnologias Utilizadas
- PostgreSQL (compatível com outros SGBDs relacionais com pequenas adaptações)
- SQL padrão ANSI
