USE supplements_store;
GO

-------------------VIEW PARA VER O ESTOQUE ATUAL----------------------

CREATE OR ALTER VIEW dbo.vw_stock_current
AS
SELECT
p.id  AS product_id,
p.product_name,
p.sku,
p.sale_price,
p.is_active,

COALESCE(SUM(
  CASE  
    WHEN sm.movement_type = 'IN' THEN sm.quantity
    WHEN sm.movement_type = 'OUT' THEN -sm.quantity
    ELSE 0
  END  
),0) AS stock_current

FROM dbo.products p  
LEFT JOIN dbo.stock_movements sm  
  ON sm.product_id = p.id 
GROUP BY
  p.id, p.product_name, p.sku, p.sale_price, p.is_active
GO  

-- Ver o estoque
SELECT *
FROM dbo.vw_stock_current
ORDER BY product_name;

-- Ver apenas produtos disponíveis
SELECT *
FROM dbo.vw_stock_current
WHERE stock_current > 0
ORDER BY product_name;

-- Ver produto específico
SELECT *
FROM dbo.vw_stock_current
WHERE sku = 'WHEY-CONC-1KG-001';
GO

-------------------VIEW PRODUTOS DISPONÍVEIS PARA VENDA----------------------

CREATE OR ALTER VIEW dbo.vw_products_available
AS
SELECT
  sc.product_id,
  sc.product_name,
  sc.sku,
  sc.sale_price,
  sc.stock_current
FROM dbo.vw_stock_current sc 
WHERE sc.is_active = 1
  AND sc.stock_current > 0;
GO

SELECT *
FROM dbo.vw_products_available
ORDER BY product_name;
GO

---------------------VIEW RESUMO DE PEDIDOS----------------------------------

CREATE OR ALTER VIEW dbo.vw_orders_summary
AS
SELECT
  o.id AS order_id,
  o.created_at,
  o.order_status,
  o.payment_method,

  c.full_name AS customer_name,
  c.cpf,
  c.email,

  a.zip_code,
  a.street,
  a.house_number,
  a.neighborhood,
  a.city,
  a.state_code,

  o.subtotal,
  o.discount_total,
  o.shipping_fee,
  o.total
FROM dbo.orders o  
JOIN dbo.customers c  
  ON c.id = o.customer_id  
JOIN dbo.addresses a   
  ON a.id = o.shipping_address_id;
GO  

SELECT TOP(20) *
FROM dbo.vw_orders_summary
ORDER BY order_id DESC;
GO

---------------------VIEW ITENS DO PEDIDO----------------------------------

CREATE OR ALTER VIEW dbo.vw_order_items_detail
AS
SELECT
  oi.order_id,
  o.created_at,
  o.order_status,

  p.id AS product_id,
  p.product_name,
  p.brand,
  p.sku,

  oi.quantity,
  oi.unit_price,
  oi.total_price
FROM dbo.order_items oi  
JOIN dbo.orders o  
  ON o.id = oi.order_id
JOIN dbo. products p  
  ON p.id = oi.product_id;
GO  

-- Itens de um pedido específico
SELECT *
FROM dbo.vw_order_items_detail
WHERE order_id = 2;

-- Total vendido por produto
SELECT
  product_name,
  sku,
  SUM(quantity) AS total_units_sold,
  SUM(total_price) AS revenue
FROM dbo.vw_order_items_detail
GROUP BY product_name, sku
ORDER BY revenue DESC;
GO  

---------------------VIEW FATURAMENTO POR MÊS----------------------------------

CREATE OR ALTER VIEW dbo.vw_revenue_by_month
AS  
SELECT
  DATEFROMPARTS(YEAR(o.created_at), MONTH(o.created_at), 1) AS month_start,
  COUNT(*) AS orders_paid,
  SUM(o.subtotal) AS subtotal_sum,
  SUM(o.discount_total) AS discount_sum,
  SUM(o.shipping_fee) AS shipping_sum,
  SUM(o.total) AS revenue_total
FROM dbo.orders o  
WHERE o.order_status = 'PAID'
GROUP BY DATEFROMPARTS(YEAR(O.created_at), MONTH(o.created_at), 1);
GO

SELECT *
FROM dbo.vw_revenue_by_month
ORDER BY month_start;
GO

---------------------VIEW FATURAMENTO POR CLIENTE----------------------------------

CREATE OR ALTER VIEW dbo.vw_customer_revenue
AS
SELECT
  c.id,
  c.full_name,
  SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c  
JOIN orders o
  ON o.customer_id = c.id 
JOIN order_items oi  
  ON order_id = o.id 
GROUP BY c.id, c.full_name
GO

SELECT id, full_name, total_spent
FROM dbo.vw_customer_revenue
ORDER BY total_spent DESC;