
-------------------------------VENDA 01--------------------------------------------

BEGIN TRANSACTION;

DECLARE @order_id INT;

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'WHEY-CONC-1KG-001';
DECLARE @qty1 INT = 1;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1
BEGIN
    ROLLBACK;
    THROW 500002, 'Estoque insuficiente.', 1;
END

-- 3) Buscar o preço atual do produto
DECLARE @unit_price DECIMAL(10,2) = 
(
  SELECT sale_price
  FROM dbo.products
  WHERE sku = @sku1
);

-- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @unit_price, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'pedro.almeida@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @unit_price, ROUND(@qty1 * @unit_price, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

COMMIT;
GO

----------------------------------VENDA 02------------------------------------------------

BEGIN TRANSACTION

DECLARE @order_id INT

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'WHEY-ISO-900-001';
DECLARE @qty1 INT = 2;

DECLARE @sku2 VARCHAR(30) = 'CREA-MONO-300-001';
DECLARE @qty2 INT = 1;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1 
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku2) < @qty2
BEGIN
  ROLLBACK;
  THROW 500002, 'Estoque insuficiente!', 1;
  END  

  -- 3) Buscar o preço atual do produto
  DECLARE @p1 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku1);
  DECLARE @p2 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku2);

  -- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @p1 + @qty2 * @p2, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total    DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'juliana.martins@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @p1, ROUND(@qty1 * @p1, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty2, @p2, ROUND(@qty2 * @p2, 2)
FROM dbo.products p  
WHERE p.sku = @sku2;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty2, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku2;

COMMIT;
GO

------------------------------------VENDA 03------------------------------------------------

BEGIN TRANSACTION

DECLARE @order_id INT

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'WHEY-CONC-1KG-001';
DECLARE @qty1 INT = 1;

DECLARE @sku2 VARCHAR(30) = 'PRE-300-001';
DECLARE @qty2 INT = 1;

DECLARE @sku3 VARCHAR(30) = 'SHAKER-600-001';
DECLARE @qty3 INT = 1;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1 
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku2) < @qty2
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku3) < @qty3
BEGIN
  ROLLBACK;
  THROW 500002, 'Estoque insuficiente!', 1;
  END  

  -- 3) Buscar o preço atual do produto
  DECLARE @p1 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku1);
  DECLARE @p2 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku2);
  DECLARE @p3 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku3);

  -- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @p1 + @qty2 * @p2 + @qty3 * @p3, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total    DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'rafael.pereira@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @p1, ROUND(@qty1 * @p1, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty2, @p2, ROUND(@qty2 * @p2, 2)
FROM dbo.products p  
WHERE p.sku = @sku2;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty3, @p3, ROUND(@qty3 * @p3, 2)
FROM dbo.products p  
WHERE p.sku = @sku3;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty2, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku2;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty3, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku3;

COMMIT;
GO

-------------------------------VENDA 04--------------------------------------------

BEGIN TRANSACTION;

DECLARE @order_id INT;

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'CAFE-200-060-001';
DECLARE @qty1 INT = 2;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1
BEGIN
    ROLLBACK;
    THROW 500002, 'Estoque insuficiente.', 1;
END

-- 3) Buscar o preço atual do produto
DECLARE @unit_price DECIMAL(10,2) = 
(
  SELECT sale_price
  FROM dbo.products
  WHERE sku = @sku1
);

-- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @unit_price, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'pedro.almeida@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @unit_price, ROUND(@qty1 * @unit_price, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

COMMIT;
GO

----------------------------------VENDA 05------------------------------------------------

BEGIN TRANSACTION

DECLARE @order_id INT

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'MULTI-120-001';
DECLARE @qty1 INT = 1;

DECLARE @sku2 VARCHAR(30) = 'OMEGA3-120-001';
DECLARE @qty2 INT = 1;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1 
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku2) < @qty2
BEGIN
  ROLLBACK;
  THROW 500002, 'Estoque insuficiente!', 1;
  END  

  -- 3) Buscar o preço atual do produto
  DECLARE @p1 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku1);
  DECLARE @p2 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku2);

  -- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @p1 + @qty2 * @p2, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total    DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'mariana.costa@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @p1, ROUND(@qty1 * @p1, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty2, @p2, ROUND(@qty2 * @p2, 2)
FROM dbo.products p  
WHERE p.sku = @sku2;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty2, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku2;

COMMIT;
GO

------------------------------------VENDA 06------------------------------------------------

BEGIN TRANSACTION

DECLARE @order_id INT

-- 1) Definir o item que será vendido (SKU + quantidade)
DECLARE @sku1 VARCHAR(30) = 'WHEY-CONC-1KG-001';
DECLARE @qty1 INT = 3;

DECLARE @sku2 VARCHAR(30) = 'CREA-MONO-150-001';
DECLARE @qty2 INT = 2;

DECLARE @sku3 VARCHAR(30) = 'CINTA-P-001';
DECLARE @qty3 INT = 1;

-- 2) Verificar se tem esse item no estoque usando a view de estoque atual
IF (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku1) < @qty1 
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku2) < @qty2
OR (SELECT stock_current FROM dbo.vw_stock_current WHERE sku = @sku3) < @qty3
BEGIN
  ROLLBACK;
  THROW 500002, 'Estoque insuficiente!', 1;
  END  

  -- 3) Buscar o preço atual do produto
  DECLARE @p1 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku1);
  DECLARE @p2 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku2);
  DECLARE @p3 DECIMAL(10,2) = (SELECT sale_price FROM dbo.products WHERE sku = @sku3);

  -- 4) Calcular o total do pedido
DECLARE @subtotal DECIMAL(10,2) = ROUND(@qty1 * @p1 + @qty2 * @p2 + @qty3 * @p3, 2);
DECLARE @discount DECIMAL(10,2) = 0;
DECLARE @shipping DECIMAL(10,2) = 0;
DECLARE @total    DECIMAL(10,2) = ROUND(@subtotal - @discount + @shipping, 2);

-- 5) Escolher cliente e endereço de entrega
DECLARE @customer_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.customers
  WHERE email = 'lucas.rodrigues@email.com'
);

DECLARE @address_id INT = 
(
  SELECT TOP(1) id 
  FROM dbo.addresses
  WHERE customer_id = @customer_id
  ORDER BY id
);

IF @customer_id IS NULL OR @address_id IS NULL
BEGIN
  ROLLBACK;
  THROW 50001, 'Cliente ou endereço não encontrado!', 1;
END

-- 6) Criar o pedido
INSERT INTO dbo.orders (customer_id, shipping_address_id, order_status, payment_method, subtotal, discount_total, shipping_fee, total) VALUES
(@customer_id, @address_id, 'PAID', 'PIX', @subtotal, @discount, @shipping, @total);

-- 7) Capturar o ID do pedido criado
SET @order_id = SCOPE_IDENTITY();

-- 8) Criar o item do pedido
INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty1, @p1, ROUND(@qty1 * @p1, 2)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty2, @p2, ROUND(@qty2 * @p2, 2)
FROM dbo.products p  
WHERE p.sku = @sku2;

INSERT INTO dbo.order_items (order_id, product_id, quantity, unit_price, total_price)
SELECT @order_id, p.id, @qty3, @p3, ROUND(@qty3 * @p3, 2)
FROM dbo.products p  
WHERE p.sku = @sku3;

-- 9) Dar baixa no estoque referenciando o pedido
INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty1, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku1;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty2, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku2;

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, 'OUT', @qty3, 'sale', CONCAT('order_', @order_id)
FROM dbo.products p  
WHERE p.sku = @sku3;

COMMIT;
GO