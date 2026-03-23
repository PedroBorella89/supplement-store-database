USE supplements_store;
GO

-----------------------------CUSTOMERS----------------------------------------

INSERT INTO dbo.customers (full_name, cpf, email, phone) VALUES
('Pedro Almeida', '12345678901', 'pedro.almeida@email.com', '51999990001'),
('Mariana Costa', '23456789012', 'mariana.costa@email.com', '51999990002'),
('Rafael Pereira', '34567890123', 'rafael.pereira@email.com', '51999990003'),
('Juliana Martins', '45678901234', 'juliana.martins@email.com', '51999990004'),
('Lucas Rodrigues', '51999990005', 'lucas.rodrigues@email.com', '51999990005');
GO

--UPDATE dbo.customers
--SET cpf = '56789012345'
--WHERE email = 'lucas.rodrigues@email.com';

SELECT *
FROM dbo.customers

-----------------------------ADDRESSES----------------------------------------

INSERT INTO dbo.addresses (customer_id, zip_code, street, house_number, complement, label, neighborhood, city, state_code)
SELECT c.id, v.zip_code, v.street, v.house_number, v.complement, v.label, v.neighborhood, v.city, v.state_code
FROM (VALUES
  ('12345678901', '90010001', 'Rua dos Andradas','100',  null, 'casa', 'Centro Historico', 'Porto Alegre', 'RS'),
  ('23456789012', '01001000', 'Praca da Se', '10', 'apto 12', 'casa', 'Se', 'Sao Paulo', 'SP'),
  ('34567890123', '20040002', 'Rua da Assembleia', '50', null, 'trabalho', 'Centro', 'Rio de Janeiro','RJ'),
  ('45678901234', '30140071', 'Avenida Afonso Pena', '1500', 'sala 301', 'trabalho', 'Centro', 'Belo Horizonte','MG'),
  ('56789012345', '80010000', 'Rua XV de Novembro', '77', null, 'casa', 'Centro', 'Curitiba', 'PR')
) AS v(cpf, zip_code, street, house_number, complement, label, neighborhood, city, state_code)
JOIN dbo.customers c 
  ON c.cpf = v.cpf;
GO

SELECT c.full_name, a.*
FROM dbo.addresses a    
JOIN dbo.customers c ON c.id = a.customer_id;

-----------------------------CATEGORIES----------------------------------------

INSERT INTO dbo.categories (category_name, slug) VALUES
('Whey Protein', 'whey-protein'),
('Creatina', 'creatina'),
('Pré-treino', 'pre-treino'),
('Vitaminas', 'vitaminas'),
('Acessorios', 'acessorios');
GO

SELECT *
FROM dbo.categories

-----------------------------PRODUCTS----------------------------------------

INSERT INTO dbo.products (category_id, product_name, sku, brand, product_description, cost_price, sale_price)
SELECT c.id, v.product_name, v.sku, v.brand, v.product_description, v.cost_price, v.sale_price
FROM (VALUES
  ('whey-protein', 'Whey Concentrado 1kg', 'WHEY-CONC-1KG-001', 'Growth', 'Whey concentrado sabor chocolate.', 89.90, 129.90),
  ('whey-protein', 'Whey Isolado 900g', 'WHEY-ISO-900-001', 'Max Titanium', 'Whey isolado sabor morango.', 119.90, 169.90),
  ('creatina', 'Creatina Monohidratada 300g', 'CREA-MONO-300-001', 'Integralmedica', 'Creatina monohidratada 100%.', 49.90, 79.90),
  ('creatina', 'Creatina Monohidatada 150g', 'CREA-MONO-150-001', 'Growth', 'Creatina monohidratada 100%.', 29.90, 49.90),
  ('pre-treino', 'Pré-treino 300g', 'PRE-300-001', 'Dux', 'Pré-treino sabor laranja.', 59.90, 99.90),
  ('pre-treino', 'Cafeina 200mg 60 cápsulas', 'CAFE-200-060-001', 'Growth', 'Cafeína anidra 200mg.', 19.90, 34.90),
  ('vitaminas', 'Multivitamínico 120 cápsulas', 'MULTI-120-001', 'Equaliv', 'Vitaminas e minerais essenciais.', 39.90, 69.90),
  ('vitaminas', 'Ômega 3 120 cápsulas', 'OMEGA3-120-001', 'Sundown', 'Ômega 3 EPA/DHA.', 44.90, 79.90),
  ('acessorios', 'Coqueteleira 600ml', 'SHAKER-600-001', 'Probiótica', 'Coqueteleira com mola.', 9.90, 19.90),
  ('acessorios', 'Cinta de levantamento (P)', 'CINTA-P-001', 'Profit', 'Cinta para treino de força.', 34.90, 59.90)
) AS v(slug, product_name, sku, brand, product_description, cost_price, sale_price)
JOIN dbo.categories c 
  ON c.slug = v.slug;
GO

SELECT p.product_name, p.sku, c.category_name
FROM dbo.products p  
JOIN dbo.categories c ON c.id = p.category_id
ORDER BY product_name;

-----------------------------STOCK MOVEMENTS----------------------------------------

INSERT INTO dbo.stock_movements (product_id, movement_type, quantity, reason, reference_code)
SELECT p.id, v.movement_type, v.quantity, v.reason, v.reference_code 
FROM (VALUES
  ('WHEY-CONC-1KG-001', 'IN', 30, 'initial_stock', 'seed_001'),
  ('WHEY-ISO-900-001', 'IN', 15, 'initial_stock', 'seed_001'),
  ('CREA-MONO-300-001', 'IN', 40, 'initial_stock', 'seed_001'),
  ('CREA-MONO-150-001', 'IN', 25, 'initial_stock', 'seed_001'),
  ('PRE-300-001', 'IN', 20, 'initial_stock', 'seed_001'),
  ('CAFE-200-060-001', 'IN', 50, 'initial_stock', 'seed_001'),
  ('MULTI-120-001', 'IN', 35, 'initial_stock', 'seed_001'),
  ('OMEGA3-120-001', 'IN', 30, 'initial_stock', 'seed_001'),
  ('SHAKER-600-001', 'IN', 60, 'initial_stock', 'seed_001'),
  ('CINTA-P-001', 'IN', 10, 'initial_stock', 'seed_001')
) AS v(sku, movement_type, quantity, reason, reference_code)
JOIN dbo.products p  
  ON p.sku = v.sku;
GO  


