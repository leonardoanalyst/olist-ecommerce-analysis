-- Cria o banco de dados
CREATE DATABASE IF NOT EXISTS olist
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE olist;

-- Tabela de clientes
-- customer_unique_id identifica o mesmo cliente em pedidos diferentes
CREATE TABLE clientes (
  customer_id          VARCHAR(50) PRIMARY KEY,
  customer_unique_id   VARCHAR(50) NOT NULL,
  zip_code             VARCHAR(10),
  cidade               VARCHAR(100),
  estado               CHAR(2)
);

-- Tabela de categorias (com tradução)
CREATE TABLE categorias (
  nome_pt  VARCHAR(100) PRIMARY KEY,
  nome_en  VARCHAR(100)
);

-- Tabela de produtos
CREATE TABLE produtos (
  product_id        VARCHAR(50) PRIMARY KEY,
  categoria         VARCHAR(100),
  nome_tamanho      INT,
  descricao_tamanho INT,
  fotos             INT,
  peso_g            DECIMAL(10,2),
  comprimento_cm    DECIMAL(10,2),
  altura_cm         DECIMAL(10,2),
  largura_cm        DECIMAL(10,2),
  FOREIGN KEY (categoria) REFERENCES categorias(nome_pt)
);

-- Tabela de vendedores
CREATE TABLE vendedores (
  seller_id  VARCHAR(50) PRIMARY KEY,
  zip_code   VARCHAR(10),
  cidade     VARCHAR(100),
  estado     CHAR(2)
);

-- Tabela de pedidos (centro do modelo)
CREATE TABLE pedidos (
  order_id              VARCHAR(50) PRIMARY KEY,
  customer_id           VARCHAR(50),
  status                VARCHAR(30),
  data_compra           DATETIME,
  data_aprovacao        DATETIME,
  data_entrega_cliente  DATETIME,
  data_entrega_estimada DATETIME,
  FOREIGN KEY (customer_id) REFERENCES clientes(customer_id)
);

-- Itens de cada pedido
-- Um pedido pode ter vários itens (order_id + item_id = chave composta)
CREATE TABLE itens_pedido (
  order_id        VARCHAR(50),
  order_item_id   INT,
  product_id      VARCHAR(50),
  seller_id       VARCHAR(50),
  data_envio      DATETIME,
  preco           DECIMAL(10,2),
  frete           DECIMAL(10,2),
  PRIMARY KEY (order_id, order_item_id),
  FOREIGN KEY (order_id)   REFERENCES pedidos(order_id),
  FOREIGN KEY (product_id) REFERENCES produtos(product_id),
  FOREIGN KEY (seller_id)  REFERENCES vendedores(seller_id)
);

-- Pagamentos
CREATE TABLE pagamentos (
  order_id           VARCHAR(50),
  payment_sequential INT,
  tipo               VARCHAR(30),
  parcelas           INT,
  valor              DECIMAL(10,2),
  PRIMARY KEY (order_id, payment_sequential),
  FOREIGN KEY (order_id) REFERENCES pedidos(order_id)
);

-- Avaliações
CREATE TABLE avaliacoes (
  review_id     VARCHAR(50) PRIMARY KEY,
  order_id      VARCHAR(50),
  nota          INT,
  titulo        VARCHAR(100),
  comentario    TEXT,
  data_criacao  DATETIME,
  data_resposta DATETIME,
  FOREIGN KEY (order_id) REFERENCES pedidos(order_id)
);
