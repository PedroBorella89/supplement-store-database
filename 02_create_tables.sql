USE supplements_store;
GO

CREATE TABLE dbo.customers (
  id          INT IDENTITY(1,1) NOT NULL,
  full_name   VARCHAR(120) NOT NULL,
  cpf         CHAR(11) NOT NULL,
  email       VARCHAR(255) NOT NULL,
  phone       VARCHAR(20) NOT NULL,
  created_at  DATETIME2(0) NOT NULL CONSTRAINT df_customer_created_at DEFAULT(SYSDATETIME()),
  updated_at  DATETIME2(0) NOT NULL CONSTRAINT df_customer_updated_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_customers PRIMARY KEY(id),
  CONSTRAINT uq_cpf UNIQUE(cpf),
  CONSTRAINT uq_email UNIQUE(email)
);
GO

CREATE TABLE dbo.addresses (
  id            INT IDENTITY(1,1) NOT NULL,   
  customer_id   INT NOT NULL, 
  zip_code      CHAR(8) NOT NULL,
  street        VARCHAR(120) NOT NULL,
  house_number  VARCHAR(10) NOT NULL,
  complement    VARCHAR(60),
  label         VARCHAR(20),
  neighborhood  VARCHAR(60) NOT NULL,
  city          VARCHAR(60) NOT NULL,
  state_code    CHAR(2) NOT NULL,
  created_at    DATETIME2(0) NOT NULL CONSTRAINT df_addresses_created_at DEFAULT(SYSDATETIME()),
  updated_at    DATETIME2(0) NOT NULL CONSTRAINT df_addresses_updated_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_addresses PRIMARY KEY(id),
  CONSTRAINT fk_addresses_customers FOREIGN KEY(customer_id) REFERENCES dbo.customers(id)
);
GO

CREATE TABLE dbo.categories (
  id            INT IDENTITY(1,1) NOT NULL,             
  category_name VARCHAR(120) NOT NULL,  
  slug          VARCHAR(60) NOT NULL,      
  created_at    DATETIME2(0) NOT NULL CONSTRAINT df_categories_created_at DEFAULT(SYSDATETIME()),
  updated_at    DATETIME2(0) NOT NULL CONSTRAINT df_categories_updated_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_categories PRIMARY KEY(id),
  CONSTRAINT uq_categories_slug UNIQUE(slug)
);
GO

CREATE TABLE dbo.products (
  id                  INT IDENTITY(1,1) NOT NULL,
  category_id         INT NOT NULL,
  product_name        VARCHAR(150) NOT NULL,
  sku                 VARCHAR(30) NOT NULL,                    
  brand               VARCHAR(60) NOT NULL,
  product_description VARCHAR(1000) NULL,
  cost_price          DECIMAL(10,2) NOT NULL,
  sale_price          DECIMAL(10,2) NOT NULL,
  is_active           BIT NOT NULL CONSTRAINT df_products_is_active DEFAULT(1), -- 1 = ativo, 0 = inativo
  created_at          DATETIME2(0) NOT NULL CONSTRAINT df_products_created_at DEFAULT(SYSDATETIME()),    
  updated_at          DATETIME2(0) NOT NULL CONSTRAINT df_products_updated_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_products PRIMARY KEY(id),
  CONSTRAINT fk_products_categories FOREIGN KEY(category_id) REFERENCES dbo.categories(id),
  CONSTRAINT uq_products_sku UNIQUE(sku),
  -- Check para o preço de venda não ser menor que o preço de custo 
  CONSTRAINT ck_products_sale_price CHECK(sale_price >= cost_price)
);
GO 

CREATE TABLE dbo.stock_movements (
  id                 INT IDENTITY(1,1) NOT NULL, 
  product_id         INT NOT NULL,
  movement_type      VARCHAR(20) NOT NULL,
  quantity           INT NOT NULL,
  reason             VARCHAR(60) NOT NULL,
  reference_code     VARCHAR(60),
  created_at         DATETIME2(0) NOT NULL CONSTRAINT df_stock_movements_created_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_stock_movements PRIMARY KEY(id),
  CONSTRAINT fk_stock_movements_products FOREIGN KEY(product_id) REFERENCES dbo.products(id),
  -- Check para validar dados de movimentações
  CONSTRAINT ck_stock_movements_type CHECK(movement_type IN ('IN', 'OUT', 'ADJ')),
  -- Check para não deixar estoque negativo
  CONSTRAINT ck_stock_movements_quantity CHECK(quantity > 0)
);
GO

EXEC sp_rename
  'dbo.stock_movements.reference',
  'reference_code',
  'COLUMN';
  GO

CREATE TABLE dbo.orders (
  id                  INT IDENTITY(1,1) NOT NULL,              
  customer_id         INT NOT NULL,
  shipping_address_id INT NOT NULL, 
  order_status        VARCHAR(10) NOT NULL,
  payment_method      VARCHAR(10) NOT NULL,
  subtotal            DECIMAL(10,2) NOT NULL CONSTRAINT ck_orders_subtotal CHECK(subtotal >= 0),
  discount_total      DECIMAL(10,2) NOT NULL CONSTRAINT ck_orders_discount_total CHECK(discount_total >= 0),
  shipping_fee        DECIMAL(10,2) NOT NULL CONSTRAINT ck_orders_shipping_fee CHECK(shipping_fee >= 0),
  total               DECIMAL(10,2) NOT NULL CONSTRAINT ck_orders_total CHECK(total >= 0),
  created_at          DATETIME2(0) NOT NULL CONSTRAINT df_orders_created_at DEFAULT(SYSDATETIME()),
  updated_at          DATETIME2(0) NOT NULL CONSTRAINT df_orders_updated_at DEFAULT(SYSDATETIME()),

  CONSTRAINT pk_orders PRIMARY KEY(id),
  CONSTRAINT fk_orders_customers FOREIGN KEY(customer_id) REFERENCES dbo.customers(id),
  CONSTRAINT fk_orders_addresses FOREIGN KEY(shipping_address_id) REFERENCES dbo.addresses(id),
  CONSTRAINT ck_orders_order_status CHECK(order_status IN ('PENDING', 'PAID', 'SHIPPED', 'DELIVERED', 'CANCELED')),
  CONSTRAINT ck_orders_payment_method CHECK(payment_method IN ('PIX', 'CARD', 'BOLETO')),
  -- Check para garantir que o total bata com a conta
  CONSTRAINT ck_orders_total_account CHECK(ROUND(total,2) = ROUND(subtotal - discount_total + shipping_fee, 2))
);
GO

CREATE TABLE dbo.order_items (
  id          INT IDENTITY(1,1) NOT NULL, 
  order_id    INT NOT NULL,
  product_id  INT NOT NULL,
  quantity    INT NOT NULL CONSTRAINT ck_order_items_quantity CHECK(quantity > 0),
  unit_price  DECIMAL(10,2) NOT NULL CONSTRAINT ck_order_items_unit_price CHECK(unit_price >= 0),
  total_price DECIMAL(10,2),
  created_at  DATETIME2(0) NOT NULL CONSTRAINT df_order_items_created_at DEFAULT(SYSDATETIME()),
  -- Aqui não tem updated_at porque não se pode alterar itens depois de ter fechado um pedido

  CONSTRAINT pk_order_items PRIMARY KEY(id),
  CONSTRAINT fk_order_items_orders FOREIGN KEY(order_id) REFERENCES dbo.orders(id),
  CONSTRAINT fk_order_items_products FOREIGN KEY(product_id) REFERENCES dbo.products(id),
  -- Check para conferir o preço total
  CONSTRAINT ck_order_items_total_price_calc CHECK(ROUND(total_price, 2) = ROUND(quantity * unit_price, 2))
);
GO

