USE supplements_store;
GO  

CREATE OR ALTER TRIGGER dbo.trg_stock_movements_prevent_negative_stock
ON dbo.stock_movements
AFTER INSERT
AS
BEGIN
  SET NOCOUNT ON  

  IF EXISTS (
    SELECT 1
    FROM inserted i  
    JOIN dbo.vw_stock_current sc 
      ON sc.product_id = i.product_id
    WHERE i.movement_type = 'OUT'
      AND sc.stock_current < 0
  )
  BEGIN
   ;THROW 50010, 'Operação bloqueada: estoque insuficiente.', 1;
  END  
END;
GO  