/*
Proyecto Integrador ABD
Archivo: 10_sps_product.sql
Autor: Luis David Sosa Fernández

Propósito: consultar un producto o todos, con su precio con IVA.

Precondiciones: 00_migracion_creditlimit.sql y 01_funciones_escalares.sql ejecutados.
Salida: @Estado 200 (éxito), 400 (validación) o 500 (error interno) y @Mensaje.

Notas:
  - Sin @ProductID devuelve todos los productos.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.sps_product
    @ProductID INT = NULL,
    @Estado    INT            OUTPUT,
    @Mensaje   NVARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado  = NULL;
    SET @Mensaje = NULL;
    DECLARE @Filas INT;

    -- Validación de parámetros
    IF @ProductID <= 0
    BEGIN
        SET @Estado  = 400;
        SET @Mensaje = N'ProductID debe ser mayor a 0.';
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validación de existencia, solo si se pidió un registro
        IF @ProductID IS NOT NULL AND NOT EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Estado  = 400;
            SET @Mensaje = N'No existe un producto con ProductID ' + CAST(@ProductID AS NVARCHAR(10)) + N'.';
            RETURN;
        END

        SELECT
            p.ProductID AS Id,
            p.Name,
            p.ProductNumber,
            dbo.fn_CalcularPrecioConIVA(p.ListPrice) AS PrecioConIVA
        FROM Production.Product AS p
        WHERE p.ProductID = ISNULL(@ProductID, p.ProductID)
        ORDER BY p.ProductID;

        SET @Filas = @@ROWCOUNT;

        COMMIT TRANSACTION;

        SET @Estado  = 200;
        SET @Mensaje = N'Consulta correcta: ' + CAST(@Filas AS NVARCHAR(10)) + N' registro(s).';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SET @Estado  = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO
