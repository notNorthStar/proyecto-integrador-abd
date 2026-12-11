/*
Proyecto Integrador ABD
Archivo: 09_spd_product.sql
Autor: Luis David Sosa Fernández

Propósito: eliminar un producto que no tenga registros relacionados.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - Trece tablas hacen referencia a Product. Si alguna lo usa se responde 400: no se
    borra en cascada para no perder historial de ventas, compras o inventario.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.spd_product
    @ProductID INT,
    @Estado    INT            OUTPUT,
    @Mensaje   NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;

    -- Validación de parámetros
    IF @ProductID IS NULL OR @ProductID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ProductID es obligatorio y debe ser mayor a 0.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia
        IF NOT EXISTS (
            SELECT 1
            FROM Production.Product WITH (UPDLOCK, HOLDLOCK)
            WHERE ProductID = @ProductID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un producto con ProductID ' + CAST(@ProductID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        -- Validación de dependencias
        IF EXISTS (SELECT 1 FROM Production.BillOfMaterials WHERE ProductAssemblyID = @ProductID OR ComponentID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductCostHistory WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductDocument WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductInventory WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductListPriceHistory WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductProductPhoto WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.ProductReview WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.TransactionHistory WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Production.WorkOrder WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Purchasing.ProductVendor WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Purchasing.PurchaseOrderDetail WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Sales.ShoppingCartItem WHERE ProductID = @ProductID)
        OR EXISTS (SELECT 1 FROM Sales.SpecialOfferProduct WHERE ProductID = @ProductID)
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'El producto ' + CAST(@ProductID AS NVARCHAR(10)) + N' tiene registros relacionados y no se puede eliminar.';
            RETURN;
        END

        DELETE FROM Production.Product
        WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Producto ' + CAST(@ProductID AS NVARCHAR(10)) + N' eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
